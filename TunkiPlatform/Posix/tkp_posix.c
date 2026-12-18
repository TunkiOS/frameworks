/*
 * The platform abstraction layer for systems with POSIX threads and clocks
 * (Linux, Android, ChromeOS), as one shared library. It is headless: windows
 * are records with a frame and a title, the clipboard is in the process, and
 * events come from the window calls and from timers. A backend that draws
 * (Wayland, an Android surface) replaces the window functions and feeds
 * `post` with input; the loop, timers and clipboard stay as they are.
 */
#include "TKP.h"
#include "TKPDisplay.h"
#include "TKPStorage.h"

#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

struct __TKPWindow {
    char *title;
    TKPRect frame;
    bool visible;
    bool text_input;
    TKPRect caret;
    struct __TKPWindow *next;
};

struct __TKPTimer {
    double due;
    double interval;
    bool repeats;
    void (*callback)(void *);
    void *context;
    struct __TKPTimer *next;
};

typedef struct queued_event {
    TKPEvent event;
    struct queued_event *next;
} queued_event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t wakeup = PTHREAD_COND_INITIALIZER;
static TKPHost host;
static bool started;
static bool woken;
static bool stopping;

typedef struct posted_call {
    void (*function)(void *);
    void *context;
    struct posted_call *next;
} posted_call;
static posted_call *calls_head, *calls_tail;
static queued_event *queue_head, *queue_tail;
static struct __TKPWindow *windows;
static struct __TKPTimer *timers;
static char *clipboard;

static double now_seconds(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec / 1e9;
}

/* Adds an event for the next turn of the loop. */
static void post(TKPEventType type, TKPWindowRef window, void (*fill)(TKPEvent *, const void *), const void *argument) {
    queued_event *item = calloc(1, sizeof *item);
    if (!item) return;
    item->event.size = sizeof(TKPEvent);
    item->event.type = type;
    item->event.timestamp = now_seconds();
    item->event.window = window;
    if (fill) fill(&item->event, argument);
    pthread_mutex_lock(&lock);
    if (queue_tail) queue_tail->next = item; else queue_head = item;
    queue_tail = item;
    pthread_cond_broadcast(&wakeup);
    pthread_mutex_unlock(&lock);
}

static void fill_size(TKPEvent *event, const void *argument) { event->u.resized.size = *(const TKPSize *)argument; }
static void fill_origin(TKPEvent *event, const void *argument) { event->u.moved.origin = *(const TKPPoint *)argument; }

static TKPStatus posix_initialize(const TKPHost *given) {
    if (!given || given->size < sizeof(uint32_t) * 2 + sizeof(void *) * 2 || !given->deliverEvent) return kTKPStatusInvalid;
    host = *given;
    started = true;
    return kTKPStatusSuccess;
}

static void posix_shutdown(void) {
    pthread_mutex_lock(&lock);
    while (queue_head) { queued_event *next = queue_head->next; free(queue_head); queue_head = next; }
    queue_tail = NULL;
    while (calls_head) { posted_call *next = calls_head->next; free(calls_head); calls_head = next; }
    calls_tail = NULL;
    stopping = false;
    while (timers) { struct __TKPTimer *next = timers->next; free(timers); timers = next; }
    while (windows) { struct __TKPWindow *next = windows->next; free(windows->title); free(windows); windows = next; }
    free(clipboard);
    clipboard = NULL;
    started = false;
    woken = false;
    pthread_mutex_unlock(&lock);
}

static void posix_free(void *pointer) { free(pointer); }
static double posix_monotonic_time(void) { return now_seconds(); }

static void posix_wake(void) {
    pthread_mutex_lock(&lock);
    woken = true;
    pthread_cond_broadcast(&wakeup);
    pthread_mutex_unlock(&lock);
}

