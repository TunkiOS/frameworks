#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVMediaSelectionGroup.h>

@class AVMediaSelectionInternal;
@class AVMutableMediaSelectionInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Which choices were made for an asset.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMediaSelection : NSObject <NSCopying, NSMutableCopying> {
@private
    AVMediaSelectionInternal *_mediaSelection;
}
/// The asset it belongs to.
@property (readonly, nonatomic, weak) AVAsset * _Nullable asset;
/// The choice in a group, or nil for none.
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
/// Whether the player may choose in a group itself.
- (BOOL)mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
@end

/// One that can be changed.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMutableMediaSelection : AVMediaSelection
/// Makes a choice in a group. Nil is none, if the group allows it.
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
@end

#ifdef __cplusplus
}
#endif
