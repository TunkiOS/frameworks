// Accessibility elements of Carbon objects in the 32-bit HIToolbox, off Apple
// platforms: an HIObject and a 64-bit identifier as one Core Foundation
// object. Swift cannot spell the runtime's class record, and there is nothing
// to them but the record, so they are whole in this file.
//
// An element doesn't keep its object alive: it names it. That is ours, as
// the header doesn't say. No program watches the interface here, so a
// notification has no one to go to.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolbox.h>
#include <pthread.h>
#include <stdint.h>

// Core Foundation's runtime class record, version 0.
typedef struct {
    CFIndex version;
    const char *className;
    void (*init)(CFTypeRef);
    CFTypeRef (*copy)(CFAllocatorRef, CFTypeRef);
    void (*finalize)(CFTypeRef);
    Boolean (*equal)(CFTypeRef, CFTypeRef);
    CFHashCode (*hash)(CFTypeRef);
    CFStringRef (*copyFormattingDesc)(CFTypeRef, CFDictionaryRef);
    CFStringRef (*copyDebugDesc)(CFTypeRef);
    void (*reclaim)(CFTypeRef);
    uint32_t (*refcount)(intptr_t, CFTypeRef);
    uintptr_t requiredAlignment;
} ElementRuntimeClass;

// What an element holds after Core Foundation's own part.
typedef struct {
    CFRuntimeBase base;
    HIObjectRef object;
    UInt64 identifier;
} Element;

static const Element *Read(CFTypeRef element) { return (const Element *)element; }

// Two elements of the same object and identifier are the same accessible object.
static Boolean EqualElements(CFTypeRef first, CFTypeRef second) {
    return Read(first)->object == Read(second)->object && Read(first)->identifier == Read(second)->identifier;
}

static CFHashCode HashElement(CFTypeRef element) {
    UInt64 identifier = Read(element)->identifier;
    return (CFHashCode)(uintptr_t)Read(element)->object ^ (CFHashCode)identifier ^ (CFHashCode)(identifier >> 32);
}

static CFStringRef DescribeElement(CFTypeRef element) {
    return CFStringCreateWithFormat(kCFAllocatorDefault, NULL, CFSTR("AXUIElementRef %p of HIObjectRef %p, identifier %llu"), element,
                                    (void *)Read(element)->object, (unsigned long long)Read(element)->identifier);
}

static CFStringRef FormatElement(CFTypeRef element, CFDictionaryRef options) {
    (void)options;
    return DescribeElement(element);
}

static const ElementRuntimeClass elementClass = {
    .version = 0,
    .className = "AXUIElement",
    .equal = EqualElements,
    .hash = HashElement,
    .copyFormattingDesc = FormatElement,
    .copyDebugDesc = DescribeElement,
};

static CFTypeID elementType;
static pthread_once_t elementOnce = PTHREAD_ONCE_INIT;

static void RegisterElementClass(void) {
    elementType = _CFRuntimeRegisterClass((const void *)&elementClass);
}

static Boolean IsElement(AXUIElementRef element) {
    pthread_once(&elementOnce, RegisterElementClass);
    return element != NULL && CFGetTypeID(element) == elementType;
}

AXUIElementRef AXUIElementCreateWithHIObjectAndIdentifier(HIObjectRef inHIObject, UInt64 inIdentifier) {
    if (inHIObject == NULL) return NULL;
    pthread_once(&elementOnce, RegisterElementClass);
    Element *made = (Element *)_CFRuntimeCreateInstance(kCFAllocatorDefault, elementType, sizeof(Element) - sizeof(CFRuntimeBase), NULL);
    if (made == NULL) return NULL;
    made->object = inHIObject;
    made->identifier = inIdentifier;
    return (AXUIElementRef)made;
}

HIObjectRef AXUIElementGetHIObject(AXUIElementRef inUIElement) {
    return IsElement(inUIElement) ? Read(inUIElement)->object : NULL;
}

void AXUIElementGetIdentifier(AXUIElementRef inUIElement, UInt64 *outIdentifier) {
    if (outIdentifier) *outIdentifier = IsElement(inUIElement) ? Read(inUIElement)->identifier : 0;
}

void AXNotificationHIObjectNotify(CFStringRef inNotification, HIObjectRef inHIObject, UInt64 inIdentifier) {
    (void)inNotification; (void)inHIObject; (void)inIdentifier;
}
#endif
