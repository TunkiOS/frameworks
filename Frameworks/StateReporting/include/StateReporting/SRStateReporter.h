#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) __attribute__((swift_private))
@interface SRStateReporter : NSObject
@property (readonly, nonatomic, strong, nonnull) NSString *domain;
- (void)reportTransitionToStateLabel:(nullable NSString *)stateLabel stableMetadata:(nullable NSDictionary<NSString *,NSObject *> *)stableMetadata volatileMetadata:(nullable NSDictionary<NSString *,NSObject *> *)volatileMetadata;
- (void)reportVolatileMetadataUpdate:(nullable NSDictionary<NSString *,NSObject *> *)updatedMetadata;
+ (nonnull instancetype)reporterForDomain:(nonnull NSString *)domain;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
