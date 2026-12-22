#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCCompositionAttributeNameKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeDescriptionKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeCopyrightKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeBuiltInKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeIsTimeDependentKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeHasConsumersKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionAttributeCategoryKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionCategoryDistortion API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionCategoryStylize API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionCategoryUtility API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputImageKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputSourceImageKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputDestinationImageKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputRSSFeedURLKey API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern NSString *const QCCompositionInputRSSArticleDurationKey API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern NSString *const QCCompositionInputPreviewModeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputXKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputYKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputScreenImageKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputAudioPeakKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputAudioSpectrumKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputTrackPositionKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputTrackInfoKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputTrackSignalKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputPrimaryColorKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputSecondaryColorKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionInputPaceKey;
extern NSString *const QCCompositionOutputImageKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionOutputWebPageURLKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionProtocolGraphicAnimation API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionProtocolGraphicTransition API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionProtocolImageFilter API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionProtocolScreenSaver API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCCompositionProtocolRSSVisualizer API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern NSString *const QCCompositionProtocolMusicVisualizer API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCComposition : NSObject <NSCopying> {
@private
    NSArray *_protocols;
    NSDictionary *_attributes;
    NSArray *_inputKeys;
    NSArray *_outputKeys;
    id _backing;
    NSString *_identifier;
    NSTimeInterval _timestamp;
    BOOL _stateOK;
}
+ (QCComposition *)compositionWithFile:(NSString *)path;
+ (QCComposition *)compositionWithData:(NSData *)data;
- (NSArray *)protocols;
- (NSDictionary *)attributes;
- (NSArray *)inputKeys;
- (NSArray *)outputKeys;
@end

#ifdef __cplusplus
}
#endif
