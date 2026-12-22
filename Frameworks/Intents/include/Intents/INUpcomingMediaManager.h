#pragma once
#include <os/availability.h>
#import <Intents/INPlayMediaIntent.h>
#import <Intents/INMediaItemType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUpcomingMediaPredictionMode : NSInteger;
typedef enum INUpcomingMediaPredictionMode INUpcomingMediaPredictionMode;

enum API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INUpcomingMediaPredictionMode : NSInteger {
    INUpcomingMediaPredictionModeDefault = 0,
    INUpcomingMediaPredictionModeOnlyPredictSuggestedIntents = 1
};

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INUpcomingMediaManager : NSObject
@property (readonly, atomic, class) INUpcomingMediaManager * _Nonnull sharedManager;
- (void)setSuggestedMediaIntents:(nonnull NSOrderedSet<INPlayMediaIntent *> *)intents;
- (void)setPredictionMode:(INUpcomingMediaPredictionMode)mode forType:(INMediaItemType)type;
@end

#ifdef __cplusplus
}
#endif
