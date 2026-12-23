#pragma once
#include <os/availability.h>
#import <Intents/INMediaItemResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlayMediaMediaItemUnsupportedReason : NSInteger;
typedef enum INPlayMediaMediaItemUnsupportedReason INPlayMediaMediaItemUnsupportedReason;

/// Why the media item in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlayMediaMediaItemUnsupportedReason : NSInteger {
    /// The user has to sign in first.
    INPlayMediaMediaItemUnsupportedReasonLoginRequired = 1,
    /// The user has to subscribe first.
    INPlayMediaMediaItemUnsupportedReasonSubscriptionRequired,
    /// The app can't play this kind.
    INPlayMediaMediaItemUnsupportedReasonUnsupportedMediaType,
    /// The user doesn't want explicit content.
    INPlayMediaMediaItemUnsupportedReasonExplicitContentSettings,
    /// The user doesn't want to use mobile data.
    INPlayMediaMediaItemUnsupportedReasonCellularDataSettings,
    /// The user may not play it.
    INPlayMediaMediaItemUnsupportedReasonRestrictedContent,
    /// The service can't be reached.
    INPlayMediaMediaItemUnsupportedReasonServiceUnavailable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos),
    /// It isn't offered in this country.
    INPlayMediaMediaItemUnsupportedReasonRegionRestriction API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

/// What an app makes of the media item in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaMediaItemResolutionResult : INMediaItemResolutionResult
/// They are these media items.
+ (nonnull NSArray<INPlayMediaMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems;
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INPlayMediaMediaItemUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithMediaItemResolutionResult:(nonnull INMediaItemResolutionResult *)mediaItemResolutionResult;
@end

#ifdef __cplusplus
}
#endif
