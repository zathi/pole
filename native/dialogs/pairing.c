// pole-pairing: BlueZ asks it whether a device may pair, and it asks Pole.
//
// To Pole, one line each on stdout, always with the device's D-Bus path:
//   confirm <device> <code>    does the device show the same code?
//   allow <device>             may it pair, or use a service, without a code?
//   show <device> <code>       type this on the device
//   type <device>              the code the device shows, or its fixed one
//   over                       BlueZ gave up asking
// From Pole, one line on stdin: yes | yes <code> | no
// It ends when stdin closes, so with Pole.
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <systemd/sd-bus.h>
#include <systemd/sd-event.h>
#include <unistd.h>

#define AGENT "/org/pole/PairingAgent"

static sd_bus *bus;
static sd_bus_message *waiting; // one question at a time, as BlueZ asks them
static char line[64];
static size_t length;

static void ask(sd_bus_message *m, const char *what, const char *device, const char *code) {
	if (waiting)
		sd_bus_reply_method_errorf(waiting, "org.bluez.Error.Canceled", "another question came");
	sd_bus_message_unref(waiting);
	waiting = sd_bus_message_ref(m);
	printf("%s %s%s%s\n", what, device, *code ? " " : "", code);
}

static int on_question(sd_bus_message *m, void *data, sd_bus_error *e) {
	const char *member = sd_bus_message_get_member(m), *device, *pin;
	uint32_t key;
	char code[16] = "";
	(void)data, (void)e;
	int r = sd_bus_message_read(m, "o", &device);
	if (r < 0)
		return r;
	if (!strcmp(member, "RequestConfirmation")) {
		if ((r = sd_bus_message_read(m, "u", &key)) < 0)
			return r;
		snprintf(code, sizeof code, "%06u", key);
		ask(m, "confirm", device, code);
	} else if (!strcmp(member, "DisplayPasskey")) { // again for every digit typed there
		if ((r = sd_bus_message_read(m, "u", &key)) < 0)
			return r;
		printf("show %s %06u\n", device, key);
		return sd_bus_reply_method_return(m, NULL);
	} else if (!strcmp(member, "DisplayPinCode")) {
		if ((r = sd_bus_message_read(m, "s", &pin)) < 0)
			return r;
		printf("show %s %s\n", device, pin);
		return sd_bus_reply_method_return(m, NULL);
	} else if (!strcmp(member, "RequestPinCode") || !strcmp(member, "RequestPasskey")) {
		ask(m, "type", device, "");
	} else {
		ask(m, "allow", device, "");
	}
	return 1;
}
static int on_over(sd_bus_message *m, void *data, sd_bus_error *e) {
	(void)data, (void)e;
	waiting = sd_bus_message_unref(waiting);
	printf("over\n");
	return sd_bus_reply_method_return(m, NULL);
}

#define ASKS(name, in, out) SD_BUS_METHOD(name, in, out, on_question, SD_BUS_VTABLE_UNPRIVILEGED)
static const sd_bus_vtable vtable[] = {
	SD_BUS_VTABLE_START(0),
	ASKS("RequestConfirmation", "ou", ""),
	ASKS("RequestAuthorization", "o", ""),
	ASKS("AuthorizeService", "os", ""),
	ASKS("RequestPinCode", "o", "s"),
	ASKS("RequestPasskey", "o", "u"),
	ASKS("DisplayPasskey", "ouq", ""),
	ASKS("DisplayPinCode", "os", ""),
	SD_BUS_METHOD("Cancel", "", "", on_over, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_METHOD("Release", "", "", on_over, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_VTABLE_END,
};

static void reply(char *said) {
	const char *member;
	char *code = strchr(said, ' ');
	if (!waiting)
		return;
	member = sd_bus_message_get_member(waiting);
	if (strncmp(said, "yes", 3))
		sd_bus_reply_method_errorf(waiting, "org.bluez.Error.Rejected", "not now");
	else if (!strcmp(member, "RequestPinCode"))
		sd_bus_reply_method_return(waiting, "s", code ? code + 1 : "");
	else if (!strcmp(member, "RequestPasskey"))
		sd_bus_reply_method_return(waiting, "u", (uint32_t)(code ? strtoul(code + 1, NULL, 10) : 0));
	else
		sd_bus_reply_method_return(waiting, NULL);
	waiting = sd_bus_message_unref(waiting);
}

static int on_answer(sd_event_source *source, int fd, uint32_t events, void *data) {
	char *end;
	(void)source, (void)events, (void)data;
	ssize_t n = read(fd, line + length, sizeof line - 1 - length);
	if (n < 0)
		return errno == EINTR || errno == EAGAIN ? 0 : -errno;
	if (n == 0)
		return sd_event_exit(sd_bus_get_event(bus), 0);
	length += n;
	line[length] = 0;
	while ((end = strchr(line, '\n'))) {
		*end = 0;
		reply(line);
		length -= end + 1 - line;
		memmove(line, end + 1, length + 1);
	}
	if (length == sizeof line - 1)
		length = 0; // no answer is this long
	return 0;
}

int main(void) {
	sd_event *loop;
	sd_bus_error error = SD_BUS_ERROR_NULL;
	int r;
	setvbuf(stdout, NULL, _IOLBF, 0);
	if ((r = sd_event_new(&loop)) < 0 || (r = sd_bus_open_system(&bus)) < 0 ||
	    (r = sd_bus_attach_event(bus, loop, 0)) < 0 ||
	    (r = sd_bus_add_object_vtable(bus, NULL, AGENT, "org.bluez.Agent1", vtable, NULL)) < 0 ||
	    (r = sd_event_add_io(loop, NULL, 0, EPOLLIN, on_answer, NULL)) < 0 ||
	    (r = sd_bus_call_method(bus, "org.bluez", "/org/bluez", "org.bluez.AgentManager1", "RegisterAgent", &error, NULL,
	                            "os", AGENT, "KeyboardDisplay")) < 0 ||
	    (r = sd_bus_call_method(bus, "org.bluez", "/org/bluez", "org.bluez.AgentManager1", "RequestDefaultAgent", &error,
	                            NULL, "o", AGENT)) < 0) {
		fprintf(stderr, "pole-pairing: %s\n", error.message ? error.message : strerror(-r));
		return 1;
	}
	r = sd_event_loop(loop);
	sd_bus_flush_close_unref(bus);
	return r < 0;
}
