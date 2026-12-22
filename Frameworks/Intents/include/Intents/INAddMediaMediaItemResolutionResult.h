#pragma once
#include <os/availability.h>
#import <Intents/INMediaItemResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddMediaMediaItemUnsupportedReason : NSInteger;
typedef enum INAddMediaMediaItemUnsupportedReason INAddMediaMediaItemUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INAddMediaMediaItemUnsupportedReason : NSInteger {
    INAddMediaMediaItemUnsupportedReasonLoginRequired = 1,
    INAddMediaMediaItemUnsupportedReasonSubscriptionRequired,
    INAddMediaMediaItemUnsupportedReasonUnsupportedMediaType,
    INAddMediaMediaItemUnsupportedReasonExplicitContentSettings,
    INAddMediaMediaItemUnsupportedReasonCellularDataSettings,
    INAddMediaMediaItemUnsupportedReasonRestrictedContent,
    INAddMediaMediaItemUnsupportedReasonServiceUnavailable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos),
    INAddMediaMediaItemUnsupportedReasonRegionRestriction API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaMediaItemResolutionResult : INMediaItemResolutionResult
+ (nonnull NSArray<INAddMediaMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems;
+ (nonnull instancetype)unsupportedForReason:(INAddMediaMediaItemUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithMediaItemResolutionResult:(nonnull INMediaItemResolutionResult *)mediaItemResolutionResult;
@end

#ifdef __cplusplus
}
#endif
