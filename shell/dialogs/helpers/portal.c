// pole-portal: the ScreenCast part of the desktop portal, for niri.
//
// An app asks xdg-desktop-portal to share the screen, which asks this program.
// It asks Pole, over the socket pole-share.sock, which screen or window; then it
// opens the stream with niri, the way GNOME's portal does. Nothing is remembered:
// every share is asked. Started by D-Bus when it is first needed.
//
// To Pole:   share <types> <app id>      types: 1 screens, 2 windows, 3 both
// From Pole: screen <connector> | window <niri id> | anything else is no
// Either side closing the connection means no.
#include <ctype.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <systemd/sd-bus.h>
#include <systemd/sd-event.h>
#include <unistd.h>

#define NAME "org.freedesktop.impl.portal.desktop.pole"
#define PATH "/org/freedesktop/portal/desktop"
#define CAST "org.gnome.Mutter.ScreenCast"

enum { DONE, CANCELLED, FAILED }; // the portal's answers
enum { SCREEN = 1, WINDOW = 2 };
#define ANSWER_WAIT (10 * 1000000ull) // for niri to open the stream, in us

typedef struct Session {
	struct Session *next;
	char *path, *cast; // the portal's object and niri's
	uint32_t types, cursor;
	sd_bus_slot *object, *closed;

	// while Start waits
	sd_bus_message *start;
	sd_bus_slot *request, *added;
	sd_event_source *answer, *late;
	int fd;
	char line[256];
	size_t length;
	uint32_t kind;
	int32_t x, y, w, h;
} Session;

static sd_bus *bus;
static sd_event *loop;
static Session *sessions;

static Session *find(const char *path) {
	Session *s = sessions;
	while (s && strcmp(s->path, path))
		s = s->next;
	return s;
}

static void stop_cast(Session *s) {
	s->closed = sd_bus_slot_unref(s->closed);
	if (s->cast)
		sd_bus_call_method_async(bus, NULL, CAST, s->cast, CAST ".Session", "Stop", NULL, NULL, NULL);
	free(s->cast);
	s->cast = NULL;
}

// The answer to Start, once.
static void answer(Session *s, uint32_t code, uint32_t node) {
	sd_bus_message *reply = NULL;
	if (!s->start)
		return;
	if (sd_bus_message_new_method_return(s->start, &reply) >= 0) {
		sd_bus_message_append(reply, "u", code);
		sd_bus_message_open_container(reply, 'a', "{sv}");
		if (code == DONE) {
			sd_bus_message_open_container(reply, 'e', "sv");
			sd_bus_message_append(reply, "s", "streams");
			sd_bus_message_open_container(reply, 'v', "a(ua{sv})");
			if (s->kind == SCREEN)
				sd_bus_message_append(reply, "a(ua{sv})", 1, node, 3, "source_type", "u", s->kind,
				                      "position", "(ii)", s->x, s->y, "size", "(ii)", s->w, s->h);
			else
				sd_bus_message_append(reply, "a(ua{sv})", 1, node, 1, "source_type", "u", s->kind);
			sd_bus_message_close_container(reply);
			sd_bus_message_close_container(reply);
		}
		sd_bus_message_close_container(reply);
		sd_bus_send(bus, reply, NULL);
	}
	sd_bus_message_unref(reply);
	s->start = sd_bus_message_unref(s->start);
	s->request = sd_bus_slot_unref(s->request);
	s->added = sd_bus_slot_unref(s->added);
	s->answer = sd_event_source_disable_unref(s->answer);
	s->late = sd_event_source_disable_unref(s->late);
	if (s->fd >= 0)
		close(s->fd);
	s->fd = -1;
	if (code != DONE)
		stop_cast(s);
}

static void drop(Session *s) {
	Session **at = &sessions;
	answer(s, CANCELLED, 0);
	stop_cast(s);
	while (*at != s)
		at = &(*at)->next;
	*at = s->next;
	sd_bus_slot_unref(s->object);
	free(s->path);
	free(s);
}

static int on_added(sd_bus_message *m, void *data, sd_bus_error *e) {
	uint32_t node;
	(void)e;
	if (sd_bus_message_read(m, "u", &node) >= 0)
		answer(data, DONE, node);
	return 0;
}

