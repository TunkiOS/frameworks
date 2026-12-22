#pragma once
#include <os/availability.h>
#import <Intents/INMediaItemResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddMediaMediaItemUnsupportedReason : NSInteger;
typedef enum INAddMediaMediaItemUnsupportedReason INAddMediaMediaItemUnsupportedReason;

/// Why the media item in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INAddMediaMediaItemUnsupportedReason : NSInteger {
    /// The user has to sign in first.
    INAddMediaMediaItemUnsupportedReasonLoginRequired = 1,
    /// The user has to subscribe first.
    INAddMediaMediaItemUnsupportedReasonSubscriptionRequired,
    /// The app can't play this kind.
    INAddMediaMediaItemUnsupportedReasonUnsupportedMediaType,
    /// The user doesn't want explicit content.
    INAddMediaMediaItemUnsupportedReasonExplicitContentSettings,
    /// The user doesn't want to use mobile data.
    INAddMediaMediaItemUnsupportedReasonCellularDataSettings,
    /// The user may not play it.
    INAddMediaMediaItemUnsupportedReasonRestrictedContent,
    /// The service can't be reached.
    INAddMediaMediaItemUnsupportedReasonServiceUnavailable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos),
    /// It isn't offered in this country.
    INAddMediaMediaItemUnsupportedReasonRegionRestriction API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

/// What an app makes of the media item in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaMediaItemResolutionResult : INMediaItemResolutionResult
/// They are these media items.
+ (nonnull NSArray<INAddMediaMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems;
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INAddMediaMediaItemUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithMediaItemResolutionResult:(nonnull INMediaItemResolutionResult *)mediaItemResolutionResult;
@end

#ifdef __cplusplus
}
#endif
