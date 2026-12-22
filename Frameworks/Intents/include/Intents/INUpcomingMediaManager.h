#pragma once
#include <os/availability.h>
#import <Intents/INPlayMediaIntent.h>
#import <Intents/INMediaItemType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUpcomingMediaPredictionMode : NSInteger;
typedef enum INUpcomingMediaPredictionMode INUpcomingMediaPredictionMode;

/// What can be offered to be played.
enum API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INUpcomingMediaPredictionMode : NSInteger {
    /// As usual.
    INUpcomingMediaPredictionModeDefault = 0,
    /// Only what the app has suggested.
    INUpcomingMediaPredictionModeOnlyPredictSuggestedIntents = 1
};

/// Says what the user may want to play next.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INUpcomingMediaManager : NSObject
/// The one there is.
@property (readonly, atomic, class) INUpcomingMediaManager * _Nonnull sharedManager;
/// Sets what the user may want to play next.
- (void)setSuggestedMediaIntents:(nonnull NSOrderedSet<INPlayMediaIntent *> *)intents;
/// Sets what can be offered of a kind.
- (void)setPredictionMode:(INUpcomingMediaPredictionMode)mode forType:(INMediaItemType)type;
@end

#ifdef __cplusplus
}
#endif
