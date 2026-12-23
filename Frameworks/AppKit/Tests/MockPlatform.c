/*
 * A platform library for the tests: enough of the platform contract (the
 * core table's start, event pump, windows, displays and clipboard, and the
 * windowing, display, monitors and desktop extensions) to stand for a
 * window system with one 1920 by 1080 display, and hooks the tests use to
 * play the person at the keyboard and to look at what AppKit asked for.
 * Windows are kept in the order they were made; the hooks name them by that
 * index.
 */
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "TKP.h"
#include "TKPDesktop.h"
#include "TKPDisplay.h"
#include "TKPMonitors.h"
#include "TKPWindowing.h"

#define MAX_WINDOWS 4096
#define MAX_EVENTS 256
#define MAX_MENU 512

typedef struct MockWindow {
    char title[128];
    TKPRect frame;
    bool visible, destroyed, resizable, borderless;
    TKPWindowState state;
    TKPSize minimum, maximum;
    int presents;
    uint32_t width, height;
    uint8_t *pixels;
} MockWindow;

typedef struct Queued {
    TKPEvent event;
    char text[256];
    /* A desktop callback in place of an event: 1 menu chosen, 2 appearance changed. */
    int callback;
    uint32_t menu, tag;
} Queued;

typedef struct MenuRecord {
    uint32_t menu, tag;
    char title[96];
    int depth;
} MenuRecord;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static TKPHost host;
static MockWindow windows[MAX_WINDOWS];
static int windowCount;
static int activeWindow = -1;
static Queued queue[MAX_EVENTS];
static size_t head, tail;
static char *clipboard;
static char clipboardMime[64];
static TKPDesktopHandler desktopHandler;
static TKPColorScheme scheme = kTKPColorSchemeNoPreference;
static MenuRecord menuRecords[MAX_MENU];
static int menuRecordCount;
static int menuBarTopCount = -1;
static char statusTip[128];
static int statusItems;
static uint32_t statusWidth;

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec / 1e9;
}

static int indexOf(TKPWindowRef window) {
    intptr_t value = (intptr_t)window;
    return value >= 1 && value <= windowCount ? (int)value - 1 : -1;
}

static TKPWindowRef handleOf(int index) { return (TKPWindowRef)(intptr_t)(index + 1); }

static void enqueue(Queued item) {
    pthread_mutex_lock(&lock);
    if (tail - head < MAX_EVENTS) queue[tail++ % MAX_EVENTS] = item;
    pthread_mutex_unlock(&lock);
}

static size_t pump(double timeout) {
    size_t delivered = 0;
    double deadline = now() + (timeout < 0 ? 0.05 : timeout > 0.05 ? 0.05 : timeout);
    for (;;) {
        pthread_mutex_lock(&lock);
        bool any = head != tail;
        Queued item;
        if (any) item = queue[head++ % MAX_EVENTS];
        pthread_mutex_unlock(&lock);
        if (any) {
            if (item.callback == 1 && desktopHandler.menuItemChosen) desktopHandler.menuItemChosen(desktopHandler.context, item.menu, item.tag);
            else if (item.callback == 2 && desktopHandler.appearanceChanged) desktopHandler.appearanceChanged(desktopHandler.context);
            else if (!item.callback && host.deliverEvent) {
                if (item.event.type == kTKPEventText) item.event.u.text.text = item.text;
                if (item.event.type == kTKPEventKey && item.text[0]) item.event.u.key.characters = item.text;
                if (item.event.type == kTKPEventOpenURL) item.event.u.openURL.url = item.text;
                host.deliverEvent(host.context, &item.event);
            }
            delivered++;
            continue;
        }
        if (delivered || now() >= deadline) return delivered;
        struct timespec pause = {0, 1000000};
        nanosleep(&pause, NULL);
    }
}

/* MARK: Core */

