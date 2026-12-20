#pragma once
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFData.h>
#include <sys/types.h>

typedef struct CF_BRIDGED_TYPE(id) CGDataProvider *CGDataProviderRef;

/// Reads the next bytes from a provider.
typedef size_t (*CGDataProviderGetBytesCallback)(void * _Nullable info, void *buffer, size_t count);
/// Moves forward in a sequential provider.
typedef off_t (*CGDataProviderSkipForwardCallback)(void * _Nullable info, off_t count);
/// Repositions a sequential provider at its beginning.
typedef void (*CGDataProviderRewindCallback)(void * _Nullable info);
/// Releases callback state.
typedef void (*CGDataProviderReleaseInfoCallback)(void * _Nullable info);

/// Callbacks for sequential data.
struct CGDataProviderSequentialCallbacks {
    unsigned int version;
    CGDataProviderGetBytesCallback _Nullable getBytes;
    CGDataProviderSkipForwardCallback _Nullable skipForward;
    CGDataProviderRewindCallback _Nullable rewind;
    CGDataProviderReleaseInfoCallback _Nullable releaseInfo;
};

typedef struct CGDataProviderSequentialCallbacks CGDataProviderSequentialCallbacks;

/// Borrows a pointer to direct data.
typedef const void * _Nullable (*CGDataProviderGetBytePointerCallback)(void * _Nullable info);
/// Returns a borrowed pointer.
typedef void (*CGDataProviderReleaseBytePointerCallback)(void * _Nullable info, const void *pointer);
/// Reads data starting at an offset.
typedef size_t (*CGDataProviderGetBytesAtPositionCallback)(void * _Nullable info, void *buffer, off_t pos, size_t cnt);

/// Callbacks for directly accessible data.
struct CGDataProviderDirectCallbacks {
    unsigned int version;
    CGDataProviderGetBytePointerCallback _Nullable getBytePointer;
    CGDataProviderReleaseBytePointerCallback _Nullable releaseBytePointer;
    CGDataProviderGetBytesAtPositionCallback _Nullable getBytesAtPosition;
    CGDataProviderReleaseInfoCallback _Nullable releaseInfo;
};

typedef struct CGDataProviderDirectCallbacks CGDataProviderDirectCallbacks;

/// Releases supplied memory.
typedef void (*CGDataProviderReleaseDataCallback)(void * _Nullable info, const void *data, size_t size);

/// The provider's Core Foundation type identifier.
extern CFTypeID CGDataProviderGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));
/// Makes a sequential provider.
extern CGDataProviderRef _Nullable CGDataProviderCreateSequential(void * _Nullable info, const CGDataProviderSequentialCallbacks * _Nullable callbacks) API_AVAILABLE(macos(10.5), ios(2.0));
/// Makes a direct provider.
extern CGDataProviderRef _Nullable CGDataProviderCreateDirect(void * _Nullable info, off_t size, const CGDataProviderDirectCallbacks * _Nullable callbacks) API_AVAILABLE(macos(10.5), ios(2.0));
/// Makes a provider using caller-owned data.
extern CGDataProviderRef _Nullable CGDataProviderCreateWithData(void * _Nullable info, const void * _Nullable data, size_t size, CGDataProviderReleaseDataCallback _Nullable releaseData) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a provider from a Core Foundation data value.
extern CGDataProviderRef _Nullable CGDataProviderCreateWithCFData(CFDataRef _Nullable data) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes a provider from a URL.
extern CGDataProviderRef _Nullable CGDataProviderCreateWithURL(CFURLRef _Nullable url) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a provider reading a file.
extern CGDataProviderRef _Nullable CGDataProviderCreateWithFilename(const char * _Nullable filename) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains the provider.
extern CGDataProviderRef _Nullable CGDataProviderRetain(CGDataProviderRef _Nullable provider) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases the provider.
extern void CGDataProviderRelease(CGDataProviderRef _Nullable provider) API_AVAILABLE(macos(10.0), ios(2.0));
/// Copies all the provider's bytes.
extern CFDataRef _Nullable CGDataProviderCopyData(CGDataProviderRef _Nullable provider) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the callback state.
extern void * _Nullable CGDataProviderGetInfo(CGDataProviderRef _Nullable provider) API_AVAILABLE(macos(10.13), ios(11.0));
