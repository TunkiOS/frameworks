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

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMediaSelection : NSObject <NSCopying, NSMutableCopying> {
@private
    AVMediaSelectionInternal *_mediaSelection;
}
@property (readonly, nonatomic, weak) AVAsset * _Nullable asset;
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
- (BOOL)mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMutableMediaSelection : AVMediaSelection
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup;
@end

#ifdef __cplusplus
}
#endif
