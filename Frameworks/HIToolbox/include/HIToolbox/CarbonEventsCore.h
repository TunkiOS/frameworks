#ifndef TUNKI_CARBON_EVENTS_CORE_H
#define TUNKI_CARBON_EVENTS_CORE_H

#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct OpaqueEventRef *EventRef;
typedef struct OpaqueEventQueueRef *EventQueueRef;
typedef struct OpaqueEventLoopRef *EventLoopRef;
typedef struct __EventLoopTimer *EventLoopTimerRef;
typedef void (*EventLoopTimerProcPtr)(EventLoopTimerRef timer, void *userData);
typedef EventLoopTimerProcPtr EventLoopTimerUPP;
typedef struct OpaqueEventTargetRef *EventTargetRef;
typedef struct OpaqueEventHandlerRef *EventHandlerRef;
typedef struct OpaqueEventHandlerCallRef *EventHandlerCallRef;
typedef OSStatus (*EventHandlerProcPtr)(EventHandlerCallRef call, EventRef event, void *userData);
typedef EventHandlerProcPtr EventHandlerUPP;
typedef double EventTime;
typedef EventTime EventTimeout;
typedef EventTime EventTimerInterval;
typedef UInt32 EventAttributes;
typedef SInt16 EventPriority;
typedef OSType EventParamName;
typedef OSType EventParamType;

typedef struct EventTypeSpec {
    OSType eventClass;
    UInt32 eventKind;
} EventTypeSpec;

enum {
    eventAlreadyPostedErr = -9860,
    eventTargetBusyErr = -9861,
    eventClassInvalidErr = -9862,
    eventClassIncorrectErr = -9864,
    eventHandlerAlreadyInstalledErr = -9866,
    eventInternalErr = -9868,
    eventKindIncorrectErr = -9869,
    eventParameterNotFoundErr = -9870,
    eventNotHandledErr = -9874,
    eventLoopTimedOutErr = -9875,
    eventLoopQuitErr = -9876,
    eventNotInQueueErr = -9877,
    eventHotKeyExistsErr = -9878,
    eventHotKeyInvalidErr = -9879,
    eventPassToNextTargetErr = -9880
};

enum {
    kEventAttributeNone = 0,
    kEventAttributeUserEvent = 1 << 0,
    kEventAttributeMonitored = 1 << 3
};

enum {
    kEventPriorityLow = 0,
    kEventPriorityStandard = 1,
    kEventPriorityHigh = 2
};

#define kEventDurationNoWait (0.0)
#define kEventDurationForever (-1.0)
#define kEventDurationSecond (1.0)
#define kEventDurationMillisecond (0.001)
#define kEventDurationMicrosecond (0.000001)
#define kEventDurationNanosecond (0.000000001)
#define kEventDurationMinute (60.0)
#define kEventDurationHour (3600.0)
#define kEventDurationDay (86400.0)

enum {
    kEventParamDirectObject = '----',
    kEventClassMouse = 'mous',
    kEventClassKeyboard = 'keyb',
    kEventClassApplication = 'appl',
    kEventClassWindow = 'wind',
    kEventClassControl = 'cntl',
    kEventClassCommand = 'cmds',
    kEventClassMenu = 'menu',
    kEventClassTextInput = 'text'
};

OSStatus CreateEvent(CFAllocatorRef allocator, OSType eventClass, UInt32 kind,
                     EventTime time, EventAttributes attributes, EventRef *event);
#define MacCreateEvent CreateEvent
EventRef CopyEvent(EventRef event);
EventRef CopyEventAs(CFAllocatorRef allocator, EventRef event, OSType eventClass, UInt32 kind);
EventRef RetainEvent(EventRef event);
void ReleaseEvent(EventRef event);
ItemCount GetEventRetainCount(EventRef event);
UInt32 GetEventClass(EventRef event);
UInt32 GetEventKind(EventRef event);
EventTime GetEventTime(EventRef event);
OSStatus SetEventTime(EventRef event, EventTime time);
EventTime GetCurrentEventTime(void);

