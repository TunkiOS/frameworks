#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFData.h>
#include <sys/types.h>

typedef struct CF_BRIDGED_TYPE(id) CGDataProvider *CGDataProviderRef;

/// Reads the next bytes from a provider.
typedef size_t (*CGDataProviderGetBytesCallback)(void * _Nullable info, void * _Nonnull buffer, size_t count);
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
typedef void (*CGDataProviderReleaseBytePointerCallback)(void * _Nullable info, const void * _Nonnull pointer);
/// Reads data starting at an offset.
typedef size_t (*CGDataProviderGetBytesAtPositionCallback)(void * _Nullable info, void * _Nonnull buffer, off_t pos, size_t cnt);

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
typedef void (*CGDataProviderReleaseDataCallback)(void * _Nullable info, const void * _Nonnull data, size_t size);

CF_IMPLICIT_BRIDGING_ENABLED

/// The provider's Core Foundation type identifier.
CG_EXTERN CFTypeID CGDataProviderGetTypeID(void)
    CF_SWIFT_NAME(getter:CGDataProvider.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));
/// Makes a sequential provider.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateSequential(void * _Nullable info, const CGDataProviderSequentialCallbacks * _Nonnull callbacks)
    CF_SWIFT_NAME(CGDataProvider.init(sequentialInfo:callbacks:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Makes a direct provider.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateDirect(void * _Nullable info, off_t size, const CGDataProviderDirectCallbacks * _Nonnull callbacks)
    CF_SWIFT_NAME(CGDataProvider.init(directInfo:size:callbacks:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Makes a provider using caller-owned data.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateWithData(void * _Nullable info, const void * _Nonnull data, size_t size, CGDataProviderReleaseDataCallback _Nonnull releaseData)
    CF_SWIFT_NAME(CGDataProvider.init(dataInfo:data:size:releaseData:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a provider from a Core Foundation data value.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateWithCFData(CFDataRef _Nonnull data)
    CF_SWIFT_NAME(CGDataProvider.init(data:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes a provider from a URL.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateWithURL(CFURLRef _Nonnull url)
    CF_SWIFT_NAME(CGDataProvider.init(url:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a provider reading a file.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderCreateWithFilename(const char * _Nonnull filename)
    CF_SWIFT_NAME(CGDataProvider.init(filename:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains the provider.
CG_EXTERN CGDataProviderRef _Nullable CGDataProviderRetain(CGDataProviderRef _Nullable provider)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases the provider.
CG_EXTERN void CGDataProviderRelease(CGDataProviderRef _Nullable provider)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Copies all the provider's bytes.
CG_EXTERN CFDataRef _Nullable CGDataProviderCopyData(CGDataProviderRef _Nullable provider)
    CF_SWIFT_NAME(getter:CGDataProvider.data(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the callback state.
CG_EXTERN void * _Nullable CGDataProviderGetInfo(CGDataProviderRef _Nullable provider)
    CF_SWIFT_NAME(getter:CGDataProvider.info(self:)) API_AVAILABLE(macos(10.13), ios(11.0));

CF_IMPLICIT_BRIDGING_DISABLED
