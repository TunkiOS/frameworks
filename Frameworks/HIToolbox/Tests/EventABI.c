#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

static EventRef sentEvent;
static unsigned handlerOrder;
static OSStatus handler(EventHandlerCallRef call, EventRef event, void *context) {
    assert(event == sentEvent);
    handlerOrder = handlerOrder * 10 + (unsigned)(uintptr_t)context;
    if ((uintptr_t)context == 2) return CallNextEventHandler(call, event);
    return noErr;
}

int main(void) {
    EventRef event = NULL;
    assert(CreateEvent(NULL, 'test', 42, 12.0, kEventAttributeNone, &event) == noErr);
    assert(event && GetEventRetainCount(event) == 1);
    assert(GetEventClass(event) == 'test' && GetEventKind(event) == 42 && GetEventTime(event) == 12.0);
    assert(SetEventTime(event, 13.0) == noErr && GetEventTime(event) == 13.0);
    assert(RetainEvent(event) == event && GetEventRetainCount(event) == 2);
    ReleaseEvent(event);
    assert(GetEventRetainCount(event) == 1);

    UInt32 input = 0x11223344, output = 0;
    EventParamType type = 0;
    ByteCount size = 0;
    assert(SetEventParameter(event, 'data', typeUInt32, sizeof(input), &input) == noErr);
    assert(GetEventParameter(event, 'data', typeUInt32, &type, sizeof(output), &size, &output) == noErr);
    assert(type == typeUInt32 && size == sizeof(input) && output == input);
    output = 0;
    assert(GetEventParameter(event, 'data', typeUInt32, &type, 1, &size, &output) == noErr);
    assert(size == sizeof(input) && output == 0x44);
    assert(RemoveEventParameter(event, 'miss') == noErr);
    assert(GetEventParameter(event, 'miss', typeUInt32, NULL, 0, &size, NULL) == eventParameterNotFoundErr);

    EventRef copy = CopyEventAs(NULL, event, 'copy', 43);
    assert(copy && copy != event && GetEventRetainCount(copy) == 1);
    assert(GetEventClass(copy) == 'copy' && GetEventKind(copy) == 43);
    ReleaseEvent(copy);

    EventQueueRef queue = GetCurrentEventQueue();
    assert(queue == GetMainEventQueue());
    assert(PostEventToQueue(queue, event, kEventPriorityStandard) == noErr);
    assert(IsEventInQueue(queue, event) && GetEventRetainCount(event) == 2);
    assert(PostEventToQueue(queue, event, kEventPriorityHigh) == eventAlreadyPostedErr);
    EventTypeSpec spec = { 'test', 42 };
    EventRef next = NULL;
    assert(ReceiveNextEvent(1, &spec, kEventDurationNoWait, false, &next) == noErr);
    assert(next == event && GetEventRetainCount(event) == 2);
    assert(ReceiveNextEvent(1, &spec, kEventDurationNoWait, true, &next) == noErr);
    assert(next == event && !IsEventInQueue(queue, event) && GetEventRetainCount(event) == 2);
    ReleaseEvent(next);
    assert(GetEventRetainCount(event) == 1);
    assert(RemoveEventFromQueue(queue, event) == eventNotInQueueErr);
    ReleaseEvent(event);
    EventTargetRef target = GetApplicationEventTarget();
    EventHandlerRef lower, upper;
    assert(target && InstallEventHandler(target, handler, 1, &spec, (void *)1, &lower) == noErr);
    assert(InstallEventHandler(target, handler, 1, &spec, (void *)2, &upper) == noErr);
    assert(InstallEventHandler(target, handler, 1, &spec, (void *)2, NULL) == eventHandlerAlreadyInstalledErr);
    assert(CreateEvent(NULL, 'test', 42, 12.0, 0, &sentEvent) == noErr);
    assert(SendEventToEventTarget(sentEvent, target) == noErr && handlerOrder == 21);
    assert(RemoveEventTypesFromHandler(upper, 1, &spec) == noErr);
    handlerOrder = 0;
    assert(SendEventToEventTarget(sentEvent, target) == noErr && handlerOrder == 1);
    assert(AddEventTypesToHandler(upper, 1, &spec) == noErr);
    handlerOrder = 0;
    assert(SendEventToEventTargetWithOptions(sentEvent, target, kEventTargetSendToAllHandlers) == noErr && handlerOrder == 21);
    assert(RemoveEventHandler(upper) == noErr && RemoveEventHandler(lower) == noErr);
    ReleaseEvent(sentEvent);
    puts("64-bit Carbon event ABI passed");
    return 0;
}
