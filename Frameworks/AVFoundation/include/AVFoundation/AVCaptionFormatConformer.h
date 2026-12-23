#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaption.h>
#import <AVFoundation/AVCaptionSettings.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionFormatConformer : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)captionFormatConformerWithConversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings;
- (nonnull instancetype)initWithConversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings __attribute__((objc_designated_initializer));
@property (nonatomic) BOOL conformsCaptionsToTimeRange;
- (nullable AVCaption *)conformedCaptionForCaption:(nonnull AVCaption *)caption error:(NSError * _Nullable * _Nullable)outError;
@end

#ifdef __cplusplus
}
#endif
