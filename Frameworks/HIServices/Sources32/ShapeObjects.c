// The Core Foundation type of HIServices' shapes on Linux, so that CFRetain
// and CFRelease manage an HIShapeRef. Swift can't spell a runtime class. The
// shape itself is kept by Shapes.swift, by the object's address.
#if !defined(__APPLE__)
#include <pthread.h>
#include <stddef.h>
#include <stdint.h>

// What the portable Core Foundation exports: a type's number, an index and a hash are each a long.
typedef const void *CFTypeRef;
typedef const struct __CFString *CFStringRef;
typedef unsigned long CFTypeID;
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);
extern CFTypeRef _CFRuntimeCreateInstance(const void *allocator, CFTypeID type, long extraBytes, unsigned char *category);

// The runtime's class record, version 0.
typedef struct {
    long version;
    const char *className;
    void (*init)(CFTypeRef);
    CFTypeRef (*copy)(const void *, CFTypeRef);
    void (*finalize)(CFTypeRef);
    unsigned char (*equal)(CFTypeRef, CFTypeRef);
    unsigned long (*hash)(CFTypeRef);
    CFStringRef (*copyFormattingDesc)(CFTypeRef, const void *);
    CFStringRef (*copyDebugDesc)(CFTypeRef);
    void (*reclaim)(CFTypeRef);
    uint32_t (*refcount)(intptr_t, CFTypeRef);
    uintptr_t requiredAlignment;
} RuntimeClass;

// Lets a shape go, and compares two, in Shapes.swift.
extern void HIServicesShapeEnded(CFTypeRef shape);
extern unsigned char HIServicesShapesEqual(CFTypeRef first, CFTypeRef second);

// Equal shapes need equal hashes, and one number serves for all: nothing says how they differ.
static unsigned long hash(CFTypeRef shape) {
    (void)shape;
    return 1;
}

static const RuntimeClass shapeClass = {
    .className = "HIShape",
    .finalize = HIServicesShapeEnded,
    .equal = HIServicesShapesEqual,
    .hash = hash,
};

static CFTypeID shapeType;
static pthread_once_t once = PTHREAD_ONCE_INIT;
static void registerShape(void) { shapeType = _CFRuntimeRegisterClass(&shapeClass); }

/// The type of shapes.
CFTypeID HIShapeGetTypeID(void) {
    pthread_once(&once, registerShape);
    return shapeType;
}

/// An object for a shape, with one reference that the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef HIServicesCreateShapeObject(void) {
    return _CFRuntimeCreateInstance(NULL, HIShapeGetTypeID(), 0, NULL);
}
#endif
