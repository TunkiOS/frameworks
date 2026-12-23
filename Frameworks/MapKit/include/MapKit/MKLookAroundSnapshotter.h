#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MKLookAroundScene;
@class MKLookAroundSnapshot;
@class MKLookAroundSnapshotOptions;

#ifdef __cplusplus
extern "C" {
#endif

/// Makes an image of a street.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSnapshotter : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one for photographs.
- (nonnull instancetype)initWithScene:(nonnull MKLookAroundScene *)scene options:(nonnull MKLookAroundSnapshotOptions *)options __attribute__((objc_designated_initializer));
/// Makes the image.
- (void)getSnapshotWithCompletionHandler:(nonnull void (^)(MKLookAroundSnapshot * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:snapshot()")));
/// Stops it. The handler gets an error.
- (void)cancel;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@end

#ifdef __cplusplus
}
#endif
