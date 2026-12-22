// pole-frames <app id>: how many frames a second a game shows, one number a line, once a
// second. It writes nothing while it does not know.
//
// It is an ordinary X11 program that asks the X server to be told when a window of that
// class has shown a frame (the Present extension). Nothing is loaded into the game, and
// the game is not touched or read. Every frame the game hands over counts, those above
// the screen's rate too. A game that speaks Wayland by itself is not in the X server, and
// then nothing is written.

#include <poll.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <xcb/present.h>
#include <xcb/xcb.h>

enum { MOST = 256, DEEPEST = 6 };

struct heard {
    xcb_window_t window;
    xcb_present_event_t id;
    unsigned frames;
    bool alive;
};

static xcb_connection_t *x;
static struct heard windows[MOST];
static int count;

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}

// WM_CLASS is two strings, one after the other: the instance and the class. The class is
// what xwayland-satellite gives niri as the app id.
static bool is_app(xcb_window_t window, const char *app) {
    xcb_get_property_reply_t *p = xcb_get_property_reply(x,
        xcb_get_property(x, 0, window, XCB_ATOM_WM_CLASS, XCB_ATOM_STRING, 0, 128), NULL);
    if (!p)
        return false;
    const char *text = xcb_get_property_value(p);
    const int length = xcb_get_property_value_length(p);
    const int instance = strnlen(text, length) + 1;
    const int left = length - instance;
    const bool is = left > 0 && strnlen(text + instance, left) == strlen(app)
        && !strncmp(text + instance, app, strlen(app));
    free(p);
    return is;
}

// a game may show its frames in a window inside its own: Wine does
static void listen(xcb_window_t window, int depth) {
    int i = 0;
    while (i < count && windows[i].window != window)
        i++;
    if (i == count && count < MOST) {
        windows[count++] = (struct heard){ .window = window, .id = xcb_generate_id(x) };
        xcb_present_select_input(x, windows[i].id, window, XCB_PRESENT_EVENT_MASK_COMPLETE_NOTIFY);
    }
    if (i < count)
        windows[i].alive = true;
    if (depth == DEEPEST)
        return;
    xcb_query_tree_reply_t *t = xcb_query_tree_reply(x, xcb_query_tree(x, window), NULL);
    if (!t)
        return;
    const xcb_window_t *children = xcb_query_tree_children(t);
    for (int c = 0; c < xcb_query_tree_children_length(t); c++)
        listen(children[c], depth + 1);
    free(t);
}

static void look(xcb_window_t root, const char *app) {
    for (int i = 0; i < count; i++)
        windows[i].alive = false;
    xcb_query_tree_reply_t *t = xcb_query_tree_reply(x, xcb_query_tree(x, root), NULL);
    if (t) {
        const xcb_window_t *children = xcb_query_tree_children(t);
        for (int c = 0; c < xcb_query_tree_children_length(t); c++)
            if (is_app(children[c], app))
                listen(children[c], 0);
        free(t);
    }
    int kept = 0;
    for (int i = 0; i < count; i++)
        if (windows[i].alive)
            windows[kept++] = windows[i];
    count = kept;
}

int main(int argc, char **argv) {
    if (argc != 2)
        return 2;
    x = xcb_connect(NULL, NULL);
    if (xcb_connection_has_error(x))
        return 1;
    const xcb_query_extension_reply_t *present = xcb_get_extension_data(x, &xcb_present_id);
    if (!present || !present->present)
        return 1;
    free(xcb_present_query_version_reply(x, xcb_present_query_version(x, 1, 2), NULL));
    const xcb_window_t root = xcb_setup_roots_iterator(xcb_get_setup(x)).data->root;

    bool known = false; // it has shown a frame, so none in a second is a true 0
    double from = now();
    look(root, argv[1]);
    xcb_flush(x);
    struct pollfd wait = { .fd = xcb_get_file_descriptor(x), .events = POLLIN };

    while (!xcb_connection_has_error(x)) {
        const double left = from + 1 - now();
        // a few wakes a second, not one for each frame
        if (left > 0)
            usleep((left < 0.25 ? left : 0.25) * 1e6);
        poll(&wait, 1, 0);

        for (xcb_generic_event_t *e; (e = xcb_poll_for_event(x)); free(e)) {
            const xcb_present_complete_notify_event_t *done = (void *)e;
            if ((e->response_type & 0x7f) != XCB_GE_GENERIC || done->extension != present->major_opcode
                || done->event_type != XCB_PRESENT_COMPLETE_NOTIFY || done->kind != XCB_PRESENT_COMPLETE_KIND_PIXMAP)
                continue;
            for (int i = 0; i < count; i++)
                if (windows[i].window == done->window)
                    windows[i].frames++;
        }
        const double time = now();
        if (time - from < 1)
            continue;

        // one window is the game's picture, the others are around it
        unsigned most = 0;
        for (int i = 0; i < count; i++) {
            if (windows[i].frames > most)
                most = windows[i].frames;
            windows[i].frames = 0;
        }
        known = count > 0 && (known || most > 0);
        if (known && printf("%.0f\n", most / (time - from)) > 0 && fflush(stdout))
            return 0;
        from = time;
        look(root, argv[1]);
        xcb_flush(x);
    }
    return 1;
}
