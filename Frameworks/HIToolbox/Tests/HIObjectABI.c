// HIObject through its C interface: the same program runs against the
// system's Carbon and ours, and both must print the same thing.
#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>

// What each class's handler keeps for an object.
struct Instance {
    HIObjectRef object;
    int tag;
};

static char trace[1024];

static void note(const char *text) {
    strlcat(trace, text, sizeof trace);
    strlcat(trace, " ", sizeof trace);
}

// The handler of every class here: the construct data names the class.
static OSStatus handle(EventHandlerCallRef call, EventRef event, void *data) {
    char text[64];
    UInt32 kind = GetEventKind(event);
    if (GetEventClass(event) == kEventClassHIObject && kind == kEventHIObjectConstruct) {
        assert(call == NULL);
        HIObjectRef object = NULL;
        EventParamType type = 0;
        assert(GetEventParameter(event, kEventParamHIObjectInstance, typeHIObjectRef, &type, sizeof object, NULL, &object) == noErr);
        assert(type == typeHIObjectRef && object != NULL);
        struct Instance *instance = calloc(1, sizeof *instance);
        instance->object = object;
        instance->tag = (int)(intptr_t)data;
        assert(SetEventParameter(event, kEventParamHIObjectInstance, typeVoidPtr, sizeof instance, &instance) == noErr);
        snprintf(text, sizeof text, "construct%d", instance->tag);
        note(text);
        return noErr;
    }
    struct Instance *instance = data;
    assert(HIObjectGetEventHandlerObject(call) != NULL);
    snprintf(text, sizeof text, "%c%u:%d", GetEventClass(event) == kEventClassHIObject ? 'h' : 't', (unsigned)kind, instance->tag);
    note(text);
    if (GetEventClass(event) == kEventClassHIObject && kind == kEventHIObjectInitialize) {
        OSStatus status = CallNextEventHandler(call, event);
        assert(status == noErr);
        return status;
    }
    if (GetEventClass(event) == kEventClassHIObject && kind == kEventHIObjectDestruct) {
        // A delegate installed before an object sees the object's destruct
        // event too; only an object's own one frees its data.
        if (HIObjectGetEventHandlerObject(call) == instance->object) free(instance);
        return noErr;
    }
    return eventNotHandledErr;
}

static const EventTypeSpec events[] = {
    {kEventClassHIObject, kEventHIObjectConstruct},
    {kEventClassHIObject, kEventHIObjectInitialize},
    {kEventClassHIObject, kEventHIObjectDestruct},
    {'test', 1},
};

static void show(const char *label) {
    printf("%s: %s\n", label, trace);
    trace[0] = 0;
}