/* The soonest due time among the timers, or a negative number with none. */
static double next_due(void) {
    double soonest = -1;
    for (struct __TKPTimer *t = timers; t; t = t->next)
        if (soonest < 0 || t->due < soonest) soonest = t->due;
    return soonest;
}

static size_t posix_pump_events(double timeout) {
    if (!started) return 0;
    double deadline = timeout < 0 ? -1 : now_seconds() + timeout;
    pthread_mutex_lock(&lock);
    for (;;) {
        double due = next_due();
        double stop = deadline;
        if (due >= 0 && (stop < 0 || due < stop)) stop = due;
        if (queue_head || calls_head || woken || (stop >= 0 && now_seconds() >= stop)) break;
        if (stop < 0) {
            pthread_cond_wait(&wakeup, &lock);
        } else {
            double remaining = stop - now_seconds();
            struct timespec at;
            clock_gettime(CLOCK_REALTIME, &at);
            double seconds = (double)at.tv_sec + (double)at.tv_nsec / 1e9 + remaining;
            at.tv_sec = (time_t)seconds;
            at.tv_nsec = (long)((seconds - (double)at.tv_sec) * 1e9);
            pthread_cond_timedwait(&wakeup, &lock, &at);
        }
    }
    bool was_woken = woken;
    woken = false;
    queued_event *batch = queue_head;
    queue_head = queue_tail = NULL;
    posted_call *calls = calls_head;
    calls_head = calls_tail = NULL;
    pthread_mutex_unlock(&lock);

    size_t delivered = 0;
    if (was_woken) {
        TKPEvent event = { .size = sizeof event, .type = kTKPEventWake, .timestamp = now_seconds() };
        host.deliverEvent(host.context, &event);
        delivered++;
    }
    while (calls) {
        posted_call *next = calls->next;
        calls->function(calls->context);
        free(calls);
        delivered++;
        calls = next;
    }
    while (batch) {
        queued_event *next = batch->next;
        host.deliverEvent(host.context, &batch->event);
        free(batch);
        delivered++;
        batch = next;
    }

    /* Timers that came due run once each; a repeating one is set from now. */
    double current = now_seconds();
    for (;;) {
        struct __TKPTimer *fire = NULL;
        pthread_mutex_lock(&lock);
        for (struct __TKPTimer *t = timers; t; t = t->next)
            if (t->due <= current && (!fire || t->due < fire->due)) fire = t;
        void (*callback)(void *) = NULL;
        void *context = NULL;
        if (fire) {
            callback = fire->callback;
            context = fire->context;
            if (fire->repeats) {
                fire->due = current + fire->interval;
            } else {
                struct __TKPTimer **link = &timers;
                while (*link != fire) link = &(*link)->next;
                *link = fire->next;
                free(fire);
            }
        }
        pthread_mutex_unlock(&lock);
        if (!fire) break;
        callback(context);
        delivered++;
    }
    return delivered;
}


static void posix_run(void) {
    pthread_mutex_lock(&lock);
    stopping = false;
    pthread_mutex_unlock(&lock);
    for (;;) {
        posix_pump_events(-1);
        pthread_mutex_lock(&lock);
        bool done = stopping;
        stopping = false;
        pthread_mutex_unlock(&lock);
        if (done) return;
    }
}

static void posix_stop(void) {
    pthread_mutex_lock(&lock);
    stopping = true;
    woken = true;
    pthread_cond_broadcast(&wakeup);
    pthread_mutex_unlock(&lock);
}

static TKPStatus posix_post_callback(void (*function)(void *), void *context) {
    if (!function) return kTKPStatusInvalid;
    posted_call *call = calloc(1, sizeof *call);
    if (!call) return kTKPStatusNoMemory;
    call->function = function;
    call->context = context;
    pthread_mutex_lock(&lock);
    if (calls_tail) calls_tail->next = call; else calls_head = call;
    calls_tail = call;
    pthread_cond_broadcast(&wakeup);
    pthread_mutex_unlock(&lock);
    return kTKPStatusSuccess;
}

