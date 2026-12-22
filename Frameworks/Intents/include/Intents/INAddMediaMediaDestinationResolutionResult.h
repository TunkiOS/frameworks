#pragma once
#include <os/availability.h>
#import <Intents/INMediaDestinationResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddMediaMediaDestinationUnsupportedReason : NSInteger;
typedef enum INAddMediaMediaDestinationUnsupportedReason INAddMediaMediaDestinationUnsupportedReason;

/// Why the media destination in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INAddMediaMediaDestinationUnsupportedReason : NSInteger {
    /// Playlist name not found.
    INAddMediaMediaDestinationUnsupportedReasonPlaylistNameNotFound = 1,
    /// Playlist not editable.
    INAddMediaMediaDestinationUnsupportedReasonPlaylistNotEditable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

/// What an app makes of the media destination in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaMediaDestinationResolutionResult : INMediaDestinationResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INAddMediaMediaDestinationUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithMediaDestinationResolutionResult:(nonnull INMediaDestinationResolutionResult *)mediaDestinationResolutionResult;
@end

#ifdef __cplusplus
}
#endif