static void registration(void) {
    HIObjectClassRef base = NULL, sub = NULL, abstract = NULL;
    assert(HIObjectRegisterSubclass(CFSTR("org.example.base"), NULL, 0, handle, 4, events, (void *)1, &base) == noErr);
    assert(base != NULL);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.base"), NULL, 0, handle, 4, events, NULL, NULL) == hiObjectClassExistsErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.sub"), CFSTR("org.example.base"), 0, handle, 4, events, (void *)2, &sub) == noErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.orphan"), CFSTR("org.example.missing"), 0, handle, 4, events, NULL, NULL) == paramErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.nodestruct"), NULL, 0, handle, 2, events, NULL, NULL) == paramErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.noevents"), NULL, 0, handle, 0, NULL, NULL, NULL) == paramErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.options"), NULL, 2, handle, 4, events, NULL, NULL) == paramErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.abstract"), NULL, 0, NULL, 0, NULL, NULL, &abstract) == noErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.single"), NULL, kHIClassOptionSingleton, handle, 4, events, (void *)9, NULL) == noErr);
    assert(HIObjectRegisterSubclass(CFSTR("org.example.subsingle"), CFSTR("org.example.single"), 0, handle, 4, events, NULL, NULL)
           == hiObjectCannotSubclassSingletonErr);
    // The class every other comes from has no name to register under.
    assert(HIObjectRegisterSubclass(CFSTR("org.example.top"), CFSTR("com.apple.hiobject"), 0, handle, 4, events, NULL, NULL) == paramErr);

    HIObjectRef object = NULL;
    assert(HIObjectCreate(CFSTR("org.example.abstract"), NULL, &object) == hiObjectClassIsAbstractErr && object == NULL);
    assert(HIObjectCreate(CFSTR("org.example.missing"), NULL, &object) == paramErr && object == NULL);
    assert(HIObjectCreate(CFSTR("com.apple.hiobject"), NULL, &object) == paramErr && object == NULL);
    assert(HIObjectUnregisterClass(abstract) == noErr);
    assert(HIObjectUnregisterClass(NULL) == paramErr);

    assert(HIObjectCreate(CFSTR("org.example.sub"), NULL, &object) == noErr && object != NULL);
    show("create");
    assert(CFGetRetainCount(object) == 1);
    assert(HIObjectUnregisterClass(sub) == hiObjectClassHasInstancesErr);
    assert(HIObjectUnregisterClass(base) == hiObjectClassHasSubclassesErr);

    CFStringRef identifier = HIObjectCopyClassID(object);
    assert(identifier && CFEqual(identifier, CFSTR("org.example.sub")));
    CFRelease(identifier);
    assert(HIObjectIsOfClass(object, CFSTR("org.example.sub")));
    assert(HIObjectIsOfClass(object, CFSTR("org.example.base")));
    assert(!HIObjectIsOfClass(object, CFSTR("com.apple.hiobject")));
    assert(!HIObjectIsOfClass(object, CFSTR("org.example.single")));
    assert(!HIObjectIsOfClass(NULL, CFSTR("org.example.sub")));
    struct Instance *baseData = HIObjectDynamicCast(object, CFSTR("org.example.base"));
    struct Instance *subData = HIObjectDynamicCast(object, CFSTR("org.example.sub"));
    assert(baseData && baseData->tag == 1 && baseData->object == object);
    assert(subData && subData->tag == 2 && subData->object == object);
    assert(HIObjectDynamicCast(object, CFSTR("org.example.single")) == NULL);
    assert(HIObjectDynamicCast(NULL, CFSTR("org.example.sub")) == NULL);
    assert(HIObjectIsArchivingIgnored(object));
    assert(HIObjectCopyClassID(NULL) == NULL);

    EventTargetRef target = HIObjectGetEventTarget(object);
    assert(target != NULL && HIObjectFromEventTarget(target) == object);
    assert(HIObjectGetEventTarget(NULL) == NULL && HIObjectFromEventTarget(NULL) == NULL);
    EventRef event = NULL;
    assert(CreateEvent(NULL, 'test', 1, 0, kEventAttributeNone, &event) == noErr);
    assert(SendEventToEventTarget(event, target) == eventNotHandledErr);
    show("send");

    CFRelease(object);
    show("release");
    assert(HIObjectUnregisterClass(sub) == noErr);
    assert(HIObjectCreate(CFSTR("org.example.sub"), NULL, &object) == paramErr);

    // A given initialize event has to be one; another is refused.
    EventRef initialize = NULL, other = NULL;
    assert(CreateEvent(NULL, kEventClassHIObject, kEventHIObjectInitialize, 0, kEventAttributeNone, &initialize) == noErr);
    assert(CreateEvent(NULL, 'xxxx', 9, 0, kEventAttributeNone, &other) == noErr);
    assert(HIObjectCreate(CFSTR("org.example.base"), other, &object) == paramErr);
    assert(HIObjectCreate(CFSTR("org.example.base"), initialize, &object) == noErr);
    show("initialize");
    CFRelease(object);
    show("release");
    ReleaseEvent(initialize);
    ReleaseEvent(other);

    HIObjectRef first = NULL, second = NULL;
    assert(HIObjectCreate(CFSTR("org.example.single"), NULL, &first) == noErr);
    assert(HIObjectCreate(CFSTR("org.example.single"), NULL, &second) == noErr);
    assert(first == second && CFGetRetainCount(first) == 3);
    show("singleton");
    ReleaseEvent(event);
}