static TKPStatus posix_random_bytes(void *bytes, size_t length) {
    if (!bytes && length) return kTKPStatusInvalid;
    int descriptor = open("/dev/urandom", O_RDONLY | O_CLOEXEC);
    if (descriptor < 0) return kTKPStatusUnavailable;
    size_t done = 0;
    while (done < length) {
        ssize_t count = read(descriptor, (char *)bytes + done, length - done);
        if (count < 0 && errno == EINTR) continue;
        if (count <= 0) { close(descriptor); return kTKPStatusUnavailable; }
        done += (size_t)count;
    }
    close(descriptor);
    return kTKPStatusSuccess;
}

static void posix_log(TKPLogLevel level, const char *subsystem, const char *message) {
    static const char *const names[] = { "debug", "info", "error" };
    fprintf(stderr, "[%s] %s: %s\n", (unsigned)level < 3 ? names[level] : "?", subsystem ? subsystem : "", message ? message : "");
}

static TKPStatus posix_timer_create(double interval, bool repeats, void (*callback)(void *), void *context, TKPTimerRef *out) {
    if (!callback || !out || interval < 0) return kTKPStatusInvalid;
    struct __TKPTimer *timer = calloc(1, sizeof *timer);
    if (!timer) return kTKPStatusNoMemory;
    timer->interval = interval;
    timer->repeats = repeats;
    timer->callback = callback;
    timer->context = context;
    timer->due = now_seconds() + interval;
    pthread_mutex_lock(&lock);
    timer->next = timers;
    timers = timer;
    pthread_cond_broadcast(&wakeup);
    pthread_mutex_unlock(&lock);
    *out = timer;
    return kTKPStatusSuccess;
}

static void posix_timer_cancel(TKPTimerRef timer) {
    pthread_mutex_lock(&lock);
    for (struct __TKPTimer **link = &timers; *link; link = &(*link)->next) {
        if (*link == timer) { *link = timer->next; free(timer); break; }
    }
    pthread_mutex_unlock(&lock);
}

static char *copy_string(const char *text) {
    size_t length = strlen(text) + 1;
    char *copy = malloc(length);
    if (copy) memcpy(copy, text, length);
    return copy;
}

static TKPStatus posix_window_create(const TKPWindowConfig *config, TKPWindowRef *out) {
    if (!config || !out) return kTKPStatusInvalid;
    struct __TKPWindow *window = calloc(1, sizeof *window);
    if (!window) return kTKPStatusNoMemory;
    window->title = copy_string(config->title ? config->title : "");
    window->frame = config->frame;
    pthread_mutex_lock(&lock);
    window->next = windows;
    windows = window;
    pthread_mutex_unlock(&lock);
    *out = window;
    return kTKPStatusSuccess;
}

static void posix_window_destroy(TKPWindowRef window) {
    pthread_mutex_lock(&lock);
    for (struct __TKPWindow **link = &windows; *link; link = &(*link)->next) {
        if (*link == window) { *link = window->next; free(window->title); free(window); break; }
    }
    pthread_mutex_unlock(&lock);
}

static void posix_window_set_title(TKPWindowRef window, const char *title) {
    char *copy = copy_string(title ? title : "");
    if (!copy) return;
    free(window->title);
    window->title = copy;
}

static TKPRect posix_window_get_frame(TKPWindowRef window) { return window->frame; }

static void posix_window_set_frame(TKPWindowRef window, TKPRect frame) {
    TKPRect old = window->frame;
    window->frame = frame;
    if (old.size.width != frame.size.width || old.size.height != frame.size.height)
        post(kTKPEventWindowResized, window, fill_size, &frame.size);
    if (old.origin.x != frame.origin.x || old.origin.y != frame.origin.y)
        post(kTKPEventWindowMoved, window, fill_origin, &frame.origin);
}