static TKPStatus initialize(const TKPHost *value) { host = *value; return kTKPStatusSuccess; }
static void shutdownPlatform(void) { memset(&host, 0, sizeof host); }
static void freeMemory(void *pointer) { free(pointer); }
static TKPStatus randomBytes(void *bytes, size_t length) { memset(bytes, 4, length); return kTKPStatusSuccess; }
static void logMessage(TKPLogLevel level, const char *subsystem, const char *message) { (void)level; (void)subsystem; (void)message; }
static TKPStatus postEvent(const TKPEvent *event) { Queued item = {.event = *event}; enqueue(item); return kTKPStatusSuccess; }
static void wake(void) {}
static void run(void) {}
static void stop(void) {}
static TKPStatus postCallback(void (*function)(void *), void *context) { (void)function; (void)context; return kTKPStatusUnsupported; }
static int pollDescriptor(void) { return -1; }
static double nextDeadline(void) { return -1; }
static TKPStatus watchDescriptor(int descriptor, TKPWatchEvents interests, void (*ready)(void *, int, TKPWatchEvents), void *context, TKPWatchRef *watch) {
    (void)descriptor; (void)interests; (void)ready; (void)context; (void)watch;
    return kTKPStatusUnsupported;
}
static void unwatchDescriptor(TKPWatchRef watch) { (void)watch; }
static TKPStatus timerCreate(double interval, bool repeats, void (*callback)(void *), void *context, TKPTimerRef *timer) {
    (void)interval; (void)repeats; (void)callback; (void)context; (void)timer;
    return kTKPStatusUnsupported;
}
static void timerCancel(TKPTimerRef timer) { (void)timer; }

static TKPStatus windowCreate(const TKPWindowConfig *config, TKPWindowRef *window) {
    if (windowCount >= MAX_WINDOWS) return kTKPStatusNoMemory;
    MockWindow *made = &windows[windowCount];
    memset(made, 0, sizeof *made);
    strncpy(made->title, config->title ? config->title : "", sizeof made->title - 1);
    made->frame = config->frame;
    made->resizable = config->resizable;
    made->borderless = config->borderless;
    *window = handleOf(windowCount++);
    return kTKPStatusSuccess;
}
static void windowDestroy(TKPWindowRef window) {
    int index = indexOf(window);
    if (index < 0) return;
    windows[index].destroyed = true;
    windows[index].visible = false;
    free(windows[index].pixels);
    windows[index].pixels = NULL;
}
static void windowSetTitle(TKPWindowRef window, const char *title) {
    int index = indexOf(window);
    if (index >= 0) strncpy(windows[index].title, title ? title : "", sizeof windows[index].title - 1);
}
static TKPRect windowGetFrame(TKPWindowRef window) {
    int index = indexOf(window);
    TKPRect none = {{0, 0}, {0, 0}};
    return index >= 0 ? windows[index].frame : none;
}
static void windowSetFrame(TKPWindowRef window, TKPRect frame) {
    int index = indexOf(window);
    if (index >= 0) windows[index].frame = frame;
}
static void windowSetVisible(TKPWindowRef window, bool visible) {
    int index = indexOf(window);
    if (index >= 0) windows[index].visible = visible;
}
static void windowRequestRedraw(TKPWindowRef window) { (void)window; }
static void *windowNativeSurface(TKPWindowRef window, TKPSurfaceKind *kind) { (void)window; if (kind) *kind = kTKPSurfaceNone; return NULL; }
static void *nativeDisplay(TKPSurfaceKind *kind) { if (kind) *kind = kTKPSurfaceNone; return NULL; }
static size_t displayCount(void) { return 1; }
static TKPStatus displayInfo(size_t index, TKPDisplayInfo *info) {
    if (index != 0) return kTKPStatusInvalid;
    info->frame = (TKPRect){{0, 0}, {1920, 1080}};
    info->scale = 1;
    info->refreshRate = 60;
    return kTKPStatusSuccess;
}
static char *clipboardCopyText(void) { return clipboard ? strdup(clipboard) : NULL; }
static TKPStatus clipboardSetText(const char *text) {
    free(clipboard);
    clipboard = text ? strdup(text) : NULL;
    strcpy(clipboardMime, "text/plain");
    return kTKPStatusSuccess;
}
static void textInputBegin(TKPWindowRef window) { (void)window; }
static void textInputSetCaret(TKPWindowRef window, TKPRect caret) { (void)window; (void)caret; }
static void textInputEnd(TKPWindowRef window) { (void)window; }
static void textInputSetPurpose(TKPWindowRef window, TKPTextInputPurpose purpose) { (void)window; (void)purpose; }
static void textInputSetSurroundingText(TKPWindowRef window, const char *text, int32_t cursor, int32_t anchor) {
    (void)window; (void)text; (void)cursor; (void)anchor;
}

/* MARK: Windowing */

