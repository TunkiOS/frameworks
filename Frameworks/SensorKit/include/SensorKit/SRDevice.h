#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos)
@interface SRDevice : NSObject <NSSecureCoding, NSCopying>
@property (readonly, class) SRDevice * _Nonnull currentDevice;
@property (readonly, copy) NSString * _Nonnull name;
@property (readonly, copy) NSString * _Nonnull model;
@property (readonly, copy) NSString * _Nonnull systemName;
@property (readonly, copy) NSString * _Nonnull systemVersion;
@property (readonly, copy) NSString *productType API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