static void posix_window_set_visible(TKPWindowRef window, bool visible) { window->visible = visible; }
static void posix_window_request_redraw(TKPWindowRef window) { post(kTKPEventWindowRedraw, window, NULL, NULL); }

static void *posix_window_native_surface(TKPWindowRef window, TKPSurfaceKind *kind) {
    (void)window;
    if (kind) *kind = kTKPSurfaceNone;
    return NULL;
}

static size_t posix_display_count(void) { return 1; }

static TKPStatus posix_display_info(size_t index, TKPDisplayInfo *info) {
    if (index != 0 || !info) return kTKPStatusInvalid;
    info->frame = (TKPRect){ { 0, 0 }, { 1024, 768 } };
    info->scale = 1;
    info->refreshRate = 60;
    return kTKPStatusSuccess;
}

static char *posix_clipboard_copy_text(void) {
    pthread_mutex_lock(&lock);
    char *copy = clipboard ? copy_string(clipboard) : NULL;
    pthread_mutex_unlock(&lock);
    return copy;
}

static TKPStatus posix_clipboard_set_text(const char *text) {
    if (!text) return kTKPStatusInvalid;
    char *copy = copy_string(text);
    if (!copy) return kTKPStatusNoMemory;
    pthread_mutex_lock(&lock);
    free(clipboard);
    clipboard = copy;
    pthread_mutex_unlock(&lock);
    return kTKPStatusSuccess;
}

static void posix_text_input_begin(TKPWindowRef window) { window->text_input = true; }
static void posix_text_input_set_caret(TKPWindowRef window, TKPRect caret) { window->caret = caret; }
static void posix_text_input_end(TKPWindowRef window) { window->text_input = false; }


/* The display extension: a link is a repeating timer at the display's rate,
 * and a headless window takes frames and discards them. */
struct __TKPDisplayLink {
    void (*callback)(void *, double, double);
    void *context;
    double duration;
    TKPTimerRef timer;
};

static void link_fire(void *context) {
    struct __TKPDisplayLink *link = context;
    double now = now_seconds();
    link->callback(link->context, now, now + link->duration);
}

static TKPStatus display_link_create(size_t display, void (*callback)(void *, double, double), void *context, TKPDisplayLinkRef *out) {
    if (display != 0 || !callback || !out) return kTKPStatusInvalid;
    struct __TKPDisplayLink *link = calloc(1, sizeof *link);
    if (!link) return kTKPStatusNoMemory;
    link->callback = callback;
    link->context = context;
    link->duration = 1.0 / 60.0;
    *out = link;
    return kTKPStatusSuccess;
}

static void display_link_start(TKPDisplayLinkRef link) {
    if (!link->timer) posix_timer_create(link->duration, true, link_fire, link, &link->timer);
}

static void display_link_stop(TKPDisplayLinkRef link) {
    if (link->timer) { posix_timer_cancel(link->timer); link->timer = NULL; }
}

static void display_link_destroy(TKPDisplayLinkRef link) {
    display_link_stop(link);
    free(link);
}

static double display_link_frame_duration(TKPDisplayLinkRef link) { return link->duration; }

static TKPStatus display_present(TKPWindowRef window, const TKPPixelBuffer *buffer) {
    if (!window || !buffer || !buffer->pixels || buffer->width == 0 || buffer->height == 0) return kTKPStatusInvalid;
    if (buffer->stride < (size_t)buffer->width * 4) return kTKPStatusInvalid;
    return kTKPStatusSuccess;
}

static TKPStatus display_present_surface(TKPWindowRef window) { return window ? kTKPStatusSuccess : kTKPStatusInvalid; }

static const TKPDisplayInterface display_interface = {
    .size = sizeof(TKPDisplayInterface),
    .version = kTKPDisplayVersion,
    .linkCreate = display_link_create,
    .linkStart = display_link_start,
    .linkStop = display_link_stop,
    .linkDestroy = display_link_destroy,
    .linkFrameDuration = display_link_frame_duration,
    .present = display_present,
    .presentSurface = display_present_surface,
};


