// An HIObjectRef is a Core Foundation instance of its own registered type, so
// CFRetain and CFRelease manage it and the last release destroys the object.
// The instance carries no extra bytes: the Swift side keeps the object's
// model by the instance's address. This file only registers the type and
// makes instances, since Swift cannot spell the runtime class record.
#include <HIToolbox/HIToolbox.h>
#include <pthread.h>
#include <stdint.h>

#if defined(__APPLE__)
// Apple's SDK has no header for the runtime's class registration; the
// portable Core Foundation declares it in the headers included above.
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);
extern CFTypeRef _CFRuntimeCreateInstance(CFAllocatorRef allocator, CFTypeID type,
                                         CFIndex extraBytes, unsigned char *category);
#endif

typedef void (*HIToolboxObjectFinalizer)(const void *object);

// Core Foundation's runtime class record, version 0, as both Apple's and the
// portable Core Foundation lay it out.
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
} HIToolboxRuntimeClass;

static HIToolboxObjectFinalizer objectFinalizer;
static CFTypeID objectType;
static pthread_once_t objectOnce = PTHREAD_ONCE_INIT;

static void finalizeObject(CFTypeRef object) {
    if (objectFinalizer) objectFinalizer(object);
}

static CFStringRef describeObject(CFTypeRef object) {
    return CFStringCreateWithFormat(kCFAllocatorDefault, NULL, CFSTR("HIObjectRef %p"), object);
}

static CFStringRef formatObject(CFTypeRef object, CFDictionaryRef options) {
    (void)options;
    return describeObject(object);
}

static const HIToolboxRuntimeClass objectClass = {
    .version = 0,
    .className = "HIObject",
    .finalize = finalizeObject,
    .copyFormattingDesc = formatObject,
    .copyDebugDesc = describeObject,
};

static void registerObjectClass(void) {
    objectType = _CFRuntimeRegisterClass((const void *)&objectClass);
}

/// Sets the function the last release of an object calls, before its memory goes.
__attribute__((visibility("hidden")))
void HIToolboxSetObjectFinalizer(HIToolboxObjectFinalizer finalizer) {
    objectFinalizer = finalizer;
}

/// The Core Foundation type of every HIObjectRef.
__attribute__((visibility("hidden")))
CFTypeID HIToolboxObjectTypeID(void) {
    pthread_once(&objectOnce, registerObjectClass);
    return objectType;
}

/// A new instance with one reference, which the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef HIToolboxCreateObjectInstance(void) {
    return _CFRuntimeCreateInstance(kCFAllocatorDefault, HIToolboxObjectTypeID(), 0, NULL);
}
