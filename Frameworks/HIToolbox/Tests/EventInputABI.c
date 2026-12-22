// Event queue searches, user input, hot keys, presentation modes, Core
// Graphics conversion and Apple event interaction, through the public C
// interface. The same program passes against the system's HIToolbox.
#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

static EventRef handled;
static OSStatus record(EventHandlerCallRef call, EventRef event, void *context) {
    handled = GetCurrentEvent();
    return (OSStatus)(intptr_t)context;
}

static Boolean kindIs(EventRef event, void *kind) { return GetEventKind(event) == (UInt32)(uintptr_t)kind; }

static EventRef keyEvent(UInt32 kind, UInt32 keyCode, UInt32 modifiers) {
    EventRef event = NULL;
    assert(CreateEvent(NULL, kEventClassKeyboard, kind, 0, 0, &event) == noErr);
    SetEventParameter(event, kEventParamKeyCode, typeUInt32, sizeof keyCode, &keyCode);
    SetEventParameter(event, kEventParamKeyModifiers, typeUInt32, sizeof modifiers, &modifiers);
    return event;
}

static void queues(void) {
    EventQueueRef queue = GetMainEventQueue();
    FlushEventQueue(queue);
    EventRef first, second;
    CreateEvent(NULL, 'qqqq', 1, 0, 0, &first);
    CreateEvent(NULL, 'qqqq', 2, 0, 0, &second);
    PostEventToQueue(queue, first, kEventPriorityStandard);
    PostEventToQueue(queue, second, kEventPriorityStandard);
    EventRef found = AcquireFirstMatchingEventInQueue(queue, 0, NULL, kEventQueueOptionsNone);
    assert(found == first && GetEventRetainCount(first) == 3 && IsEventInQueue(queue, first));
    ReleaseEvent(found);
    EventTypeSpec spec = {'qqqq', 2};
    found = AcquireFirstMatchingEventInQueue(queue, 1, &spec, kEventQueueOptionsNone);
    assert(found == second);
    ReleaseEvent(found);
    assert(AcquireFirstMatchingEventInQueue(queue, 0, NULL, 1) == NULL);
    assert(AcquireFirstMatchingEventInQueue(queue, 1, NULL, 0) == NULL);
    assert(FindSpecificEventInQueue(queue, kindIs, (void *)2) == second && GetEventRetainCount(second) == 2);
    assert(FindSpecificEventInQueue(queue, kindIs, (void *)9) == NULL);
    assert(FindSpecificEventInQueue(queue, NULL, NULL) == NULL);
    assert(FlushSpecificEventsFromQueue(queue, NULL, NULL) == paramErr);
    assert(FlushSpecificEventsFromQueue(queue, kindIs, (void *)1) == noErr);
    assert(!IsEventInQueue(queue, first) && IsEventInQueue(queue, second) && GetEventRetainCount(first) == 1);
    FlushEventQueue(queue);
    ReleaseEvent(first);
    ReleaseEvent(second);

    // FlushEvents removes the keyboard events of a classic mask, up to the stop mask.
    EventRef down = keyEvent(kEventRawKeyDown, 0, 0), up = keyEvent(kEventRawKeyUp, 0, 0), mouse;
    CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &mouse);
    PostEventToQueue(queue, down, kEventPriorityStandard);
    PostEventToQueue(queue, mouse, kEventPriorityStandard);
    PostEventToQueue(queue, up, kEventPriorityStandard);
    FlushEvents(keyDownMask, 0);
    assert(!IsEventInQueue(queue, down) && IsEventInQueue(queue, mouse) && IsEventInQueue(queue, up));
    FlushEvents(everyEvent, 0);
    assert(IsEventInQueue(queue, mouse) && !IsEventInQueue(queue, up));
    FlushEventQueue(queue);

    // A request to cancel goes with the input events ahead of it.
    EventRef escape = keyEvent(kEventRawKeyDown, 53, 0), after = keyEvent(kEventRawKeyDown, 0, 0), other;
    CreateEvent(NULL, 'test', 1, 0, 0, &other);
    PostEventToQueue(queue, other, kEventPriorityStandard);
    PostEventToQueue(queue, down, kEventPriorityStandard);
    PostEventToQueue(queue, escape, kEventPriorityStandard);
    PostEventToQueue(queue, after, kEventPriorityStandard);
    assert(CheckEventQueueForUserCancel());
    assert(IsEventInQueue(queue, other) && !IsEventInQueue(queue, down) && !IsEventInQueue(queue, escape) && IsEventInQueue(queue, after));
    assert(!CheckEventQueueForUserCancel());
    FlushEventQueue(queue);
    puts("queues passed");
}

