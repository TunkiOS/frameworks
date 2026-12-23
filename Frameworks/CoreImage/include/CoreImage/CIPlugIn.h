#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <CoreImage/CIPlugInInterface.h>
#include <CoreImage/CoreImageDefines.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Loads filters from bundles.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIPlugIn : NSObject {
@protected
    void *_priv[8];
}
/// Loads the bundles in the usual folders.
+ (void)loadAllPlugIns API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// Loads those without code of their own, of which nothing is read.
+ (void)loadNonExecutablePlugIns;
/// Loads one bundle.
+ (void)loadPlugIn:(NSURL *)url allowNonExecutable:(BOOL)allowNonExecutable API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
/// Loads one bundle, if its code may run.
+ (void)loadPlugIn:(NSURL *)url allowExecutableCode:(BOOL)allowExecutableCode API_DEPRECATED("No longer supported.", macos(10.7, 10.15));
/// Loads one bundle without code of its own, of which nothing is read.
+ (void)loadNonExecutablePlugIn:(NSURL *)url API_AVAILABLE(macos(10.15));
@end

#endif

#ifdef __cplusplus
}
#endif
