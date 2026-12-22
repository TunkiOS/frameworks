/// Events, event queues, event loops, timers and handlers: the core of the event system.
#ifndef __CARBONEVENTSCORE__
#define __CARBONEVENTSCORE__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The opaque struct behind an event ref reference.
struct OpaqueEventRef;

/// An opaque reference to an event.
typedef struct OpaqueEventRef *EventRef;

/// Event values.
enum {
    /// Error: event already posted.
    eventAlreadyPostedErr = -9860,
    /// Error: event target busy.
    eventTargetBusyErr = -9861,
    /// Error: event class invalid.
    eventClassInvalidErr = -9862,
    /// Error: event class incorrect.
    eventClassIncorrectErr = -9864,
    /// Error: event defer accessibility event.
    eventDeferAccessibilityEventErr = -9865,
    /// Error: event handler already installed.
    eventHandlerAlreadyInstalledErr = -9866,
    /// Error: event internal.
    eventInternalErr = -9868,
    /// Error: event kind incorrect.
    eventKindIncorrectErr = -9869,
    /// Error: event parameter not found.
    eventParameterNotFoundErr = -9870,
    /// Error: event not handled.
    eventNotHandledErr = -9874,
    /// Error: event loop timed out.
    eventLoopTimedOutErr = -9875,
    /// Error: event loop quit.
    eventLoopQuitErr = -9876,
    /// Error: event not in queue.
    eventNotInQueueErr = -9877,
    /// Error: event hot key exists.
    eventHotKeyExistsErr = -9878,
    /// Error: event hot key invalid.
    eventHotKeyInvalidErr = -9879,
    /// Error: event pass to next target.
    eventPassToNextTargetErr = -9880
};

/// Event param values.
enum {
    /// Event param: direct object.
    kEventParamDirectObject = '----',
    /// Event param: drag ref.
    kEventParamDragRef = 'drag'
};

/// Type values.
enum {
    /// Type: drag ref.
    typeDragRef = 'drag',
    /// Type: CT font ref.
    typeCTFontRef = 'ctfr',
    /// Type: CT glyph info ref.
    typeCTGlyphInfoRef = 'ctgi'
};

/// The event priority type.
typedef SInt16 EventPriority;

/// Event priority values.
enum {
    /// Event priority: low.
    kEventPriorityLow = 0,
    /// Event priority: standard.
    kEventPriorityStandard = 1,
    /// Event priority: high.
    kEventPriorityHigh = 2
};

/// Event values.
enum {
    /// Event: leave in queue.
    kEventLeaveInQueue = 0,
    /// Event: remove from queue.
    kEventRemoveFromQueue = 1
};

/// The event time type.
typedef double EventTime;

/// The event timeout type.
typedef EventTime EventTimeout;

/// The event timer interval type.
typedef EventTime EventTimerInterval;

/// Event duration second.
#define kEventDurationSecond ((EventTime) 1.0)

/// Event duration millisecond.
#define kEventDurationMillisecond ((EventTime) (kEventDurationSecond / 1000))

/// Event duration microsecond.
#define kEventDurationMicrosecond ((EventTime) (kEventDurationSecond / 1000000))

/// Event duration nanosecond.
#define kEventDurationNanosecond ((EventTime) (kEventDurationSecond / 1000000000))

/// Event duration minute.
#define kEventDurationMinute ((EventTime) (kEventDurationSecond * 60))

/// Event duration hour.
#define kEventDurationHour ((EventTime) (kEventDurationMinute * 60))

/// Event duration day.
#define kEventDurationDay ((EventTime) (kEventDurationHour * 24))

/// Event duration no wait.
#define kEventDurationNoWait ((EventTime) 0.0)

/// Event duration forever.
#define kEventDurationForever ((EventTime) (-1.0))

/// Ticks to event time.
#define TicksToEventTime(t) ((EventTime) ((t) / 60.0))

/// Event time to ticks.
#define EventTimeToTicks(t) ((UInt32) (((t) * 60) + 0.5))

/// The layout of an event type spec.
struct EventTypeSpec {
    /// Event class.
    OSType eventClass;
    /// Event kind.
    UInt32 eventKind;
};

/// The event type spec record.
typedef struct EventTypeSpec EventTypeSpec;

/// Get event type count.
#define GetEventTypeCount(t) (sizeof ((t)) / sizeof (EventTypeSpec))

/// The event param name type.
typedef OSType EventParamName;

/// The event param type type.
typedef OSType EventParamType;

/// The opaque struct behind an event loop ref reference.
struct OpaqueEventLoopRef;

/// An opaque reference to an event loop.
typedef struct OpaqueEventLoopRef *EventLoopRef;

