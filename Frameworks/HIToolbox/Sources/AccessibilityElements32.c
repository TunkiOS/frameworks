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
#include <stdlib.h>

// The results MacErrors.h names, which isn't among the headers here.
enum { noError = 0, parameterError = -50 };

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

// The parts of data browsers that elements have been made for. An element of a part has, as its identifier, the
// part's place in this list and one more: zero is the browser as a whole. That numbering is ours. A part
// stays listed after its browser is gone, so that an element made for it still compares with its like.
typedef struct {
    ControlRef browser;
    DataBrowserAccessibilityItemInfoV1 part;
} BrowserPart;

static BrowserPart *browserParts;
static UInt64 browserPartCount, browserPartRoom;
static pthread_mutex_t browserPartsLock = PTHREAD_MUTEX_INITIALIZER;

static Boolean SameParts(const DataBrowserAccessibilityItemInfoV1 *first, const DataBrowserAccessibilityItemInfoV1 *second) {
    return first->container == second->container && first->item == second->item && first->columnProperty == second->columnProperty
        && first->propertyPart == second->propertyPart && first->rowIndex == second->rowIndex && first->columnIndex == second->columnIndex;
}

AXUIElementRef AXUIElementCreateWithDataBrowserAndItemInfo(ControlRef inDataBrowser, const DataBrowserAccessibilityItemInfo *inInfo) {
    if (inDataBrowser == NULL || inInfo == NULL || inInfo->version > 1 || !IsValidControlHandle(inDataBrowser)) return NULL;
    // A version 0 description has no row or column.
    DataBrowserAccessibilityItemInfoV1 part = { 0 };
    if (inInfo->version == 1) {
        part = inInfo->u.v1;
    } else {
        part.container = inInfo->u.v0.container;
        part.item = inInfo->u.v0.item;
        part.columnProperty = inInfo->u.v0.columnProperty;
        part.propertyPart = inInfo->u.v0.propertyPart;
    }
    UInt64 identifier = 0;
    pthread_mutex_lock(&browserPartsLock);
    for (UInt64 index = 0; index < browserPartCount && identifier == 0; index++) {
        if (browserParts[index].browser == inDataBrowser && SameParts(&browserParts[index].part, &part)) identifier = index + 1;
    }
    if (identifier == 0) {
        if (browserPartCount == browserPartRoom) {
            UInt64 room = browserPartRoom ? browserPartRoom * 2 : 16;
            BrowserPart *grown = realloc(browserParts, (size_t)room * sizeof(BrowserPart));
            if (grown != NULL) {
                browserParts = grown;
                browserPartRoom = room;
            }
        }
        if (browserPartCount < browserPartRoom) {
            browserParts[browserPartCount].browser = inDataBrowser;
            browserParts[browserPartCount].part = part;
            identifier = ++browserPartCount;
        }
    }
    pthread_mutex_unlock(&browserPartsLock);
    return identifier ? AXUIElementCreateWithHIObjectAndIdentifier((HIObjectRef)inDataBrowser, identifier) : NULL;
}

OSStatus AXUIElementGetDataBrowserItemInfo(AXUIElementRef inElement, ControlRef inDataBrowser, UInt32 inDesiredInfoVersion,
                                           DataBrowserAccessibilityItemInfo *outInfo) {
    if (inDataBrowser == NULL || outInfo == NULL || inDesiredInfoVersion > 1 || !IsElement(inElement)
        || Read(inElement)->object != (HIObjectRef)inDataBrowser) return parameterError;
    UInt64 identifier = Read(inElement)->identifier;
    DataBrowserAccessibilityItemInfoV1 part;
    Boolean found = false;
    pthread_mutex_lock(&browserPartsLock);
    if (identifier != 0 && identifier <= browserPartCount && browserParts[identifier - 1].browser == inDataBrowser) {
        part = browserParts[identifier - 1].part;
        found = true;
    }
    pthread_mutex_unlock(&browserPartsLock);
    // The browser as a whole, or an element of it that no part was made with, is no item.
    if (!found) return errDataBrowserItemNotFound;
    outInfo->version = inDesiredInfoVersion;
    if (inDesiredInfoVersion == 1) {
        outInfo->u.v1 = part;
    } else {
        outInfo->u.v0.container = part.container;
        outInfo->u.v0.item = part.item;
        outInfo->u.v0.columnProperty = part.columnProperty;
        outInfo->u.v0.propertyPart = part.propertyPart;
    }
    return noError;
}

void AXNotificationHIObjectNotify(CFStringRef inNotification, HIObjectRef inHIObject, UInt64 inIdentifier) {
    (void)inNotification; (void)inHIObject; (void)inIdentifier;
}
#endif