/* The storage extension: a value is the file <directory>/<domain>/<key>. The
 * directory is TKP_STORAGE_DIRECTORY, or $HOME/.local/share/tunki-platform. */
static bool valid_name(const char *name) {
    if (!name || !*name || name[0] == '.') return false;
    for (const char *c = name; *c; c++) if (*c == '/') return false;
    return true;
}

static bool storage_path(char *buffer, size_t capacity, const char *domain, const char *key) {
    const char *base = getenv("TKP_STORAGE_DIRECTORY");
    char fallback[1024];
    if (!base || !*base) {
        const char *home = getenv("HOME");
        if (!home) return false;
        snprintf(fallback, sizeof fallback, "%s/.local/share/tunki-platform", home);
        base = fallback;
    }
    int written = key ? snprintf(buffer, capacity, "%s/%s/%s", base, domain, key) : snprintf(buffer, capacity, "%s/%s", base, domain);
    return written > 0 && (size_t)written < capacity;
}

static void make_directories(char *path) {
    for (char *c = path + 1; *c; c++) {
        if (*c == '/') { *c = 0; mkdir(path, 0700); *c = '/'; }
    }
    mkdir(path, 0700);
}

static TKPStatus storage_get(const char *domain, const char *key, void *buffer, size_t capacity, size_t *length, bool *found) {
    if (!valid_name(domain) || !valid_name(key) || !found) return kTKPStatusInvalid;
    char path[2048];
    if (!storage_path(path, sizeof path, domain, key)) return kTKPStatusUnavailable;
    FILE *file = fopen(path, "rb");
    if (!file) { *found = false; if (length) *length = 0; return errno == ENOENT || errno == ENOTDIR ? kTKPStatusSuccess : kTKPStatusUnavailable; }
    *found = true;
    fseek(file, 0, SEEK_END);
    long size = ftell(file);
    fseek(file, 0, SEEK_SET);
    if (length) *length = size < 0 ? 0 : (size_t)size;
    if (buffer && capacity) {
        size_t want = (size_t)(size < 0 ? 0 : size);
        fread(buffer, 1, want < capacity ? want : capacity, file);
    }
    fclose(file);
    return kTKPStatusSuccess;
}

static TKPStatus storage_set(const char *domain, const char *key, const void *bytes, size_t length) {
    if (!valid_name(domain) || !valid_name(key) || (!bytes && length)) return kTKPStatusInvalid;
    char directory[2048], path[2048], temporary[2100];
    if (!storage_path(directory, sizeof directory, domain, NULL) || !storage_path(path, sizeof path, domain, key)) return kTKPStatusUnavailable;
    make_directories(directory);
    snprintf(temporary, sizeof temporary, "%s.tmp%d", path, (int)getpid());
    int descriptor = open(temporary, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0600);
    if (descriptor < 0) return kTKPStatusUnavailable;
    size_t done = 0;
    while (done < length) {
        ssize_t count = write(descriptor, (const char *)bytes + done, length - done);
        if (count < 0 && errno == EINTR) continue;
        if (count <= 0) { close(descriptor); unlink(temporary); return kTKPStatusUnavailable; }
        done += (size_t)count;
    }
    fsync(descriptor);
    close(descriptor);
    if (rename(temporary, path) != 0) { unlink(temporary); return kTKPStatusUnavailable; }
    return kTKPStatusSuccess;
}

static TKPStatus storage_remove(const char *domain, const char *key) {
    if (!valid_name(domain) || !valid_name(key)) return kTKPStatusInvalid;
    char path[2048];
    if (!storage_path(path, sizeof path, domain, key)) return kTKPStatusUnavailable;
    if (unlink(path) != 0 && errno != ENOENT && errno != ENOTDIR) return kTKPStatusUnavailable;
    return kTKPStatusSuccess;
}

