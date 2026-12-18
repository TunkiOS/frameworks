/*
 * The platform abstraction layer: what the frameworks in this repository need
 * from the system they run on, and nothing else. A platform (Linux, Android,
 * ChromeOS, PureDarwin, or a test double) supplies one shared library that
 * exports `TKPGetInterface`; the frameworks call everything through the
 * table it returns.
 *
 * The contract is plain C on purpose. A table of function pointers has no
 * runtime of its own to agree on, so the library can be an ELF object loaded
 * beside Mach-O frameworks, built by any compiler for any architecture,
 * including ones Swift's runtime does not serve.
 *
 * Names follow CoreFoundation's conventions: types and functions carry the
 * TKP prefix in CamelCase, constants start with `k`, opaque handles are
 * `...Ref` pointers, a function with `Copy` in its name returns something
 * the caller releases with the table's `free`, and one with `Get` returns
 * something the platform keeps.
 *
 * Rules every implementation follows:
 *  - Every struct begins with its own size in bytes. A caller fills in the
 *    size it was built with; a callee reads only fields inside that size.
 *    New fields are only ever added at the end.
 *  - Strings are UTF-8, NUL-terminated. Memory a callee returns is released
 *    with the table's `free`.
 *  - Handles are opaque pointers; a handle is valid until its destroy call.
 *  - All calls but `wake`, `stop` and `postCallback` are made on one
 *    thread, the one that calls `pumpEvents`. Callbacks run on that thread,
 *    inside `pumpEvents`.
 *  - Geometry is in points, with the origin at the top left of the display.
 */
#ifndef TKP_H
#define TKP_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/*
 * Enumerations are declared so that Swift imports them well: a type with a
 * fixed width, an open set of cases that a newer platform may extend, and
 * for bit sets an OptionSet. C and C++ see plain enums.
 */
#if __has_attribute(enum_extensibility)
#define TKP_ENUM_OPEN __attribute__((enum_extensibility(open)))
#else
#define TKP_ENUM_OPEN
#endif
#if __has_attribute(flag_enum)
#define TKP_ENUM_FLAGS __attribute__((flag_enum))
#else
#define TKP_ENUM_FLAGS
#endif
#define TKP_ENUM(_type, _name) enum _name : _type _name; enum TKP_ENUM_OPEN _name : _type
#define TKP_OPTIONS(_type, _name) enum _name : _type _name; enum TKP_ENUM_OPEN TKP_ENUM_FLAGS _name : _type