static TKPStatus setState(TKPWindowRef window, TKPWindowState state, int32_t display) {
    (void)display;
    int index = indexOf(window);
    if (index < 0) return kTKPStatusInvalid;
    windows[index].state = state;
    return kTKPStatusSuccess;
}
static TKPWindowState getState(TKPWindowRef window) { int index = indexOf(window); return index >= 0 ? windows[index].state : kTKPWindowStateNormal; }
static void setSizeLimits(TKPWindowRef window, TKPSize minimum, TKPSize maximum) {
    int index = indexOf(window);
    if (index < 0) return;
    windows[index].minimum = minimum;
    windows[index].maximum = maximum;
}
static void activate(TKPWindowRef window) { activeWindow = indexOf(window); }
static bool isActive(TKPWindowRef window) { return indexOf(window) == activeWindow; }
static void setApplicationId(const char *identifier) { (void)identifier; }
static double windowScale(TKPWindowRef window) { (void)window; return 1; }
static TKPStatus clipboardSetData(TKPClipboardKind kind, const char *mimeType, const void *data, size_t length) {
    (void)kind;
    free(clipboard);
    clipboard = NULL;
    strncpy(clipboardMime, mimeType, sizeof clipboardMime - 1);
    (void)data; (void)length;
    return kTKPStatusSuccess;
}

static TKPWindowingInterface windowing = {
    .size = sizeof(TKPWindowingInterface), .version = kTKPWindowingVersion,
    .setState = setState, .getState = getState, .setSizeLimits = setSizeLimits, .activate = activate, .isActive = isActive,
    .setApplicationId = setApplicationId, .scale = windowScale, .clipboardSetData = clipboardSetData,
};

/* MARK: Display */

static TKPStatus present(TKPWindowRef window, const TKPPixelBuffer *buffer) {
    int index = indexOf(window);
    if (index < 0 || windows[index].destroyed || buffer->format != kTKPPixelBgra8) return kTKPStatusInvalid;
    MockWindow *target = &windows[index];
    size_t bytes = (size_t)buffer->width * buffer->height * 4;
    free(target->pixels);
    target->pixels = malloc(bytes);
    for (uint32_t row = 0; row < buffer->height; row++)
        memcpy(target->pixels + (size_t)row * buffer->width * 4, (const uint8_t *)buffer->pixels + row * buffer->stride, (size_t)buffer->width * 4);
    target->width = buffer->width;
    target->height = buffer->height;
    target->presents++;
    return kTKPStatusSuccess;
}
static TKPStatus presentSurface(TKPWindowRef window) { (void)window; return kTKPStatusUnsupported; }

static TKPDisplayInterface displayTable = {
    .size = sizeof(TKPDisplayInterface), .version = kTKPDisplayVersion, .present = present, .presentSurface = presentSurface,
};

/* MARK: Monitors */

static TKPMonitorInfo monitor = {
    .size = sizeof(TKPMonitorInfo), .identifier = 1, .name = "Mock Display", .kind = kTKPMonitorKindBuiltIn,
    .fields = kTKPMonitorFieldBounds | kTKPMonitorFieldWorkArea | kTKPMonitorFieldScale | kTKPMonitorFieldRefresh | kTKPMonitorFieldPrimary,
    .bounds = {{0, 0}, {1920, 1080}}, .workArea = {{0, 25}, {1920, 1055}}, .pixelWidth = 1920, .pixelHeight = 1080,
    .scale = 1, .refreshRate = 60, .primary = true, .enabled = true,
};
static TKPMonitorSnapshot snapshot = {.size = sizeof(TKPMonitorSnapshot), .revision = 1, .monitors = &monitor, .count = 1};
static TKPStatus copySnapshot(const TKPMonitorSnapshot **value) { *value = &snapshot; return kTKPStatusSuccess; }
static void destroySnapshot(const TKPMonitorSnapshot *value) { (void)value; }

static TKPMonitorsInterface monitorsTable = {
    .size = sizeof(TKPMonitorsInterface), .version = kTKPMonitorsVersion, .copySnapshot = copySnapshot, .destroySnapshot = destroySnapshot,
};

/* MARK: Desktop */

