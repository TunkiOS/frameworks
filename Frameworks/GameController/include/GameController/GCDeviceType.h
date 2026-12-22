#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A kind of device.
API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCDeviceType : NSObject <NSCopying>
/// The kind with an identifier, or nil.
+ (nullable instancetype)deviceTypeWithIdentifier:(nonnull NSString *)identifier;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Its name for people.
@property (readonly, nullable) NSString *localizedDescription;
@end

/// Kinds that are known.
@interface GCDeviceType(CommonTypes)
/// An accessory whose place in space is known.
@property (readonly, class) GCDeviceType *spatialAccessoryType API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(ios, macos, tvos);
@end

#ifdef __cplusplus
}
#endif