#ifdef __cplusplus
extern "C" {
#endif

/** How loud a log message is. */
typedef TKP_ENUM(int32_t, TKPLogLevel) {
    kTKPLogDebug = 0,
    kTKPLogInfo = 1,
    kTKPLogError = 2,
};

/** The version of the contract described here. */
#define kTKPVersion 1

/** Result of a call. Zero is success. */
typedef TKP_ENUM(int32_t, TKPStatus) {
    kTKPStatusSuccess = 0,
    kTKPStatusUnsupported = 1,
    kTKPStatusInvalid = 2,
    kTKPStatusNoMemory = 3,
    kTKPStatusUnavailable = 4,
};

/** A point, a size and a rectangle, in points. */
typedef struct TKPPoint { double x, y; } TKPPoint;
typedef struct TKPSize { double width, height; } TKPSize;
typedef struct TKPRect { TKPPoint origin; TKPSize size; } TKPRect;

/** A window the platform made. */
typedef struct __TKPWindow *TKPWindowRef;
/** A timer the platform is running. */
typedef struct __TKPTimer *TKPTimerRef;

/** What the native surface of a window is, for a renderer to attach to. */
typedef TKP_ENUM(int32_t, TKPSurfaceKind) {
    kTKPSurfaceNone = 0,
    kTKPSurfaceWayland = 1,
    kTKPSurfaceX11 = 2,
    kTKPSurfaceAndroid = 3,
    kTKPSurfaceCoreAnimation = 4,
};

typedef TKP_ENUM(int32_t, TKPEventType) {
    kTKPEventWindowCloseRequested = 1,
    kTKPEventWindowResized = 2,
    kTKPEventWindowMoved = 3,
    kTKPEventWindowFocus = 4,
    kTKPEventWindowRedraw = 5,
    kTKPEventPointer = 10,
    kTKPEventScroll = 11,
    kTKPEventKey = 12,
    kTKPEventText = 13,
    kTKPEventWake = 20,
};

typedef TKP_ENUM(int32_t, TKPPointerPhase) {
    kTKPPointerDown = 0,
    kTKPPointerMove = 1,
    kTKPPointerUp = 2,
    kTKPPointerCancel = 3,
    kTKPPointerHover = 4,
};

/** Modifier keys held during an event, as bits. */
typedef TKP_OPTIONS(uint32_t, TKPModifierFlags) {
    kTKPModifierShift = 1 << 0,
    kTKPModifierControl = 1 << 1,
    kTKPModifierAlt = 1 << 2,
    kTKPModifierCommand = 1 << 3,
};

/**
 * One input or window event. Which members of the union are meaningful
 * depends on `type`; the rest are zero. `text` is only valid during the
 * callback.
 */
typedef struct TKPEvent {
    uint32_t size;
    TKPEventType type;
    /** Monotonic time of the event, in seconds, as `monotonicTime` counts. */
    double timestamp;
    TKPWindowRef window;
    TKPModifierFlags modifiers;
    union {
        struct { TKPSize size; } resized;
        struct { TKPPoint origin; } moved;
        struct { bool focused; } focus;
        struct {
            TKPPointerPhase phase;
            TKPPoint location;
            /** A button number for a mouse, or a finger identifier for touch. */
            uint32_t pointerId;
            bool isTouch;
            double pressure;
        } pointer;
        struct { TKPPoint location; double dx, dy; bool precise; } scroll;
        struct { uint32_t keyCode; bool down; bool repeat; } key;
        struct { const char *text; } text;
    } u;
} TKPEvent;

/** What the framework gives the platform when it starts it. */
typedef struct TKPHost {
    uint32_t size;
    void *context;
    /** Called, inside `pumpEvents`, for each event. */
    void (*deliverEvent)(void *context, const TKPEvent *event);
} TKPHost;

typedef struct TKPWindowConfig {
    uint32_t size;
    const char *title;
    TKPRect frame;
    bool resizable;
    bool borderless;
} TKPWindowConfig;

typedef struct TKPDisplayInfo {
    uint32_t size;
    TKPRect frame;
    /** Pixels per point. */
    double scale;
    double refreshRate;
} TKPDisplayInfo;

/** The table a platform provides. */
typedef struct TKPInterface {
    /** Size of this struct as the platform was built. */
    uint32_t size;
    /** The contract version the platform implements. */
    uint32_t version;
    /** A short name for diagnostics: "posix", "puredarwin". */
    const char *name;
    /** The platform library's own release, for diagnostics. */
    const char *implementationVersion;

    /** Starts the platform; the host stays valid until `shutdown`. */
    TKPStatus (*initialize)(const TKPHost *host);
    void (*shutdown)(void);

    /** Releases memory this table returned. */
    void (*free)(void *pointer);

    /** Seconds from an arbitrary start that never goes backward. */
    double (*monotonicTime)(void);

    /** Fills the buffer with bytes from the system's source of entropy. */
    TKPStatus (*randomBytes)(void *bytes, size_t length);

    /** Writes a message to the platform's log: syslog, logcat, the console. */
    void (*log)(TKPLogLevel level, const char *subsystem, const char *message);

    /**
     * Runs the platform's event handling, calling the host's
     * `deliverEvent` for each event and timer that came due, for at most
     * `timeout` seconds; a negative timeout waits until something happens.
     * Returns the number of events delivered.
     */
    size_t (*pumpEvents)(double timeout);
    /** Makes a waiting `pumpEvents` return; safe from any thread. */
    void (*wake)(void);
    /** Pumps events until `stop` is called; for a program whose main thread has nothing else to do. */
    void (*run)(void);
    /** Makes `run` return after the current turn; safe from any thread. */
    void (*stop)(void);
    /**
     * Calls `function(context)` on the loop's thread in a later turn. Safe
     * from any thread, which is how work from another thread joins the loop;
     * the caller keeps `context` alive until the call.
     */
    TKPStatus (*postCallback)(void (*function)(void *context), void *context);

    /** Timers: `callback` runs in `pumpEvents`, once or every `interval` seconds. */
    TKPStatus (*timerCreate)(double interval, bool repeats, void (*callback)(void *context), void *context, TKPTimerRef *timer);
    void (*timerCancel)(TKPTimerRef timer);

    /** Windows. */
    TKPStatus (*windowCreate)(const TKPWindowConfig *config, TKPWindowRef *window);
    void (*windowDestroy)(TKPWindowRef window);
    void (*windowSetTitle)(TKPWindowRef window, const char *title);
    TKPRect (*windowGetFrame)(TKPWindowRef window);
    void (*windowSetFrame)(TKPWindowRef window, TKPRect frame);
    void (*windowSetVisible)(TKPWindowRef window, bool visible);
    /** Asks for a `kTKPEventWindowRedraw` on the next turn of the loop. */
    void (*windowRequestRedraw)(TKPWindowRef window);
    /** The native surface of the window (not retained), or null with `kTKPSurfaceNone`. */
    void *(*windowNativeSurface)(TKPWindowRef window, TKPSurfaceKind *kind);

    /** Displays. */
    size_t (*displayCount)(void);
    TKPStatus (*displayInfo)(size_t index, TKPDisplayInfo *info);

    /** The clipboard's text; the string returned is released with `free`. */
    char *(*clipboardCopyText)(void);
    TKPStatus (*clipboardSetText)(const char *text);

    /** Text input: where the caret is, so a platform can place its editor. */
    void (*textInputBegin)(TKPWindowRef window);
    void (*textInputSetCaret)(TKPWindowRef window, TKPRect caret);
    void (*textInputEnd)(TKPWindowRef window);

    /**
     * An optional capability by name ("bluetooth", "wifi", "display"; the
     * names and tables are in TKPBluetooth.h, TKPWiFi.h and TKPDisplay.h),
     * or null when the platform has none. `version` is the extension's
     * version the caller was built for.
     */
    const void *(*extension)(const char *name, uint32_t version);
} TKPInterface;

/**
 * The one symbol a platform library exports. Returns the table for the
 * newest contract at or below `version`, or null if there is none.
 */
const TKPInterface *TKPGetInterface(uint32_t version);

/** The type of `TKPGetInterface`, for a loader that looks it up by name. */
typedef const TKPInterface *(*TKPGetInterfaceFunction)(uint32_t version);

#ifdef __cplusplus
}
#endif

#endif
