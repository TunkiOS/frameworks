// The Core Foundation objects of the 32-bit CarbonCore: the types of an
// FSFileOperationRef and an FSFileSecurityRef, so that CFRetain and CFRelease
// manage them, and the keys of an operation's status dictionary. Swift can't spell a runtime class, nor export a
// constant.
#if !defined(__APPLE__) && !defined(__LP64__)
#include "ClassicTypes.h"
#include <pthread.h>
#include <stddef.h>

// What the portable Core Foundation exports, with the widths of this library's processors.
typedef const void *CFTypeRef;
typedef const struct __CFString *CFStringRef;
typedef uint32_t CFTypeID;
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);
extern CFTypeRef _CFRuntimeCreateInstance(const void *allocator, CFTypeID type, int32_t extraBytes, unsigned char *category);
extern CFStringRef CFStringCreateWithCString(const void *allocator, const char *text, uint32_t encoding);

// The runtime's class record, version 0.
typedef struct {
    int32_t version;
    const char *className;
    void (*init)(CFTypeRef);
    CFTypeRef (*copy)(const void *, CFTypeRef);
    void (*finalize)(CFTypeRef);
    Boolean (*equal)(CFTypeRef, CFTypeRef);
    uint32_t (*hash)(CFTypeRef);
    CFStringRef (*copyFormattingDesc)(CFTypeRef, const void *);
    CFStringRef (*copyDebugDesc)(CFTypeRef);
    void (*reclaim)(CFTypeRef);
    uint32_t (*refcount)(intptr_t, CFTypeRef);
    uintptr_t requiredAlignment;
} RuntimeClass;

// Lets the operation go that an object stands for, in FileOperations.swift.
extern void CarbonCoreFileOperationEnded(const void *operation);

static CFStringRef text(const char *characters) {
    enum { ascii = 0x0600 };
    return CFStringCreateWithCString(NULL, characters, ascii);
}

static CFStringRef describe(CFTypeRef operation) {
    (void)operation;
    return text("FSFileOperation");
}

static const RuntimeClass operationClass = {
    .version = 0,
    .className = "FSFileOperation",
    .finalize = CarbonCoreFileOperationEnded,
    .copyDebugDesc = describe,
};

static CFTypeID operationType;
static pthread_once_t operationOnce = PTHREAD_ONCE_INIT;
static void registerOperation(void) { operationType = _CFRuntimeRegisterClass(&operationClass); }

/// The type of file operations.
CFTypeID FSFileOperationGetTypeID(void) {
    pthread_once(&operationOnce, registerOperation);
    return operationType;
}

/// An object for a file operation, with one reference that the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef CarbonCoreCreateFileOperation(const void *allocator) {
    return _CFRuntimeCreateInstance(allocator, FSFileOperationGetTypeID(), 0, NULL);
}

// Forgets what an object stands for, in FileSecurity.swift.
extern void CarbonCoreFileSecurityEnded(const void *security);

static CFStringRef describeSecurity(CFTypeRef security) {
    (void)security;
    return text("FSFileSecurity");
}

static const RuntimeClass securityClass = {
    .version = 0,
    .className = "FSFileSecurity",
    .finalize = CarbonCoreFileSecurityEnded,
    .copyDebugDesc = describeSecurity,
};

static CFTypeID securityType;
static pthread_once_t securityOnce = PTHREAD_ONCE_INIT;
static void registerSecurity(void) { securityType = _CFRuntimeRegisterClass(&securityClass); }

/// The type of file security objects.
CFTypeID FSFileSecurityGetTypeID(void) {
    pthread_once(&securityOnce, registerSecurity);
    return securityType;
}

/// An object for a file's security, with one reference that the caller owns.
__attribute__((visibility("hidden")))
CFTypeRef CarbonCoreCreateFileSecurity(const void *allocator) {
    return _CFRuntimeCreateInstance(allocator, FSFileSecurityGetTypeID(), 0, NULL);
}

/// The keys of the status dictionary.
CFStringRef kFSOperationTotalBytesKey;
CFStringRef kFSOperationBytesCompleteKey;
CFStringRef kFSOperationBytesRemainingKey;
CFStringRef kFSOperationTotalObjectsKey;
CFStringRef kFSOperationObjectsCompleteKey;
CFStringRef kFSOperationObjectsRemainingKey;
CFStringRef kFSOperationTotalUserVisibleObjectsKey;
CFStringRef kFSOperationUserVisibleObjectsCompleteKey;
CFStringRef kFSOperationUserVisibleObjectsRemainingKey;
CFStringRef kFSOperationThroughputKey;

// Made as the library is loaded: on PowerPC a constant string of the compiler's can't be looked up in a dictionary.
__attribute__((constructor)) static void makeKeys(void) {
    kFSOperationTotalBytesKey = text("kFSOperationTotalBytesKey");
    kFSOperationBytesCompleteKey = text("kFSOperationBytesDoneKey");
    kFSOperationBytesRemainingKey = text("kFSOperationBytesRemainingKey");
    kFSOperationTotalObjectsKey = text("kFSOperationTotalObjectsKey");
    kFSOperationObjectsCompleteKey = text("kFSOperationObjectsDoneKey");
    kFSOperationObjectsRemainingKey = text("kFSOperationObjectsRemainingKey");
    kFSOperationTotalUserVisibleObjectsKey = text("kFSOperationTotalUserVisibleObjectsKey");
    kFSOperationUserVisibleObjectsCompleteKey = text("kFSOperationUserVisibleObjectsDoneKey");
    kFSOperationUserVisibleObjectsRemainingKey = text("kFSOperationUserVisibleObjectsRemainingKey");
    kFSOperationThroughputKey = text("kFSOperationThroughput");
}
#endif
