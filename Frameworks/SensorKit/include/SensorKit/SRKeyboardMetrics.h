#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRKeyboardMetrics : NSObject
@property (readonly) NSTimeInterval duration;
@property (readonly, copy) NSString * _Nonnull keyboardIdentifier;
@property (readonly, copy) NSString * _Nonnull version;
@property (readonly) NSMeasurement<NSUnitLength *> * _Nonnull width;
@property (readonly) NSMeasurement<NSUnitLength *> * _Nonnull height;
@property (readonly, copy) NSArray<NSString *> *inputModes API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, copy) NSArray<NSString *> *sessionIdentifiers API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface SRKeyboardMetrics(ScalarMetrics)
@property (readonly) NSInteger totalWords;
@property (readonly) NSInteger totalAlteredWords;
@property (readonly) NSInteger totalTaps;
@property (readonly) NSInteger totalDrags;
@property (readonly) NSInteger totalDeletes;
@property (readonly) NSInteger totalEmojis;
@property (readonly) NSInteger totalPaths;
@property (readonly) NSTimeInterval totalPathTime;
@property (readonly) NSMeasurement<NSUnitLength *> * _Nonnull totalPathLength;
@property (readonly) NSInteger totalAutoCorrections;
@property (readonly) NSInteger totalSpaceCorrections;
@property (readonly) NSInteger totalRetroCorrections;
@property (readonly) NSInteger totalTranspositionCorrections;
@property (readonly) NSInteger totalInsertKeyCorrections;
@property (readonly) NSInteger totalSkipTouchCorrections;
@property (readonly) NSInteger totalNearKeyCorrections;
@property (readonly) NSInteger totalSubstitutionCorrections;
@property (readonly) NSInteger totalHitTestCorrections;
@property (readonly) NSTimeInterval totalTypingDuration;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRKeyboardProbabilityMetric<UnitType : __kindof NSUnit *> : NSObject
@property (readonly, copy) NSArray<NSMeasurement<UnitType> *> * _Nonnull distributionSampleValues;
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface SRKeyboardMetrics(ProbabilityMetrics)
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull upErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull downErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull spaceUpErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull spaceDownErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull deleteUpErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull deleteDownErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull shortWordCharKeyUpErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitLength *> * _Nonnull shortWordCharKeyDownErrorDistance;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull touchDownUp;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceTouchDownUp;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteTouchDownUp;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull shortWordCharKeyTouchDownUp;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull touchDownDown;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> *touchUpDown API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull charKeyToPrediction;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull shortWordCharKeyToCharKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull charKeyToAnyTapKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull anyTapToCharKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToCharKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull charKeyToSpaceKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToDeleteKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToSpaceKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToSpaceKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToShiftKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToPlaneChangeKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToPredictionKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToCharKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull charKeyToDelete;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToDelete;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToShiftKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToPlaneChangeKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull anyTapToPlaneChangeKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull planeChangeToAnyTap;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull charKeyToPlaneChangeKey;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull planeChangeKeyToCharKey;
@property (readonly, strong) NSArray<NSNumber *> * _Nonnull pathErrorDistanceRatio;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull deleteToPath;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull pathToDelete;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull spaceToPath;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull pathToSpace;
@property (readonly, strong) SRKeyboardProbabilityMetric<NSUnitDuration *> * _Nonnull pathToPath;
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface SRKeyboardMetrics(PositionalMetrics)
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitLength *> *> * _Nonnull longWordUpErrorDistance;
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitLength *> *> * _Nonnull longWordDownErrorDistance;
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitDuration *> *> * _Nonnull longWordTouchDownUp;
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitDuration *> *> * _Nonnull longWordTouchDownDown;
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitDuration *> *> *longWordTouchUpDown API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, strong) NSArray<SRKeyboardProbabilityMetric<NSUnitDuration *> *> * _Nonnull deleteToDeletes;
@end

API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface SRKeyboardMetrics(SpeedMetrics)
@property (readonly) NSInteger totalPauses;
@property (readonly) NSInteger totalPathPauses;
@property (readonly) double typingSpeed;
@property (readonly) double pathTypingSpeed;
@property (readonly) NSInteger totalTypingEpisodes;
@end

enum __attribute__((enum_extensibility(open))) SRKeyboardMetricsSentimentCategory : NSInteger;
typedef enum SRKeyboardMetricsSentimentCategory SRKeyboardMetricsSentimentCategory;

enum API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRKeyboardMetricsSentimentCategory : NSInteger {
    SRKeyboardMetricsSentimentCategoryAbsolutist,
    SRKeyboardMetricsSentimentCategoryDown,
    SRKeyboardMetricsSentimentCategoryDeath,
    SRKeyboardMetricsSentimentCategoryAnxiety,
    SRKeyboardMetricsSentimentCategoryAnger,
    SRKeyboardMetricsSentimentCategoryHealth,
    SRKeyboardMetricsSentimentCategoryPositive,
    SRKeyboardMetricsSentimentCategorySad,
    SRKeyboardMetricsSentimentCategoryLowEnergy,
    SRKeyboardMetricsSentimentCategoryConfused
};

API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface SRKeyboardMetrics(SentimentCounts)
- (NSInteger)wordCountForSentimentCategory:(SRKeyboardMetricsSentimentCategory)category;
- (NSInteger)emojiCountForSentimentCategory:(SRKeyboardMetricsSentimentCategory)category;
@end

#ifdef __cplusplus
}
#endif