// niri ended it: the window is gone, or somebody stopped it there
static int on_closed(sd_bus_message *m, void *data, sd_bus_error *e) {
	Session *s = data;
	(void)m, (void)e;
	free(s->cast);
	s->cast = NULL;
	answer(s, FAILED, 0);
	sd_bus_emit_signal(bus, s->path, "org.freedesktop.impl.portal.Session", "Closed", NULL);
	return 0;
}

static int on_late(sd_event_source *source, uint64_t now, void *data) {
	(void)source, (void)now;
	fprintf(stderr, "pole-portal: niri did not open the stream\n");
	answer(data, FAILED, 0);
	return 0;
}

static int cast(Session *s, const char *target) {
	sd_bus_message *reply = NULL;
	const char *path;
	uint32_t cursor = s->cursor == 2 ? 1 : s->cursor == 4 ? 2 : 0; // the portal's numbers to niri's
	int r = sd_bus_call_method(bus, CAST, "/org/gnome/Mutter/ScreenCast", CAST, "CreateSession", NULL, &reply, "a{sv}", 0);
	if (r < 0 || (r = sd_bus_message_read(reply, "o", &path)) < 0)
		goto out;
	s->cast = strdup(path);
	reply = sd_bus_message_unref(reply);
	if (s->kind == SCREEN)
		r = sd_bus_call_method(bus, CAST, s->cast, CAST ".Session", "RecordMonitor", NULL, &reply, "sa{sv}",
		                       target, 1, "cursor-mode", "u", cursor);
	else
		r = sd_bus_call_method(bus, CAST, s->cast, CAST ".Session", "RecordWindow", NULL, &reply, "a{sv}", 2,
		                       "window-id", "t", strtoull(target, NULL, 10), "cursor-mode", "u", cursor);
	if (r < 0 || (r = sd_bus_message_read(reply, "o", &path)) < 0)
		goto out;
	if (s->kind == SCREEN) {
		sd_bus_message *said = NULL;
		const char *key;
		if (sd_bus_get_property(bus, CAST, path, CAST ".Stream", "Parameters", NULL, &said, "a{sv}") >= 0) {
			sd_bus_message_enter_container(said, 'a', "{sv}");
			while (sd_bus_message_enter_container(said, 'e', "sv") > 0) {
				sd_bus_message_read(said, "s", &key);
				if (!strcmp(key, "position"))
					sd_bus_message_read(said, "v", "(ii)", &s->x, &s->y);
				else if (!strcmp(key, "size"))
					sd_bus_message_read(said, "v", "(ii)", &s->w, &s->h);
				else
					sd_bus_message_skip(said, "v");
				sd_bus_message_exit_container(said);
			}
		}
		sd_bus_message_unref(said);
	}
	if ((r = sd_bus_match_signal(bus, &s->added, CAST, path, CAST ".Stream", "PipeWireStreamAdded", on_added, s)) < 0 ||
	    (r = sd_bus_match_signal(bus, &s->closed, CAST, s->cast, CAST ".Session", "Closed", on_closed, s)) < 0)
		goto out;
	sd_event_add_time_relative(loop, &s->late, CLOCK_MONOTONIC, ANSWER_WAIT, 0, on_late, s);
	r = sd_bus_call_method(bus, CAST, s->cast, CAST ".Session", "Start", NULL, NULL, NULL);
out:
	sd_bus_message_unref(reply);
	if (r < 0)
		fprintf(stderr, "pole-portal: niri would not share: %s\n", strerror(-r));
	return r;
}

static int on_answer(sd_event_source *source, int fd, uint32_t events, void *data) {
	Session *s = data;
	(void)source, (void)events;
	ssize_t n = read(fd, s->line + s->length, sizeof s->line - 1 - s->length);
	if (n < 0 && (errno == EAGAIN || errno == EINTR))
		return 0;
	if (n > 0)
		s->length += n;
	s->line[s->length] = 0;
	char *end = strchr(s->line, '\n');
	if (n > 0 && !end && s->length < sizeof s->line - 1)
		return 0; // the rest is on its way
	if (end)
		*end = 0;
	s->answer = sd_event_source_disable_unref(s->answer);
	s->kind = !end ? 0 : !strncmp(s->line, "screen ", 7) ? SCREEN : !strncmp(s->line, "window ", 7) ? WINDOW : 0;
	if (!s->kind || !(s->kind & s->types))
		answer(s, CANCELLED, 0);
	else if (cast(s, s->line + 7) < 0)
		answer(s, FAILED, 0);
	return 0;
}

