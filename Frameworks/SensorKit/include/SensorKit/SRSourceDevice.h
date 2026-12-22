#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos)
@interface SRSourceDevice : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull localIdentifier;
@property (readonly, copy, nonatomic, nullable) NSString *manufacturer;
@property (readonly, copy, nonatomic, nullable) NSString *model;
@property (readonly, copy, nonatomic, nullable) NSString *hardwareVersion;
@property (readonly, copy, nonatomic, nullable) NSString *firmwareVersion;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