/// Gets current event loop.
extern EventLoopRef GetCurrentEventLoop(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets main event loop.
extern EventLoopRef GetMainEventLoop(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Runs current event loop.
extern OSStatus RunCurrentEventLoop(EventTimeout inTimeout) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Quits event loop.
extern OSStatus QuitEventLoop(EventLoopRef inEventLoop) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets CF run loop from event loop.
extern CFTypeRef GetCFRunLoopFromEventLoop(EventLoopRef inEventLoop) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Performs the receive next event operation.
extern OSStatus ReceiveNextEvent(ItemCount inNumTypes, const EventTypeSpec *inList, EventTimeout inTimeout, Boolean inPullEvent, EventRef *outEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The event attributes type.
typedef UInt32 EventAttributes;

/// Event attribute values.
enum {
    /// Event attribute: none.
    kEventAttributeNone = 0,
    /// Event attribute: user event.
    kEventAttributeUserEvent = 1 << 0,
    /// Event attribute: monitored.
    kEventAttributeMonitored = 1 << 3
};

/// Mac create event.
#define MacCreateEvent CreateEvent

/// Creates event.
extern OSStatus CreateEvent(CFAllocatorRef inAllocator, OSType inClassID, UInt32 inKind, EventTime inWhen, EventAttributes inAttributes, EventRef *outEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Copies event.
extern EventRef CopyEvent(EventRef inOther) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Copies event as.
extern EventRef CopyEventAs(CFAllocatorRef inAllocator, EventRef inOther, OSType inEventClass, UInt32 inEventKind) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Retains event.
extern EventRef RetainEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event retain count.
extern ItemCount GetEventRetainCount(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases event.
extern void ReleaseEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sets event parameter.
extern OSStatus SetEventParameter(EventRef inEvent, EventParamName inName, EventParamType inType, ByteCount inSize, const void *inDataPtr) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event parameter.
extern OSStatus GetEventParameter(EventRef inEvent, EventParamName inName, EventParamType inDesiredType, EventParamType *outActualType, ByteCount inBufferSize, ByteCount *outActualSize, void *outData) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Removes event parameter.
extern OSStatus RemoveEventParameter(EventRef inEvent, EventParamName inName) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Gets event class.
extern OSType GetEventClass(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event kind.
extern UInt32 GetEventKind(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event time.
extern EventTime GetEventTime(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sets event time.
extern OSStatus SetEventTime(EventRef inEvent, EventTime inTime) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Creates event with CG event.
extern OSStatus CreateEventWithCGEvent(CFAllocatorRef inAllocator, CGEventRef inEvent, EventAttributes inAttributes, EventRef *outEvent) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies event CG event.
extern CGEventRef CopyEventCGEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// The opaque struct behind an event queue ref reference.
struct OpaqueEventQueueRef;

/// An opaque reference to an event queue.
typedef struct OpaqueEventQueueRef *EventQueueRef;

/// Gets current event queue.
extern EventQueueRef GetCurrentEventQueue(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets main event queue.
extern EventQueueRef GetMainEventQueue(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The callback signature for event comparator.
typedef Boolean (*EventComparatorProcPtr)(EventRef inEvent, void *inCompareData);

/// A universal procedure pointer to an event comparator callback.
typedef EventComparatorProcPtr EventComparatorUPP;

/// Wraps a procedure as an event comparator UPP.
extern EventComparatorUPP NewEventComparatorUPP(EventComparatorProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an event comparator UPP.
extern void DisposeEventComparatorUPP(EventComparatorUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an event comparator UPP wraps.
extern Boolean InvokeEventComparatorUPP(EventRef inEvent, void *inCompareData, EventComparatorUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the event comparator UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EventComparatorUPP NewEventComparatorUPP(EventComparatorProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEventComparatorUPP(EventComparatorUPP) { }
    inline Boolean InvokeEventComparatorUPP(EventRef inEvent, void *inCompareData, EventComparatorUPP userUPP) { return (*userUPP)(inEvent, inCompareData); }
#else
    #define NewEventComparatorUPP(userRoutine) ((EventComparatorUPP)userRoutine)
    #define DisposeEventComparatorUPP(userUPP)
    #define InvokeEventComparatorUPP(inEvent, inCompareData, userUPP) (*userUPP)(inEvent, inCompareData)
#endif

/// Posts event to queue.
extern OSStatus PostEventToQueue(EventQueueRef inQueue, EventRef inEvent, EventPriority inPriority) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Flushes events matching list from queue.
extern OSStatus FlushEventsMatchingListFromQueue(EventQueueRef inQueue, ItemCount inNumTypes, const EventTypeSpec *inList) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Flushes specific events from queue.
extern OSStatus FlushSpecificEventsFromQueue(EventQueueRef inQueue, EventComparatorUPP inComparator, void *inCompareData) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Flushes event queue.
extern OSStatus FlushEventQueue(EventQueueRef inQueue) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Finds specific event in queue.
extern EventRef FindSpecificEventInQueue(EventQueueRef inQueue, EventComparatorUPP inComparator, void *inCompareData) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets num events in queue.
extern ItemCount GetNumEventsInQueue(EventQueueRef inQueue) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Removes event from queue.
extern OSStatus RemoveEventFromQueue(EventQueueRef inQueue, EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Reports whether event in queue.
extern Boolean IsEventInQueue(EventQueueRef inQueue, EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Constants.
enum {
    /// Event queue options none.
    kEventQueueOptionsNone = 0
};

/// Acquires first matching event in queue.
extern EventRef AcquireFirstMatchingEventInQueue(EventQueueRef inQueue, ItemCount inNumTypes, const EventTypeSpec *inList, OptionBits inOptions) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets current event.
extern EventRef GetCurrentEvent(void) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets current event button state.
extern UInt32 GetCurrentEventButtonState(void) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets current event key modifiers.
extern UInt32 GetCurrentEventKeyModifiers(void) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets mouse position (HI).
extern HIPoint *HIGetMousePosition(HICoordinateSpace inSpace, void *inObject, HIPoint *outPoint) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Gets current button state.
extern UInt32 GetCurrentButtonState(void) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets current key modifiers.
extern UInt32 GetCurrentKeyModifiers(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets current event time.
extern EventTime GetCurrentEventTime(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The opaque struct behind an event loop timer reference.
struct __EventLoopTimer;

/// An opaque reference to an event loop timer.
typedef struct __EventLoopTimer *EventLoopTimerRef;

/// The callback signature for event loop timer.
typedef void (*EventLoopTimerProcPtr)(EventLoopTimerRef inTimer, void *inUserData);

/// Event loop idle timer values.
enum {
    /// Event loop idle timer: started.
    kEventLoopIdleTimerStarted = 1,
    /// Event loop idle timer: idling.
    kEventLoopIdleTimerIdling = 2,
    /// Event loop idle timer: stopped.
    kEventLoopIdleTimerStopped = 3
};

/// The event loop idle timer message type.
typedef UInt16 EventLoopIdleTimerMessage;

/// The callback signature for event loop idle timer.
typedef void (*EventLoopIdleTimerProcPtr)(EventLoopTimerRef inTimer, EventLoopIdleTimerMessage inState, void *inUserData);

/// A universal procedure pointer to an event loop timer callback.
typedef EventLoopTimerProcPtr EventLoopTimerUPP;

/// A universal procedure pointer to an event loop idle timer callback.
typedef EventLoopIdleTimerProcPtr EventLoopIdleTimerUPP;

/// Wraps a procedure as an event loop timer UPP.
extern EventLoopTimerUPP NewEventLoopTimerUPP(EventLoopTimerProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an event loop idle timer UPP.
extern EventLoopIdleTimerUPP NewEventLoopIdleTimerUPP(EventLoopIdleTimerProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Releases an event loop timer UPP.
extern void DisposeEventLoopTimerUPP(EventLoopTimerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an event loop idle timer UPP.
extern void DisposeEventLoopIdleTimerUPP(EventLoopIdleTimerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Calls the procedure that an event loop timer UPP wraps.
extern void InvokeEventLoopTimerUPP(EventLoopTimerRef inTimer, void *inUserData, EventLoopTimerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an event loop idle timer UPP wraps.
extern void InvokeEventLoopIdleTimerUPP(EventLoopTimerRef inTimer, EventLoopIdleTimerMessage inState, void *inUserData, EventLoopIdleTimerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Inline and macro forms of the event loop timer UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EventLoopTimerUPP NewEventLoopTimerUPP(EventLoopTimerProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEventLoopTimerUPP(EventLoopTimerUPP) { }
    inline void InvokeEventLoopTimerUPP(EventLoopTimerRef inTimer, void *inUserData, EventLoopTimerUPP userUPP) { (*userUPP)(inTimer, inUserData); }
#else
    #define NewEventLoopTimerUPP(userRoutine) ((EventLoopTimerUPP)userRoutine)
    #define DisposeEventLoopTimerUPP(userUPP)
    #define InvokeEventLoopTimerUPP(inTimer, inUserData, userUPP) (*userUPP)(inTimer, inUserData)
#endif

/// Inline and macro forms of the event loop idle timer UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EventLoopIdleTimerUPP NewEventLoopIdleTimerUPP(EventLoopIdleTimerProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEventLoopIdleTimerUPP(EventLoopIdleTimerUPP) { }
    inline void InvokeEventLoopIdleTimerUPP(EventLoopTimerRef inTimer, EventLoopIdleTimerMessage inState, void *inUserData, EventLoopIdleTimerUPP userUPP) { (*userUPP)(inTimer, inState, inUserData); }
#else
    #define NewEventLoopIdleTimerUPP(userRoutine) ((EventLoopIdleTimerUPP)userRoutine)
    #define DisposeEventLoopIdleTimerUPP(userUPP)
    #define InvokeEventLoopIdleTimerUPP(inTimer, inState, inUserData, userUPP) (*userUPP)(inTimer, inState, inUserData)
#endif

/// Installs event loop timer.
extern OSStatus InstallEventLoopTimer(EventLoopRef inEventLoop, EventTimerInterval inFireDelay, EventTimerInterval inInterval, EventLoopTimerUPP inTimerProc, void *inTimerData, EventLoopTimerRef *outTimer) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Removes event loop timer.
extern OSStatus RemoveEventLoopTimer(EventLoopTimerRef inTimer) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sets event loop timer next fire time.
extern OSStatus SetEventLoopTimerNextFireTime(EventLoopTimerRef inTimer, EventTimerInterval inNextFire) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The opaque struct behind an event handler ref reference.
struct OpaqueEventHandlerRef;

/// An opaque reference to an event handler.
typedef struct OpaqueEventHandlerRef *EventHandlerRef;

/// The opaque struct behind an event handler call ref reference.
struct OpaqueEventHandlerCallRef;

/// An opaque reference to an event handler call.
typedef struct OpaqueEventHandlerCallRef *EventHandlerCallRef;

/// The callback signature for event handler.
typedef OSStatus (*EventHandlerProcPtr)(EventHandlerCallRef inHandlerCallRef, EventRef inEvent, void *inUserData);

/// A universal procedure pointer to an event handler callback.
typedef EventHandlerProcPtr EventHandlerUPP;

/// Wraps a procedure as an event handler UPP.
extern EventHandlerUPP NewEventHandlerUPP(EventHandlerProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an event handler UPP.
extern void DisposeEventHandlerUPP(EventHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an event handler UPP wraps.
extern OSStatus InvokeEventHandlerUPP(EventHandlerCallRef inHandlerCallRef, EventRef inEvent, void *inUserData, EventHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the event handler UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EventHandlerUPP NewEventHandlerUPP(EventHandlerProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEventHandlerUPP(EventHandlerUPP) { }
    inline OSStatus InvokeEventHandlerUPP(EventHandlerCallRef inHandlerCallRef, EventRef inEvent, void *inUserData, EventHandlerUPP userUPP) { return (*userUPP)(inHandlerCallRef, inEvent, inUserData); }
#else
    #define NewEventHandlerUPP(userRoutine) ((EventHandlerUPP)userRoutine)
    #define DisposeEventHandlerUPP(userUPP)
    #define InvokeEventHandlerUPP(inHandlerCallRef, inEvent, inUserData, userUPP) (*userUPP)(inHandlerCallRef, inEvent, inUserData)
#endif

/// The opaque struct behind an event target ref reference.
struct OpaqueEventTargetRef;

/// An opaque reference to an event target.
typedef struct OpaqueEventTargetRef *EventTargetRef;

/// Installs event handler.
extern OSStatus InstallEventHandler(EventTargetRef inTarget, EventHandlerUPP inHandler, ItemCount inNumTypes, const EventTypeSpec *inList, void *inUserData, EventHandlerRef *outRef) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Removes event handler.
extern OSStatus RemoveEventHandler(EventHandlerRef inHandlerRef) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Adds event types to handler.
extern OSStatus AddEventTypesToHandler(EventHandlerRef inHandlerRef, ItemCount inNumTypes, const EventTypeSpec *inList) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Removes event types from handler.
extern OSStatus RemoveEventTypesFromHandler(EventHandlerRef inHandlerRef, ItemCount inNumTypes, const EventTypeSpec *inList) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls next event handler.
extern OSStatus CallNextEventHandler(EventHandlerCallRef inCallRef, EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Event target values.
enum {
    /// Event target: dont propagate.
    kEventTargetDontPropagate = (1 << 0),
    /// Event target: send to all handlers.
    kEventTargetSendToAllHandlers = (1 << 1)
};

/// Sends event to event target.
extern OSStatus SendEventToEventTarget(EventRef inEvent, EventTargetRef inTarget) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sends event to event target with options.
extern OSStatus SendEventToEventTargetWithOptions(EventRef inEvent, EventTargetRef inTarget, OptionBits inOptions) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Enables secure event input.
extern OSStatus EnableSecureEventInput(void) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Disables secure event input.
extern OSStatus DisableSecureEventInput(void) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Reports whether secure event input enabled.
extern Boolean IsSecureEventInputEnabled(void) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __CARBONEVENTSCORE__ */
