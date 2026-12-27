#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors: dynamic library.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLDynamicLibraryDomain API_AVAILABLE(macos(11.0), ios(14.0));
enum __attribute__((enum_extensibility(open))) MTLDynamicLibraryError : NSUInteger;
typedef enum MTLDynamicLibraryError MTLDynamicLibraryError;

/// What can go wrong with such a library.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLDynamicLibraryError : NSUInteger {
    /// Nothing.
    MTLDynamicLibraryErrorNone = 0,
    /// The file can't be read.
    MTLDynamicLibraryErrorInvalidFile = 1,
    /// It can't be compiled.
    MTLDynamicLibraryErrorCompilationFailure = 2,
    /// Unresolved install name.
    MTLDynamicLibraryErrorUnresolvedInstallName = 3,
    /// Dependency load failure.
    MTLDynamicLibraryErrorDependencyLoadFailure = 4,
    /// This device can't do it.
    MTLDynamicLibraryErrorUnsupported = 5
};

/// Functions that others can use without being compiled together.
API_AVAILABLE(ios(14.0), macos(11.0))
NS_SWIFT_SENDABLE
@protocol MTLDynamicLibrary <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The install name.
@property (readonly) NSString * _Nonnull installName;
/// Writes it to a file.
- (BOOL)serializeToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