static int ask(Session *s, const char *app) {
	struct sockaddr_un to = {.sun_family = AF_UNIX};
	const char *run = getenv("XDG_RUNTIME_DIR");
	char line[256], clean[128];
	size_t n = 0;
	for (; *app && n < sizeof clean - 1; app++)
		if (isalnum((unsigned char)*app) || strchr("._-", *app))
			clean[n++] = *app;
	clean[n] = 0;
	if (!run || snprintf(to.sun_path, sizeof to.sun_path, "%s/pole-share.sock", run) >= (int)sizeof to.sun_path)
		return -ENOENT;
	s->fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
	if (s->fd < 0 || connect(s->fd, (struct sockaddr *)&to, sizeof to) < 0)
		return -errno;
	fcntl(s->fd, F_SETFL, O_NONBLOCK);
	int length = snprintf(line, sizeof line, "share %u %s\n", s->types, clean);
	if (send(s->fd, line, length, MSG_NOSIGNAL) != length)
		return -EIO;
	s->length = 0;
	return sd_event_add_io(loop, &s->answer, s->fd, EPOLLIN, on_answer, s);
}

// ── what xdg-desktop-portal calls ────────────────────────────────────────

static int session_close(sd_bus_message *m, void *data, sd_bus_error *e) {
	(void)e;
	int r = sd_bus_reply_method_return(m, NULL);
	drop(data);
	return r;
}
static int request_close(sd_bus_message *m, void *data, sd_bus_error *e) {
	(void)e;
	int r = sd_bus_reply_method_return(m, NULL);
	answer(data, CANCELLED, 0);
	return r;
}
static int one(sd_bus *b, const char *path, const char *iface, const char *property, sd_bus_message *reply, void *data, sd_bus_error *e) {
	(void)b, (void)path, (void)iface, (void)property, (void)data, (void)e;
	return sd_bus_message_append(reply, "u", 1);
}
static const sd_bus_vtable session_vtable[] = {
	SD_BUS_VTABLE_START(0),
	SD_BUS_METHOD("Close", NULL, NULL, session_close, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_SIGNAL("Closed", NULL, 0),
	SD_BUS_PROPERTY("version", "u", one, 0, SD_BUS_VTABLE_PROPERTY_CONST),
	SD_BUS_VTABLE_END,
};
static const sd_bus_vtable request_vtable[] = {
	SD_BUS_VTABLE_START(0),
	SD_BUS_METHOD("Close", NULL, NULL, request_close, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_VTABLE_END,
};

static int create_session(sd_bus_message *m, void *data, sd_bus_error *e) {
	const char *handle, *path, *app;
	(void)data;
	int r = sd_bus_message_read(m, "oos", &handle, &path, &app);
	if (r < 0)
		return r;
	if (find(path))
		return sd_bus_error_set(e, SD_BUS_ERROR_INVALID_ARGS, "that session exists");
	Session *s = calloc(1, sizeof *s);
	if (!s)
		return -ENOMEM;
	s->path = strdup(path);
	s->types = SCREEN;
	s->cursor = 1;
	s->fd = -1;
	r = sd_bus_add_object_vtable(bus, &s->object, path, "org.freedesktop.impl.portal.Session", session_vtable, s);
	if (r < 0) {
		free(s->path);
		free(s);
		return r;
	}
	s->next = sessions;
	sessions = s;
	return sd_bus_reply_method_return(m, "ua{sv}", DONE, 1, "session_id", "s", path);
}

static int select_sources(sd_bus_message *m, void *data, sd_bus_error *e) {
	const char *handle, *path, *app, *key;
	(void)data;
	int r = sd_bus_message_read(m, "oos", &handle, &path, &app);
	if (r < 0)
		return r;
	Session *s = find(path);
	if (!s)
		return sd_bus_error_set(e, SD_BUS_ERROR_INVALID_ARGS, "no such session");
	if ((r = sd_bus_message_enter_container(m, 'a', "{sv}")) < 0)
		return r;
	while ((r = sd_bus_message_enter_container(m, 'e', "sv")) > 0) {
		uint32_t value = 0;
		sd_bus_message_read(m, "s", &key);
		if (!strcmp(key, "types") && sd_bus_message_read(m, "v", "u", &value) >= 0)
			s->types = value & (SCREEN | WINDOW) ? value & (SCREEN | WINDOW) : SCREEN;
		else if (!strcmp(key, "cursor_mode") && sd_bus_message_read(m, "v", "u", &value) >= 0)
			s->cursor = value;
		else if (strcmp(key, "types") && strcmp(key, "cursor_mode"))
			sd_bus_message_skip(m, "v");
		if ((r = sd_bus_message_exit_container(m)) < 0)
			return r;
	}
	return sd_bus_reply_method_return(m, "ua{sv}", DONE, 0);
}

static int start(sd_bus_message *m, void *data, sd_bus_error *e) {
	const char *handle, *path, *app, *parent;
	(void)data;
	int r = sd_bus_message_read(m, "ooss", &handle, &path, &app, &parent);
	if (r < 0)
		return r;
	Session *s = find(path);
	if (!s || s->start || s->cast)
		return sd_bus_error_set(e, SD_BUS_ERROR_INVALID_ARGS, "no such session, or it already started");
	s->start = sd_bus_message_ref(m);
	sd_bus_add_object_vtable(bus, &s->request, handle, "org.freedesktop.impl.portal.Request", request_vtable, s);
	r = ask(s, app);
	if (r < 0) {
		fprintf(stderr, "pole-portal: pole does not answer: %s\n", strerror(-r));
		answer(s, FAILED, 0);
	}
	return 1;
}

static int number(sd_bus *b, const char *path, const char *iface, const char *property, sd_bus_message *reply, void *data, sd_bus_error *e) {
	(void)b, (void)path, (void)iface, (void)data, (void)e;
	return sd_bus_message_append(reply, "u", !strcmp(property, "AvailableSourceTypes") ? SCREEN | WINDOW
	                                         : !strcmp(property, "AvailableCursorModes") ? 1 | 2 | 4
	                                                                                     : 3); // 4 is where remembering starts
}
static const sd_bus_vtable portal_vtable[] = {
	SD_BUS_VTABLE_START(0),
	SD_BUS_METHOD("CreateSession", "oosa{sv}", "ua{sv}", create_session, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_METHOD("SelectSources", "oosa{sv}", "ua{sv}", select_sources, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_METHOD("Start", "oossa{sv}", "ua{sv}", start, SD_BUS_VTABLE_UNPRIVILEGED),
	SD_BUS_PROPERTY("AvailableSourceTypes", "u", number, 0, SD_BUS_VTABLE_PROPERTY_CONST),
	SD_BUS_PROPERTY("AvailableCursorModes", "u", number, 0, SD_BUS_VTABLE_PROPERTY_CONST),
	SD_BUS_PROPERTY("version", "u", number, 0, SD_BUS_VTABLE_PROPERTY_CONST),
	SD_BUS_VTABLE_END,
};

// niri keeps a stream until it is told to stop, whoever asked
static int on_signal(sd_event_source *source, const struct signalfd_siginfo *info, void *data) {
	(void)source, (void)info, (void)data;
	while (sessions)
		drop(sessions);
	return sd_event_exit(loop, 0); // which sends what is waiting
}

int main(void) {
	sigset_t signals;
	int r;
	sigemptyset(&signals);
	sigaddset(&signals, SIGTERM);
	sigaddset(&signals, SIGINT);
	sigprocmask(SIG_BLOCK, &signals, NULL);
	if ((r = sd_event_default(&loop)) < 0 || (r = sd_bus_open_user(&bus)) < 0 ||
	    (r = sd_bus_attach_event(bus, loop, 0)) < 0 ||
	    (r = sd_bus_add_object_vtable(bus, NULL, PATH, "org.freedesktop.impl.portal.ScreenCast", portal_vtable, NULL)) < 0 ||
	    (r = sd_bus_request_name(bus, NAME, 0)) < 0) {
		fprintf(stderr, "pole-portal: %s\n", strerror(-r));
		return 1;
	}
	sd_event_add_signal(loop, NULL, SIGTERM, on_signal, NULL);
	sd_event_add_signal(loop, NULL, SIGINT, on_signal, NULL);
	r = sd_event_loop(loop);
	sd_bus_flush_close_unref(bus);
	return r < 0;
}