OSStatus SetEventParameter(EventRef event, EventParamName name, EventParamType type,
                           ByteCount size, const void *data);
OSStatus GetEventParameter(EventRef event, EventParamName name, EventParamType desiredType,
                           EventParamType *actualType, ByteCount size, ByteCount *actualSize, void *data);
OSStatus RemoveEventParameter(EventRef event, EventParamName name);

EventQueueRef GetMainEventQueue(void);
EventQueueRef GetCurrentEventQueue(void);
OSStatus PostEventToQueue(EventQueueRef queue, EventRef event, EventPriority priority);
OSStatus RemoveEventFromQueue(EventQueueRef queue, EventRef event);
Boolean IsEventInQueue(EventQueueRef queue, EventRef event);
ItemCount GetNumEventsInQueue(EventQueueRef queue);
OSStatus FlushEventQueue(EventQueueRef queue);
OSStatus FlushEventsMatchingListFromQueue(EventQueueRef queue, ItemCount count, const EventTypeSpec *types);
OSStatus ReceiveNextEvent(ItemCount count, const EventTypeSpec *types, EventTimeout timeout,
                          Boolean pull, EventRef *event);

EventLoopRef GetMainEventLoop(void);
EventLoopRef GetCurrentEventLoop(void);
CFTypeRef GetCFRunLoopFromEventLoop(EventLoopRef loop);
OSStatus RunCurrentEventLoop(EventTimeout timeout);
OSStatus QuitEventLoop(EventLoopRef loop);
#define NewEventLoopTimerUPP(procedure) ((EventLoopTimerUPP)(procedure))
#define DisposeEventLoopTimerUPP(procedure) ((void)0)
#define InvokeEventLoopTimerUPP(timer, data, procedure) ((procedure)((timer), (data)))
OSStatus InstallEventLoopTimer(EventLoopRef loop, EventTimerInterval delay, EventTimerInterval interval,
                               EventLoopTimerUPP procedure, void *userData, EventLoopTimerRef *timer);
OSStatus RemoveEventLoopTimer(EventLoopTimerRef timer);
OSStatus SetEventLoopTimerNextFireTime(EventLoopTimerRef timer, EventTimerInterval delay);
EventTargetRef GetApplicationEventTarget(void);
EventTargetRef GetEventDispatcherTarget(void);
EventTargetRef GetEventMonitorTarget(void);
EventHandlerUPP NewEventHandlerUPP(EventHandlerProcPtr procedure);
void DisposeEventHandlerUPP(EventHandlerUPP procedure);
OSStatus InvokeEventHandlerUPP(EventHandlerCallRef call, EventRef event, void *userData, EventHandlerUPP procedure);
OSStatus InstallEventHandler(EventTargetRef target, EventHandlerUPP handler, ItemCount count,
                             const EventTypeSpec *types, void *userData, EventHandlerRef *handlerRef);
OSStatus RemoveEventHandler(EventHandlerRef handler);
OSStatus AddEventTypesToHandler(EventHandlerRef handler, ItemCount count, const EventTypeSpec *types);
OSStatus RemoveEventTypesFromHandler(EventHandlerRef handler, ItemCount count, const EventTypeSpec *types);
OSStatus CallNextEventHandler(EventHandlerCallRef call, EventRef event);
OSStatus SendEventToEventTarget(EventRef event, EventTargetRef target);
OSStatus SendEventToEventTargetWithOptions(EventRef event, EventTargetRef target, OptionBits options);
enum {
    kEventTargetDontPropagate = 1 << 0,
    kEventTargetSendToAllHandlers = 1 << 1
};

OSStatus EnableSecureEventInput(void);
OSStatus DisableSecureEventInput(void);
Boolean IsSecureEventInputEnabled(void);

#ifdef __cplusplus
}
#endif
#endif
