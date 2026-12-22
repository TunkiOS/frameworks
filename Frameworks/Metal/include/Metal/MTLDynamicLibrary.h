#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLDynamicLibraryDomain API_AVAILABLE(macos(11.0), ios(14.0));
enum __attribute__((enum_extensibility(open))) MTLDynamicLibraryError : NSUInteger;
typedef enum MTLDynamicLibraryError MTLDynamicLibraryError;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLDynamicLibraryError : NSUInteger {
    MTLDynamicLibraryErrorNone = 0,
    MTLDynamicLibraryErrorInvalidFile = 1,
    MTLDynamicLibraryErrorCompilationFailure = 2,
    MTLDynamicLibraryErrorUnresolvedInstallName = 3,
    MTLDynamicLibraryErrorDependencyLoadFailure = 4,
    MTLDynamicLibraryErrorUnsupported = 5
};

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLDynamicLibrary <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) NSString * _Nonnull installName;
- (BOOL)serializeToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
