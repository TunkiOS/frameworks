#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCDeviceType : NSObject <NSCopying>
+ (nullable instancetype)deviceTypeWithIdentifier:(nonnull NSString *)identifier;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nullable) NSString *localizedDescription;
@end

@interface GCDeviceType(CommonTypes)
@property (readonly, class) GCDeviceType *spatialAccessoryType API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(ios, macos, tvos);
@end

#ifdef __cplusplus
}
#endif