static TKPStatus storage_enumerate(const char *domain, bool (*callback)(void *, const char *), void *context) {
    if (!valid_name(domain) || !callback) return kTKPStatusInvalid;
    char path[2048];
    if (!storage_path(path, sizeof path, domain, NULL)) return kTKPStatusUnavailable;
    DIR *directory = opendir(path);
    if (!directory) return errno == ENOENT ? kTKPStatusSuccess : kTKPStatusUnavailable;
    struct dirent *entry;
    while ((entry = readdir(directory)) != NULL) {
        if (entry->d_name[0] == '.' || strstr(entry->d_name, ".tmp")) continue;
        if (!callback(context, entry->d_name)) break;
    }
    closedir(directory);
    return kTKPStatusSuccess;
}

static TKPStatus storage_purge_domain(const char *domain) {
    if (!valid_name(domain)) return kTKPStatusInvalid;
    char path[2048];
    if (!storage_path(path, sizeof path, domain, NULL)) return kTKPStatusUnavailable;
    DIR *directory = opendir(path);
    if (!directory) return errno == ENOENT ? kTKPStatusSuccess : kTKPStatusUnavailable;
    struct dirent *entry;
    while ((entry = readdir(directory)) != NULL) {
        if (entry->d_name[0] == '.') continue;
        char file[2200];
        snprintf(file, sizeof file, "%s/%s", path, entry->d_name);
        unlink(file);
    }
    closedir(directory);
    rmdir(path);
    return kTKPStatusSuccess;
}

static const TKPStorageInterface storage_interface = {
    .size = sizeof(TKPStorageInterface),
    .version = kTKPStorageVersion,
    .get = storage_get,
    .set = storage_set,
    .remove = storage_remove,
    .enumerate = storage_enumerate,
    .purgeDomain = storage_purge_domain,
};

/* No radio or Wi-Fi backend here: those extensions are absent. */
static const void *posix_extension(const char *name, uint32_t version) {
    if (name && strcmp(name, kTKPDisplayExtension) == 0 && version <= kTKPDisplayVersion && version > 0) return &display_interface;
    if (name && strcmp(name, kTKPStorageExtension) == 0 && version <= kTKPStorageVersion && version > 0) return &storage_interface;
    return NULL;
}

static const TKPInterface posix_interface = {
    .size = sizeof(TKPInterface),
    .version = kTKPVersion,
    .name = "posix",
    .implementationVersion = "1",
    .initialize = posix_initialize,
    .shutdown = posix_shutdown,
    .free = posix_free,
    .monotonicTime = posix_monotonic_time,
    .pumpEvents = posix_pump_events,
    .wake = posix_wake,
    .run = posix_run,
    .stop = posix_stop,
    .postCallback = posix_post_callback,
    .randomBytes = posix_random_bytes,
    .log = posix_log,
    .timerCreate = posix_timer_create,
    .timerCancel = posix_timer_cancel,
    .windowCreate = posix_window_create,
    .windowDestroy = posix_window_destroy,
    .windowSetTitle = posix_window_set_title,
    .windowGetFrame = posix_window_get_frame,
    .windowSetFrame = posix_window_set_frame,
    .windowSetVisible = posix_window_set_visible,
    .windowRequestRedraw = posix_window_request_redraw,
    .windowNativeSurface = posix_window_native_surface,
    .displayCount = posix_display_count,
    .displayInfo = posix_display_info,
    .clipboardCopyText = posix_clipboard_copy_text,
    .clipboardSetText = posix_clipboard_set_text,
    .textInputBegin = posix_text_input_begin,
    .textInputSetCaret = posix_text_input_set_caret,
    .textInputEnd = posix_text_input_end,
    .extension = posix_extension,
};

__attribute__((visibility("default")))
const TKPInterface *TKPGetInterface(uint32_t version) {
    return version >= kTKPVersion ? &posix_interface : NULL;
}