static void cancelAndCommandKeys(void) {
    assert(IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 53, optionKey)));
    assert(IsUserCancelEventRef(keyEvent(kEventRawKeyRepeat, 53, 0)));
    assert(!IsUserCancelEventRef(keyEvent(kEventRawKeyUp, 53, 0)));
    assert(IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 47, cmdKey)));
    assert(IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 65, cmdKey | controlKey)));
    assert(!IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 47, cmdKey | shiftKey)));
    assert(!IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 47, cmdKey | optionKey)));
    assert(!IsUserCancelEventRef(keyEvent(kEventRawKeyDown, 47, 0)));

    EventRecord record = {0};
    record.what = keyDown;
    record.message = 'x' | 47 << 8;
    record.modifiers = 0;
    assert(IsCmdChar(&record, '.') && IsCmdChar(&record, '>') && !IsCmdChar(&record, ','));
    record.modifiers = optionKey;
    assert(!IsCmdChar(&record, '.'));
    record.message = '.';
    record.modifiers = cmdKey;
    assert(!IsCmdChar(&record, '.') && IsCmdChar(&record, 'A'));
    puts("cancel and command keys passed");
}

static void currentEvents(void) {
    assert(GetCurrentEvent() == NULL);
    EventTypeSpec spec = {kEventClassMouse, kEventMouseDown};
    EventHandlerRef handler;
    assert(InstallEventHandler(GetApplicationEventTarget(), record, 1, &spec, (void *)eventNotHandledErr, &handler) == noErr);
    EventRef event;
    CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, kEventAttributeUserEvent, &event);
    UInt32 chord = 1;
    SetEventParameter(event, kEventParamMouseChord, typeUInt32, sizeof chord, &chord);
    assert(SendEventToEventTarget(event, GetEventDispatcherTarget()) == eventNotHandledErr);
    assert(handled == event && GetCurrentEvent() == NULL && GetCurrentEventButtonState() == 1);
    EventRef plain;
    CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &plain);
    assert(SendEventToEventTarget(plain, GetEventDispatcherTarget()) == eventNotHandledErr && handled == NULL);
    RemoveEventHandler(handler);
    ReleaseEvent(event);
    ReleaseEvent(plain);

    // A command without a source goes to the application; one from a menu does not.
    spec.eventClass = kEventClassCommand;
    spec.eventKind = kEventCommandProcess;
    assert(InstallEventHandler(GetApplicationEventTarget(), record, 1, &spec, (void *)noErr, &handler) == noErr);
    HICommand command = {0};
    command.commandID = 'abcd';
    assert(ProcessHICommand(&command) == noErr);
    command.attributes = kHICommandFromMenu;
    assert(ProcessHICommand(&command) == eventNotHandledErr);
    assert(ProcessHICommand(NULL) == eventNotHandledErr);
    RemoveEventHandler(handler);
    puts("current events passed");
}

static void coreGraphicsEvents(void) {
    CGEventRef key = CGEventCreateKeyboardEvent(NULL, 47, true);
    CGEventSetFlags(key, kCGEventFlagMaskCommand);
    CGEventSetTimestamp(key, 2000000000ull);
    EventRef event = NULL;
    assert(CreateEventWithCGEvent(NULL, key, 0, &event) == noErr);
    assert(GetEventClass(event) == kEventClassKeyboard && GetEventKind(event) == kEventRawKeyDown && GetEventTime(event) == 2.0);
    UInt32 code = 0, modifiers = 0;
    GetEventParameter(event, kEventParamKeyCode, typeUInt32, NULL, sizeof code, NULL, &code);
    GetEventParameter(event, kEventParamKeyModifiers, typeUInt32, NULL, sizeof modifiers, NULL, &modifiers);
    assert(code == 47 && modifiers == cmdKey && IsUserCancelEventRef(event));
    CFIndex count = CFGetRetainCount(key);
    CGEventRef copied = CopyEventCGEvent(event);
    assert(copied == key && CFGetRetainCount(key) == count + 1);
    CFRelease(copied);
    EventRef copy = CopyEvent(event);
    copied = CopyEventCGEvent(copy);
    assert(copied == key);
    CFRelease(copied);
    ReleaseEvent(copy);
    ReleaseEvent(event);
    assert(CFGetRetainCount(key) == count - 1);
    assert(CreateEventWithCGEvent(NULL, NULL, 0, &event) == paramErr);

    CGEventRef mouse = CGEventCreateMouseEvent(NULL, kCGEventLeftMouseDown, CGPointMake(5, 6), kCGMouseButtonLeft);
    assert(CreateEventWithCGEvent(NULL, mouse, 0, &event) == noErr);
    HIPoint location = {0};
    EventMouseButton button = 0;
    GetEventParameter(event, kEventParamMouseLocation, typeHIPoint, NULL, sizeof location, NULL, &location);
    GetEventParameter(event, kEventParamMouseButton, typeMouseButton, NULL, sizeof button, NULL, &button);
    assert(GetEventClass(event) == kEventClassMouse && GetEventKind(event) == kEventMouseDown);
    assert(location.x == 5 && location.y == 6 && button == kEventMouseButtonPrimary);
    ReleaseEvent(event);
    CGEventRef other = CGEventCreate(NULL);
    CGEventSetType(other, 13);
    assert(CreateEventWithCGEvent(NULL, other, 0, &event) == noErr && GetEventClass(event) == 'cgs ' && GetEventKind(event) == 13);
    ReleaseEvent(event);
    CreateEvent(NULL, kEventClassKeyboard, kEventRawKeyDown, 0, 0, &event);
    assert(CopyEventCGEvent(event) == NULL && CopyEventCGEvent(NULL) == NULL);
    ReleaseEvent(event);
    CFRelease(key);
    CFRelease(mouse);
    CFRelease(other);
    puts("Core Graphics events passed");
}