static void delegates(void) {
    HIObjectRef object = NULL, before = NULL, both = NULL;
    assert(HIObjectCreate(CFSTR("org.example.base"), NULL, &object) == noErr);
    assert(HIObjectCreate(CFSTR("org.example.base"), NULL, &before) == noErr);
    assert(HIObjectCreate(CFSTR("org.example.base"), NULL, &both) == noErr);
    ((struct Instance *)HIObjectDynamicCast(object, CFSTR("org.example.base")))->tag = 10;
    ((struct Instance *)HIObjectDynamicCast(before, CFSTR("org.example.base")))->tag = 20;
    ((struct Instance *)HIObjectDynamicCast(both, CFSTR("org.example.base")))->tag = 30;
    show("create");

    assert(HIObjectAddDelegate(object, both, kHIDelegateBefore) == noErr);
    assert(CFGetRetainCount(both) == 2);
    assert(HIObjectAddDelegate(object, both, kHIDelegateBefore) == hiObjectDelegateAlreadyExistsErr);
    assert(HIObjectAddDelegate(object, both, kHIDelegateAfter) == noErr);
    assert(CFGetRetainCount(both) == 3);
    assert(HIObjectAddDelegate(object, before, kHIDelegateBefore) == noErr);
    assert(HIObjectAddDelegate(object, before, kHIDelegateAll) == paramErr);
    assert(HIObjectAddDelegate(object, before, 7) == paramErr);
    assert(HIObjectAddDelegate(object, NULL, kHIDelegateBefore) == paramErr);
    assert(HIObjectAddDelegate(NULL, before, kHIDelegateBefore) == paramErr);

    CFDictionaryRef list = NULL;
    assert(HIObjectCopyDelegates(object, &list) == noErr && list != NULL);
    CFArrayRef ahead = CFDictionaryGetValue(list, CFSTR("HIDelegateBefore"));
    CFArrayRef behind = CFDictionaryGetValue(list, CFSTR("HIDelegateAfter"));
    assert(ahead && CFArrayGetCount(ahead) == 2);
    assert(CFArrayGetValueAtIndex(ahead, 0) == before && CFArrayGetValueAtIndex(ahead, 1) == both);
    assert(behind && CFArrayGetCount(behind) == 1 && CFArrayGetValueAtIndex(behind, 0) == both);
    CFRelease(list);
    assert(HIObjectCopyDelegates(NULL, &list) == paramErr);

    EventRef event = NULL;
    assert(CreateEvent(NULL, 'test', 1, 0, kEventAttributeNone, &event) == noErr);
    assert(SendEventToEventTarget(event, HIObjectGetEventTarget(object)) == eventNotHandledErr);
    show("delegates");

    assert(HIObjectRemoveDelegate(object, both, kHIDelegateAll) == noErr);
    assert(CFGetRetainCount(both) == 1);
    assert(HIObjectRemoveDelegate(object, both, kHIDelegateBefore) == hiObjectDelegateNotFoundErr);
    assert(HIObjectRemoveDelegate(object, before, kHIDelegateAfter) == hiObjectDelegateNotFoundErr);
    assert(HIObjectRemoveDelegate(object, before, 7) == paramErr);
    assert(HIObjectCopyDelegates(both, &list) == noErr && CFDictionaryGetCount(list) == 0);
    CFRelease(list);

    assert(HIObjectAddDelegate(object, both, kHIDelegateAfter) == noErr);
    CFRelease(object);
    show("destroy");
    CFRelease(before);
    CFRelease(both);
    show("release");
    ReleaseEvent(event);
}

static void standardTargets(void) {
    HIObjectRef application = HIObjectFromEventTarget(GetApplicationEventTarget());
    assert(application != NULL);
    assert(HIObjectGetEventTarget(application) == GetApplicationEventTarget());
    CFStringRef identifier = HIObjectCopyClassID(application);
    assert(identifier && CFEqual(identifier, CFSTR("com.apple.HIApplication")));
    CFRelease(identifier);
    assert(!HIObjectIsArchivingIgnored(application));
    assert(HIObjectCreate(CFSTR("com.apple.HIApplication"), NULL, &application) == paramErr);
    assert(HIObjectIsArchivingIgnored(NULL));
    HIObjectRef dispatcher = HIObjectFromEventTarget(GetEventDispatcherTarget());
    assert(dispatcher != NULL && HIObjectCopyClassID(dispatcher) == NULL);
    assert(HIObjectCreateFromBundle(NULL, &application) == paramErr);
}

int main(void) {
    registration();
    delegates();
    standardTargets();
    puts("HIObject ABI passed");
    return 0;
}
