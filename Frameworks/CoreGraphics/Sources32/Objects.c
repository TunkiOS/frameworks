// The Core Foundation types of Core Graphics' objects on Linux, so that
// CFRetain, CFRelease and CFGetTypeID work on a CGPathRef or a CGContextRef.
// Swift can't spell a runtime class. What an object stands for is kept by
// Objects.swift, by its address.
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

// Lets what an object stands for go, in Objects.swift.
extern void CoreGraphicsObjectEnded(CFTypeRef object);

// What compares paths and colors, in Silica's library.
extern _Bool CGPathEqualToPath(CFTypeRef first, CFTypeRef second);
extern _Bool CGColorEqualToColor(CFTypeRef first, CFTypeRef second);

// CFEqual finds paths and colors equal by what they are, as observed on macOS 27.0.1 (Tests/Load32.c). Equal objects
// need equal hashes, and one number serves for all: nothing says how they differ.
static unsigned char pathsEqual(CFTypeRef first, CFTypeRef second) { return CGPathEqualToPath(first, second); }
static unsigned char colorsEqual(CFTypeRef first, CFTypeRef second) { return CGColorEqualToColor(first, second); }
static unsigned long oneHash(CFTypeRef object) {
    (void)object;
    return 1;
}

// In the order of the kinds of Silica's objects, whose type identifiers follow one another.
static const char *const names[] = {
    "CGPath", "CGColorSpace", "CGColor", "CGGradient", "CGImage", "CGContext",
    "CGDataProvider", "CGFont", "CGLayer", "CGPattern", "CGFunction", "CGShading",
};
enum { path, color = 2, kinds = sizeof names / sizeof *names };

static RuntimeClass classes[kinds];
static CFTypeID firstType;
static pthread_once_t once = PTHREAD_ONCE_INIT;

static void registerClasses(void) {
    for (int kind = 0; kind < kinds; kind++) {
        classes[kind] = (RuntimeClass) { .className = names[kind], .finalize = CoreGraphicsObjectEnded };
        if (kind == path || kind == color) {
            classes[kind].equal = kind == path ? pathsEqual : colorsEqual;
            classes[kind].hash = oneHash;
        }
        CFTypeID type = _CFRuntimeRegisterClass(&classes[kind]);
        if (kind == path) firstType = type;
    }
}

/// The type of paths, which those of the other kinds follow.
__attribute__((visibility("hidden")))
CFTypeID CoreGraphicsFirstType(void) {
    pthread_once(&once, registerClasses);
    return firstType;
}

/// An object of a kind, with one reference that the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef CoreGraphicsCreateObject(uint32_t kind) {
    return _CFRuntimeCreateInstance(NULL, CoreGraphicsFirstType() + kind, 0, NULL);
}

// Puts Core Foundation's objects behind Silica's references, in Objects.swift, before any is made.
extern void CoreGraphicsConnect(void);
__attribute__((constructor)) static void connectObjects(void) { CoreGraphicsConnect(); }
#endif