static void hotKeys(void) {
    EventHotKeyID identifier = {'test', 1};
    EventHotKeyRef first = NULL, second = NULL;
    UInt32 modifiers = cmdKey | optionKey | controlKey | shiftKey;
    assert(RegisterEventHotKey(0x7a, modifiers, identifier, GetApplicationEventTarget(), 0, &first) == noErr && first);
    assert(RegisterEventHotKey(0x7a, modifiers, identifier, GetApplicationEventTarget(), 0, &second) == eventHotKeyExistsErr);
    assert(RegisterEventHotKey(0x79, modifiers, identifier, NULL, 0, &second) == paramErr);
    assert(RegisterEventHotKey(0x79, modifiers, identifier, GetApplicationEventTarget(), 0x10, &second) == paramErr);
    assert(UnregisterEventHotKey(first) == noErr);
    assert(UnregisterEventHotKey(first) == paramErr && UnregisterEventHotKey(NULL) == paramErr);

    CFArrayRef symbolic = NULL;
    assert(CopySymbolicHotKeys(&symbolic) == noErr && symbolic);
    CFRelease(symbolic);
    assert(GetSymbolicHotKeyMode() == 0);
    void *all = PushSymbolicHotKeyMode(kHIHotKeyModeAllDisabled);
    void *most = PushSymbolicHotKeyMode(kHIHotKeyModeAllDisabledExceptUniversalAccess);
    assert(all && most && all != most && GetSymbolicHotKeyMode() == kHIHotKeyModeAllDisabledExceptUniversalAccess);
    PopSymbolicHotKeyMode(all);
    assert(GetSymbolicHotKeyMode() == kHIHotKeyModeAllDisabledExceptUniversalAccess);
    PopSymbolicHotKeyMode(most);
    PopSymbolicHotKeyMode(NULL);
    assert(GetSymbolicHotKeyMode() == 0);
    puts("hot keys passed");
}

static void systemInterface(void) {
    assert(KBGetLayoutType(1) == kKeyboardANSI && KBGetLayoutType(4) == kKeyboardISO);
    assert(KBGetLayoutType(18) == kKeyboardJIS && KBGetLayoutType(0) == kKeyboardUnknown && KBGetLayoutType(300) == kKeyboardUnknown);

    EventTime time = -1;
    HISize distance = {-1, -1};
    assert(HIMouseTrackingGetParameters(kMouseParamsSticky, &time, &distance) == noErr);
    assert(time > 0.33 && time < 0.34 && distance.width == 6 && distance.height == 6);
    assert(HIMouseTrackingGetParameters(kMouseParamsDragInitiation, &time, &distance) == noErr && time == 0 && distance.width == 4);
    assert(HIMouseTrackingGetParameters('zzzz', &time, &distance) == paramErr);
    assert(HIMouseTrackingGetParameters(kMouseParamsSticky, NULL, NULL) == noErr);

    HIPoint point = {-1, -1};
    assert(HIGetMousePosition(kHICoordSpace72DPIGlobal, NULL, &point) == &point);
    assert(HIGetMousePosition(99, NULL, &point) == &point && point.x == 0 && point.y == 0);
    assert(HIGetMousePosition(kHICoordSpace72DPIGlobal, NULL, NULL) == NULL);

    SystemUIMode mode = 99;
    SystemUIOptions options = 99;
    GetSystemUIMode(&mode, &options);
    assert(mode == kUIModeNormal && options == 0);
    assert(SetSystemUIMode(kUIModeAllHidden, kUIOptionAutoShowMenuBar) == noErr);
    GetSystemUIMode(&mode, &options);
    assert(mode == kUIModeAllHidden && options == kUIOptionAutoShowMenuBar);
    assert(SetSystemUIMode(99, 0) == paramErr && SetSystemUIMode(kUIModeNormal, 1u << 17) == paramErr);
    assert(SetSystemUIMode(kUIModeNormal, 0) == noErr);
    puts("system interface passed");
}

