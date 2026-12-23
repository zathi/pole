// pole-mod: says when Super was tapped on its own, and nothing else.
//
//   pole-mod <ms>      on stdout, one line each: "ready" once, then "tap"
//
// Two sources, neither of which says what was typed:
// - niri's accessibility interface, asked for the two Super keys only, and only with
//   no Ctrl, Shift or Alt. Niri keeps its own shortcuts with Mod; a window no longer
//   sees the press of Super alone.
// - ext-idle-notify, which says that something was used, not what. A notification
//   lives while Super is down: any key, button, wheel or movement in between means
//   that it was no tap.
// When this program ends, niri forgets what it asked for and Super is as before.
// It ends by itself when niri or the bus goes away.
#include <errno.h>
#include <poll.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <systemd/sd-bus.h>
#include <time.h>
#include <wayland-client.h>
#include "ext-idle-notify-v1.h"

#define NAME "org.freedesktop.a11y.Manager"
#define PATH "/org/freedesktop/a11y/Manager"
#define IFACE "org.freedesktop.a11y.KeyboardMonitor"

// xkb: the keysyms, and the modifiers that do not make it a shortcut
static const uint32_t supers[] = {0xffeb, 0xffec};
enum { LOCK = 0x02, NUM = 0x10, SUPER = 0x40 };

static struct wl_display *display;
static struct wl_seat *seat;
static struct ext_idle_notifier_v1 *notifier;
static struct ext_idle_notification_v1 *watch;

static uint32_t down;    // the Super that is down, or 0
static bool mixed;       // the other one joined it
static unsigned used;    // times something was used since, its own release included
static int64_t since;
static int64_t longest;

static int64_t now(void) {
	struct timespec t;
	clock_gettime(CLOCK_MONOTONIC, &t);
	return t.tv_sec * 1000 + t.tv_nsec / 1000000;
}

static void on_idled(void *data, struct ext_idle_notification_v1 *n) {
	(void)data, (void)n;
}
static void on_resumed(void *data, struct ext_idle_notification_v1 *n) {
	(void)data, (void)n;
	used++;
}
static const struct ext_idle_notification_v1_listener watching = {on_idled, on_resumed};

static void forget(void) {
	if (watch)
		ext_idle_notification_v1_destroy(watch);
	watch = NULL;
	down = 0;
}

static void press(uint32_t key) {
	if (down && down != key) {
		mixed = true;
		return;
	}
	forget(); // a release that never came: Ctrl, Shift or Alt was down with it
	down = key;
	mixed = false;
	used = 0;
	since = now();
	// not the plain one: a video holds that one back
	watch = ext_idle_notifier_v1_get_input_idle_notification(notifier, 0, seat);
	ext_idle_notification_v1_add_listener(watch, &watching, NULL);
}

static void release(uint32_t key) {
	if (key != down)
		return;
	int64_t held = now() - since;
	// what niri said before this release is read first
	if (wl_display_roundtrip(display) < 0)
		exit(1);
	// once is the release itself. None at all: it was too busy to tell
	bool tap = !mixed && used == 1 && held <= longest;
	forget();
	if (tap)
		puts("tap");
}

static int on_key(sd_bus_message *m, void *data, sd_bus_error *e) {
	int released;
	uint32_t mods, key;
	(void)data, (void)e;
	int r = sd_bus_message_read(m, "buu", &released, &mods, &key);
	if (r < 0)
		return r;
	if (key != supers[0] && key != supers[1])
		return 0;
	if (released)
		release(key);
	else
		press(key);
	return 0;
}

static int on_owner(sd_bus_message *m, void *data, sd_bus_error *e) {
	(void)m, (void)data, (void)e;
	exit(1); // another niri, which was asked for nothing
}

