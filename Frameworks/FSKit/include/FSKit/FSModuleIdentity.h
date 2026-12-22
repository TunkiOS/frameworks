#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSModuleIdentity : NSObject
@property (readonly) NSString * _Nonnull bundleIdentifier API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly) NSURL * _Nonnull url API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
