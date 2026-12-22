#pragma once
#include <os/availability.h>
#import <Intents/INMediaItemResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUpdateMediaAffinityMediaItemUnsupportedReason : NSInteger;
typedef enum INUpdateMediaAffinityMediaItemUnsupportedReason INUpdateMediaAffinityMediaItemUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INUpdateMediaAffinityMediaItemUnsupportedReason : NSInteger {
    INUpdateMediaAffinityMediaItemUnsupportedReasonLoginRequired = 1,
    INUpdateMediaAffinityMediaItemUnsupportedReasonSubscriptionRequired,
    INUpdateMediaAffinityMediaItemUnsupportedReasonUnsupportedMediaType,
    INUpdateMediaAffinityMediaItemUnsupportedReasonExplicitContentSettings,
    INUpdateMediaAffinityMediaItemUnsupportedReasonCellularDataSettings,
    INUpdateMediaAffinityMediaItemUnsupportedReasonRestrictedContent,
    INUpdateMediaAffinityMediaItemUnsupportedReasonServiceUnavailable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos),
    INUpdateMediaAffinityMediaItemUnsupportedReasonRegionRestriction API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUpdateMediaAffinityMediaItemResolutionResult : INMediaItemResolutionResult
+ (nonnull NSArray<INUpdateMediaAffinityMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems;
+ (nonnull instancetype)unsupportedForReason:(INUpdateMediaAffinityMediaItemUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithMediaItemResolutionResult:(nonnull INMediaItemResolutionResult *)mediaItemResolutionResult;
@end

#ifdef __cplusplus
}
#endif
