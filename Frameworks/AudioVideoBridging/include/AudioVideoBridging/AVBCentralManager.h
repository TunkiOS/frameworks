#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVBInterface;

#ifdef __cplusplus
extern "C" {
#endif

extern const uint64_t AVBNullEUI64;

API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos)
@interface AVBCentralManager : NSObject
- (void)startControllerMatching;
- (void)didAddInterface:(nonnull AVBInterface *)interface;
- (void)didRemoveInterface:(nonnull AVBInterface *)interface;
- (BOOL)streamingEnabledInterfacesOnly;
+ (uint64_t)nextAvailableDynamicEntityID;
+ (void)releaseDynamicEntityID:(uint64_t)entityID;
+ (uint64_t)nextAvailableDynamicEntityModelID;
+ (void)releaseDynamicEntityModelID:(uint64_t)entityModelID;
@end

#ifdef __cplusplus
}
#endif
