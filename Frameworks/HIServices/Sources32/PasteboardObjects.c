// The Core Foundation type of HIServices' pasteboards on Linux, so that
// CFRetain and CFRelease manage a PasteboardRef. The pasteboard itself is
// kept by Pasteboards.swift, by the object's address.
#if !defined(__APPLE__)
#include <pthread.h>
#include <stddef.h>
#include <stdint.h>

// What the portable Core Foundation exports: a type's number is a long.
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

// Lets a pasteboard's reference go, in Pasteboards.swift.
extern void HIServicesPasteboardEnded(CFTypeRef pasteboard);

static const RuntimeClass pasteboardClass = {
    .className = "Pasteboard",
    .finalize = HIServicesPasteboardEnded,
};

static CFTypeID pasteboardType;
static pthread_once_t once = PTHREAD_ONCE_INIT;
static void registerPasteboard(void) { pasteboardType = _CFRuntimeRegisterClass(&pasteboardClass); }

/// The type of pasteboards.
CFTypeID PasteboardGetTypeID(void) {
    pthread_once(&once, registerPasteboard);
    return pasteboardType;
}

/// An object for a pasteboard's reference, with one reference that the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef HIServicesCreatePasteboardObject(void) {
    return _CFRuntimeCreateInstance(NULL, PasteboardGetTypeID(), 0, NULL);
}
#endif