static int grab(sd_bus *bus) {
	sd_bus_message *m = NULL;
	int r = sd_bus_message_new_method_call(bus, &m, NAME, PATH, IFACE, "SetKeyGrabs");
	if (r >= 0)
		r = sd_bus_message_append(m, "au", 0); // no key becomes a modifier
	if (r >= 0)
		r = sd_bus_message_open_container(m, 'a', "(uu)");
	for (size_t i = 0; r >= 0 && i < 2; i++)
		for (uint32_t mods = 0; r >= 0 && mods <= (LOCK | NUM | SUPER); mods++)
			if (!(mods & ~(LOCK | NUM | SUPER)))
				r = sd_bus_message_append(m, "(uu)", supers[i], mods);
	if (r >= 0)
		r = sd_bus_message_close_container(m);
	if (r >= 0)
		r = sd_bus_call(bus, m, 0, NULL, NULL);
	sd_bus_message_unref(m);
	return r;
}

static void on_global(void *data, struct wl_registry *r, uint32_t id, const char *name, uint32_t version) {
	(void)data;
	if (!strcmp(name, wl_seat_interface.name) && !seat)
		seat = wl_registry_bind(r, id, &wl_seat_interface, 1);
	else if (!strcmp(name, ext_idle_notifier_v1_interface.name) && version >= 2)
		notifier = wl_registry_bind(r, id, &ext_idle_notifier_v1_interface, 2);
}
static void on_global_gone(void *data, struct wl_registry *r, uint32_t id) {
	(void)data, (void)r, (void)id;
}
static const struct wl_registry_listener globals = {on_global, on_global_gone};

static int fail(const char *what, int r) {
	fprintf(stderr, "pole-mod: %s: %s\n", what, strerror(-r));
	return 1;
}

int main(int argc, char **argv) {
	longest = argc > 1 ? atoi(argv[1]) : 0;
	if (longest <= 0) {
		fprintf(stderr, "usage: pole-mod <ms>\n");
		return 2;
	}
	setvbuf(stdout, NULL, _IOLBF, 0);

	display = wl_display_connect(NULL);
	if (!display)
		return fail("no Wayland", -errno);
	wl_registry_add_listener(wl_display_get_registry(display), &globals, NULL);
	wl_display_roundtrip(display);
	if (!seat || !notifier) {
		fprintf(stderr, "pole-mod: ext-idle-notify 2 is missing\n");
		return 2;
	}

	sd_bus *bus = NULL;
	int r = sd_bus_open_user(&bus);
	if (r < 0)
		return fail("no session bus", r);
	if ((r = sd_bus_match_signal(bus, NULL, NAME, PATH, IFACE, "KeyEvent", on_key, NULL)) < 0
		|| (r = sd_bus_add_match(bus, NULL, "type='signal',sender='org.freedesktop.DBus',"
			"member='NameOwnerChanged',arg0='" NAME "'", on_owner, NULL)) < 0
		|| (r = grab(bus)) < 0)
		return fail("niri does not lend Super", r);
	puts("ready");

	for (;;) {
		while ((r = sd_bus_process(bus, NULL)) > 0)
			;
		if (r < 0)
			return fail("the bus went away", r);
		// not wl_display_dispatch, which waits when what came is not for us to see
		while (wl_display_prepare_read(display) < 0)
			if (wl_display_dispatch_pending(display) < 0)
				return fail("niri went away", -errno);
		if (wl_display_flush(display) < 0 && errno != EAGAIN)
			return fail("niri went away", -errno);
		struct pollfd fds[] = {
			{sd_bus_get_fd(bus), sd_bus_get_events(bus), 0},
			{wl_display_get_fd(display), POLLIN, 0},
			{STDOUT_FILENO, 0, 0}, // Pole went away
		};
		if (poll(fds, 3, -1) < 0) {
			wl_display_cancel_read(display);
			if (errno == EINTR)
				continue;
			return fail("poll", -errno);
		}
		if (fds[1].revents)
			r = wl_display_read_events(display);
		else
			wl_display_cancel_read(display);
		if (r < 0 || wl_display_dispatch_pending(display) < 0)
			return fail("niri went away", -errno);
		if (fds[2].revents & (POLLERR | POLLHUP))
			return 0;
	}
}