static AppleEvent saved, savedReply;
static int suspending;
static OSType currentClass(void) {
    AppleEvent current;
    assert(AEGetTheCurrentEvent(&current) == noErr);
    if (current.descriptorType == typeNull) return 0;
    OSType eventClass = 0;
    AEGetAttributePtr(&current, keyEventClassAttr, typeType, NULL, &eventClass, sizeof eventClass, NULL);
    return eventClass;
}
static OSErr appleEventHandler(const AppleEvent *event, AppleEvent *reply, SRefCon refcon) {
    assert(currentClass() == 'tst1');
    if (suspending) {
        AEDuplicateDesc(event, &saved);
        AEDuplicateDesc(reply, &savedReply);
        assert(AESuspendTheCurrentEvent(event) == noErr && currentClass() == 0);
    }
    return noErr;
}
static OSErr resumer(const AppleEvent *event, AppleEvent *reply, SRefCon refcon) {
    assert(currentClass() == 'tst1' && refcon == (SRefCon)5);
    return 7;
}

static void appleEvents(void) {
    AEInteractAllowed level = -1;
    assert(AEGetInteractionAllowed(&level) == noErr && level == kAEInteractWithAll);
    assert(AESetInteractionAllowed(7) == paramErr);
    assert(AESetInteractionAllowed(kAEInteractWithSelf) == noErr && AEGetInteractionAllowed(&level) == noErr && level == kAEInteractWithSelf);
    assert(AEGetTheCurrentEvent(NULL) == paramErr && currentClass() == 0);
    AppleEvent null = {typeNull, NULL};
    assert(AEResetTimer(&null) == errAEReplyNotValid && AEResetTimer(NULL) == errAEReplyNotValid);
    assert(AESuspendTheCurrentEvent(&null) == paramErr);
    EventRecord record = {0};
    assert(AEProcessAppleEvent(&record) == noOutstandingHLE);
    assert(AEProcessEvent(NULL) == paramErr);
    EventRef carbon;
    CreateEvent(NULL, kEventClassAppleEvent, kEventAppleEvent, 0, 0, &carbon);
    assert(AEProcessEvent(carbon) == eventParameterNotFoundErr);
    ReleaseEvent(carbon);

    AEInstallEventHandler('tst1', 'evt1', appleEventHandler, 0, false);
    ProcessSerialNumber process = {0, kCurrentProcess};
    AEAddressDesc address;
    AECreateDesc(typeProcessSerialNumber, &process, sizeof process, &address);
    AppleEvent event, reply;
    AECreateAppleEvent('tst1', 'evt1', &address, kAutoGenerateReturnID, kAnyTransactionID, &event);
    assert(AESend(&event, &reply, kAEWaitReply, kAENormalPriority, kAEDefaultTimeout, NULL, NULL) == noErr);
    assert(reply.descriptorType == typeAppleEvent && currentClass() == 0);
    AEDisposeDesc(&reply);
    assert(AESend(&null, &reply, kAEWaitReply, kAENormalPriority, kAEDefaultTimeout, NULL, NULL) == paramErr);

    suspending = 1;
    assert(AESend(&event, &reply, kAEWaitReply, kAENormalPriority, kAEDefaultTimeout, NULL, NULL) == errAETimeout);
    suspending = 0;
    assert(AESetTheCurrentEvent(&saved) == noErr && currentClass() == 'tst1');
    assert(AEResumeTheCurrentEvent(&saved, &savedReply, (AEEventHandlerUPP)kAENoDispatch, 0) == noErr && currentClass() == 0);
    assert(AEResumeTheCurrentEvent(&saved, &savedReply, (AEEventHandlerUPP)kAEUseStandardDispatch, 0) == paramErr);
    AEDisposeDesc(&saved);
    AEDisposeDesc(&savedReply);
    suspending = 1;
    AESend(&event, &reply, kAEWaitReply, kAENormalPriority, kAEDefaultTimeout, NULL, NULL);
    suspending = 0;
    assert(AEResumeTheCurrentEvent(&saved, &savedReply, resumer, (SRefCon)5) == 7 && currentClass() == 0);
    AEDisposeDesc(&saved);
    AEDisposeDesc(&savedReply);
    AEDisposeDesc(&event);
    AEDisposeDesc(&address);
    puts("Apple events passed");
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    queues();
    cancelAndCommandKeys();
    currentEvents();
    coreGraphicsEvents();
    hotKeys();
    systemInterface();
    appleEvents();
    return 0;
}
