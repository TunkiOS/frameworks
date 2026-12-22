#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVMediaSelectionGroup;
@class AVMediaSelectionOption;
@class AVMediaPresentationSelector;
@class AVMediaPresentationSetting;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(10.0), visionos(1.0))
@interface AVAssetCache : NSObject
@property (readonly, getter=isPlayableOffline, nonatomic) BOOL playableOffline;
- (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

@interface AVAssetCache(AVAssetCacheCustomMediaSelectionScheme)
- (nonnull NSDictionary<AVMediaPresentationSelector *,NSArray<AVMediaPresentationSetting *> *> *)mediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (nonnull NSArray<NSString *> *)mediaPresentationLanguagesForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
