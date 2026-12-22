#pragma once
#include <os/availability.h>
#import <Intents/INMediaDestinationResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddMediaMediaDestinationUnsupportedReason : NSInteger;
typedef enum INAddMediaMediaDestinationUnsupportedReason INAddMediaMediaDestinationUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INAddMediaMediaDestinationUnsupportedReason : NSInteger {
    INAddMediaMediaDestinationUnsupportedReasonPlaylistNameNotFound = 1,
    INAddMediaMediaDestinationUnsupportedReasonPlaylistNotEditable API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos)
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaMediaDestinationResolutionResult : INMediaDestinationResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INAddMediaMediaDestinationUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithMediaDestinationResolutionResult:(nonnull INMediaDestinationResolutionResult *)mediaDestinationResolutionResult;
@end

#ifdef __cplusplus
}
#endif
