#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <mach/message.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOReturn.h>
#include <IOKit/graphics/IOGraphicsTypes.h>
#include <IOKit/hidsystem/IOHIDTypes.h>
#include <IOKit/hidsystem/IOLLEvent.h>

#define MINPRESSURE EV_MINPRESSURE
#define MAXPRESSURE EV_MAXPRESSURE
#define LLEQSIZE 240

#ifdef __cplusplus
extern "C" {
#endif

struct _NXEQElStruct {
    int next;
    OSSpinLock sema;
    NXEvent event;
};
typedef struct _NXEQElStruct NXEQElement;

struct _evOffsets {
    int evGlobalsOffset;
    int evShmemOffset;
};
typedef volatile struct _evOffsets EvOffsets;

struct _evGlobals {
    OSSpinLock cursorSema;
    int eNum;
    int buttons;
    int eventFlags;
    int VertRetraceClock;
    IOGPoint cursorLoc;
    int frame;
    IOGBounds workBounds;
    IOGBounds mouseRect;
    int version;
    int structSize;
    int lastFrame;
    IOFixedPoint32 screenCursorFixed;
    IOFixedPoint32 desktopCursorFixed;
    unsigned int reservedA[27];
    unsigned int reserved : 25;
    unsigned int updateCursorPositionFromFixed : 1;
    unsigned int logCursorUpdates : 1;
    unsigned int wantPressure : 1;
    unsigned int wantPrecision : 1;
    unsigned int dontWantCoalesce : 1;
    unsigned int dontCoalesce : 1;
    unsigned int mouseRectValid : 1;
    int movedMask;
    OSSpinLock waitCursorSema;
    int AALastEventSent;
    int AALastEventConsumed;
    int waitCursorUp;
    char ctxtTimedOut;
    char waitCursorEnabled;
    char globalWaitCursorEnabled;
    int waitThreshold;
    int LLEHead;
    int LLETail;
    int LLELast;
    NXEQElement lleq[240];
};
typedef volatile struct _evGlobals EvGlobals;

struct evioLLEvent {
    int setCursor;
    int type;
    IOGPoint location;
    NXEventData data;
    int setFlags;
    int flags;
};
typedef struct evioLLEvent _NXLLEvent;

struct evioSpecialKeyMsg {
    mach_msg_header_t Head;
    int key;
    int direction;
    int flags;
    int level;
};

#define EV_SPECIAL_KEY_MSG_ID (('S'<<24) | ('k'<<16) | ('e'<<8) | ('y'))

typedef struct evioSpecialKeyMsg *evioSpecialKeyMsg_t;

#define EV_AUDIO_MIN_VOLUME 0
#define EV_AUDIO_MAX_VOLUME 64
#define kIOHIDSystemClass "IOHIDSystem"
#define kIOHIKeyboardClass "IOHIKeyboard"
#define kIOHIPointingClass "IOHIPointing"
#define IOHIDSYSTEM_CONFORMSTO kIOHIDSystemClass

enum {
    kIOHIDEventNotification = 0
};

#define kIOHIDCurrentShmemVersion 4
#define kIOHIDLastCompatibleShmemVersion 3

enum {
    kIOHIDServerConnectType = 0,
    kIOHIDParamConnectType = 1,
    kIOHIDEventSystemConnectType = 3
};

enum {
    kIOHIDGlobalMemory = 0
};

enum {
    kIOHIDEventQueueTypeKernel = 0,
    kIOHIDEventQueueTypeUser = 1
};

enum {
    kIOHIDOpenedByEventSystem = 65536,
    kIOHIDOpenedByFastPathClient = 131072
};

#ifdef __cplusplus
}
#endif
