#pragma once
#include <os/availability.h>
#import <Intents/INMediaItemResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForMediaMediaItemUnsupportedReason : NSInteger;
typedef enum INSearchForMediaMediaItemUnsupportedReason INSearchForMediaMediaItemUnsupportedReason;

/// Why the media item in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INSearchForMediaMediaItemUnsupportedReason : NSInteger {
    /// The user has to sign in first.
    INSearchForMediaMediaItemUnsupportedReasonLoginRequired = 1,
    /// The user has to subscribe first.
    INSearchForMediaMediaItemUnsupportedReasonSubscriptionRequired,
    /// The app can't play this kind.
    INSearchForMediaMediaItemUnsupportedReasonUnsupportedMediaType,
    /// The user doesn't want explicit content.
    INSearchForMediaMediaItemUnsupportedReasonExplicitContentSettings,
    /// The user doesn't want to use mobile data.
    INSearchForMediaMediaItemUnsupportedReasonCellularDataSettings,
    /// The user may not play it.
    INSearchForMediaMediaItemUnsupportedReasonRestrictedContent,
    /// The service can't be reached.
    INSearchForMediaMediaItemUnsupportedReasonServiceUnavailable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos),
    /// It isn't offered in this country.
    INSearchForMediaMediaItemUnsupportedReasonRegionRestriction API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

/// What an app makes of the media item in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INSearchForMediaMediaItemResolutionResult : INMediaItemResolutionResult
/// They are these media items.
+ (nonnull NSArray<INSearchForMediaMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems;
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSearchForMediaMediaItemUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithMediaItemResolutionResult:(nonnull INMediaItemResolutionResult *)mediaItemResolutionResult;
@end

#ifdef __cplusplus
}
#endif