static TKPStatus desktopStart(const TKPDesktopHandler *handler) { desktopHandler = *handler; return kTKPStatusSuccess; }
static void desktopStop(void) { memset(&desktopHandler, 0, sizeof desktopHandler); }
static TKPColorScheme colorScheme(void) { return scheme; }
static void recordMenu(uint32_t menu, const TKPMenuItem *items, size_t count, int depth) {
    for (size_t i = 0; i < count; i++) {
        if (menuRecordCount < MAX_MENU) {
            MenuRecord *record = &menuRecords[menuRecordCount++];
            record->menu = menu;
            record->tag = items[i].tag;
            record->depth = depth;
            strncpy(record->title, items[i].title ? items[i].title : "", sizeof record->title - 1);
        }
        recordMenu(menu, items[i].children, items[i].childCount, depth + 1);
    }
}
static TKPStatus setMenu(uint32_t menu, const TKPMenuItem *items, size_t count) {
    int kept = 0;
    for (int i = 0; i < menuRecordCount; i++) if (menuRecords[i].menu != menu) menuRecords[kept++] = menuRecords[i];
    menuRecordCount = kept;
    recordMenu(menu, items, count, 0);
    if (menu == 0) menuBarTopCount = (int)count;
    return kTKPStatusSuccess;
}
static TKPStatus setStatusItem(uint32_t menu, const void *bgra, uint32_t width, uint32_t height, const char *tooltip) {
    (void)menu; (void)bgra; (void)height;
    statusItems++;
    statusWidth = width;
    strncpy(statusTip, tooltip ? tooltip : "", sizeof statusTip - 1);
    return kTKPStatusSuccess;
}
static void removeStatusItem(uint32_t menu) { (void)menu; statusItems = 0; }

static TKPDesktopInterface desktopTable = {
    .size = sizeof(TKPDesktopInterface), .version = kTKPDesktopVersion, .start = desktopStart, .stop = desktopStop,
    .colorScheme = colorScheme, .setMenu = setMenu, .setStatusItem = setStatusItem, .removeStatusItem = removeStatusItem,
};

static const void *extension(const char *name, uint32_t version) {
    (void)version;
    if (strcmp(name, kTKPWindowingExtension) == 0) return &windowing;
    if (strcmp(name, kTKPDisplayExtension) == 0) return &displayTable;
    if (strcmp(name, kTKPMonitorsExtension) == 0) return &monitorsTable;
    if (strcmp(name, kTKPDesktopExtension) == 0) return &desktopTable;
    return NULL;
}

static TKPInterface table = {
    .size = sizeof(TKPInterface), .version = kTKPVersion, .name = "mock", .implementationVersion = "1",
    .initialize = initialize, .shutdown = shutdownPlatform, .free = freeMemory, .monotonicTime = now, .randomBytes = randomBytes,
    .log = logMessage, .pumpEvents = pump, .postEvent = postEvent, .wake = wake, .run = run, .stop = stop,
    .postCallback = postCallback, .pollDescriptor = pollDescriptor, .nextDeadline = nextDeadline,
    .watchDescriptor = watchDescriptor, .unwatchDescriptor = unwatchDescriptor, .timerCreate = timerCreate, .timerCancel = timerCancel,
    .windowCreate = windowCreate, .windowDestroy = windowDestroy, .windowSetTitle = windowSetTitle, .windowGetFrame = windowGetFrame,
    .windowSetFrame = windowSetFrame, .windowSetVisible = windowSetVisible, .windowRequestRedraw = windowRequestRedraw,
    .windowNativeSurface = windowNativeSurface, .nativeDisplay = nativeDisplay, .displayCount = displayCount, .displayInfo = displayInfo,
    .clipboardCopyText = clipboardCopyText, .clipboardSetText = clipboardSetText, .textInputBegin = textInputBegin,
    .textInputSetCaret = textInputSetCaret, .textInputEnd = textInputEnd, .textInputSetPurpose = textInputSetPurpose,
    .textInputSetSurroundingText = textInputSetSurroundingText, .extension = extension,
};

const TKPInterface *TKPGetInterface(uint32_t version) { return version >= kTKPVersion ? &table : NULL; }

/* MARK: Hooks for the tests */

static TKPEvent eventFor(int window, TKPEventType type) {
    TKPEvent event;
    memset(&event, 0, sizeof event);
    event.size = sizeof event;
    event.type = type;
    event.timestamp = now();
    event.window = window >= 0 ? handleOf(window) : NULL;
    return event;
}

