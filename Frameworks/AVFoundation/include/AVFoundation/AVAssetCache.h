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

/// What of an asset is on this machine.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(10.0), visionos(1.0))
@interface AVAssetCache : NSObject
/// Whether it can be played without a network.
@property (readonly, getter=isPlayableOffline, nonatomic) BOOL playableOffline;
/// The options of a group that are there.
- (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// Choices in more than one way.
@interface AVAssetCache(AVAssetCacheCustomMediaSelectionScheme)
/// The settings of a group that are there.
- (nonnull NSDictionary<AVMediaPresentationSelector *,NSArray<AVMediaPresentationSetting *> *> *)mediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The languages of a group that are there.
- (nonnull NSArray<NSString *> *)mediaPresentationLanguagesForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