int MockWindowCount(void) { return windowCount; }
const char *MockWindowTitle(int index) { return index >= 0 && index < windowCount ? windows[index].title : ""; }
int MockWindowVisible(int index) { return index >= 0 && index < windowCount && windows[index].visible; }
int MockWindowDestroyed(int index) { return index >= 0 && index < windowCount && windows[index].destroyed; }
int MockWindowResizable(int index) { return index >= 0 && index < windowCount && windows[index].resizable; }
int MockWindowState(int index) { return index >= 0 && index < windowCount ? windows[index].state : -1; }
void MockWindowFrame(int index, double *values) {
    TKPRect frame = windows[index].frame;
    values[0] = frame.origin.x; values[1] = frame.origin.y; values[2] = frame.size.width; values[3] = frame.size.height;
}
void MockWindowLimits(int index, double *values) {
    values[0] = windows[index].minimum.width; values[1] = windows[index].minimum.height;
    values[2] = windows[index].maximum.width; values[3] = windows[index].maximum.height;
}
int MockWindowPresents(int index) { return index >= 0 && index < windowCount ? windows[index].presents : 0; }
void MockWindowPresentSize(int index, uint32_t *values) { values[0] = windows[index].width; values[1] = windows[index].height; }
/* The pixel at (x, y) from the top left of the last frame, as 0xAARRGGBB, or 0 if there is none. */
uint32_t MockWindowPixel(int index, uint32_t x, uint32_t y) {
    MockWindow *window = &windows[index];
    if (!window->pixels || x >= window->width || y >= window->height) return 0;
    const uint8_t *p = window->pixels + ((size_t)y * window->width + x) * 4;
    return (uint32_t)p[3] << 24 | (uint32_t)p[2] << 16 | (uint32_t)p[1] << 8 | p[0];
}
int MockActiveWindow(void) { return activeWindow; }

void MockPostPointer(int window, int phase, double x, double y, uint32_t buttons) {
    TKPEvent event = eventFor(window, kTKPEventPointer);
    event.u.pointer.phase = phase;
    event.u.pointer.location = (TKPPoint){x, y};
    event.u.pointer.kind = kTKPPointerKindMouse;
    event.u.pointer.buttons = buttons;
    postEvent(&event);
}
void MockPostScroll(int window, double x, double y, double dx, double dy) {
    TKPEvent event = eventFor(window, kTKPEventScroll);
    event.u.scroll.location = (TKPPoint){x, y};
    event.u.scroll.dx = dx;
    event.u.scroll.dy = dy;
    postEvent(&event);
}
void MockPostKey(int window, uint32_t usage, int down, const char *characters, uint32_t modifiers) {
    Queued item = {.event = eventFor(window, kTKPEventKey)};
    item.event.u.key.keyCode = usage;
    item.event.u.key.down = down;
    item.event.modifiers = modifiers;
    if (characters) strncpy(item.text, characters, sizeof item.text - 1);
    enqueue(item);
}
void MockPostText(int window, const char *text) {
    Queued item = {.event = eventFor(window, kTKPEventText)};
    strncpy(item.text, text, sizeof item.text - 1);
    enqueue(item);
}
void MockPostFocus(int window, int focused) {
    TKPEvent event = eventFor(window, kTKPEventWindowFocus);
    event.u.focus.focused = focused;
    postEvent(&event);
}
void MockPostClose(int window) {
    TKPEvent event = eventFor(window, kTKPEventWindowCloseRequested);
    postEvent(&event);
}
/* The person resized the window from its top left corner. */
void MockPostResize(int window, double width, double height) {
    windows[window].frame.size = (TKPSize){width, height};
    TKPEvent event = eventFor(window, kTKPEventWindowResized);
    event.u.resized.size = (TKPSize){width, height};
    postEvent(&event);
}
void MockPostDisplaysChanged(void) {
    TKPEvent event = eventFor(-1, kTKPEventDisplaysChanged);
    postEvent(&event);
}
void MockPostActive(int active) {
    TKPEvent event = eventFor(-1, kTKPEventApplicationActive);
    event.u.active.active = active;
    postEvent(&event);
}

int MockMenuBarCount(void) { return menuBarTopCount; }
/* The tag of the first item with the title in the menu, or 0. */
uint32_t MockMenuTag(uint32_t menu, const char *title) {
    for (int i = 0; i < menuRecordCount; i++)
        if (menuRecords[i].menu == menu && strcmp(menuRecords[i].title, title) == 0) return menuRecords[i].tag;
    return 0;
}
void MockChooseMenuItem(uint32_t menu, uint32_t tag) {
    Queued item = {.callback = 1, .menu = menu, .tag = tag};
    enqueue(item);
}
int MockStatusItemCount(void) { return statusItems; }
const char *MockStatusItemTip(void) { return statusTip; }
uint32_t MockStatusItemWidth(void) { return statusWidth; }

const char *MockClipboardText(void) { return clipboard ? clipboard : ""; }
const char *MockClipboardType(void) { return clipboardMime; }
void MockSetClipboardText(const char *text) { clipboardSetText(text); }
void MockSetColorScheme(int value) {
    scheme = value;
    Queued item = {.callback = 2};
    enqueue(item);
}
