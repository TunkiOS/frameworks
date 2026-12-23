#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKMapSnapshotOptions;
@class MKMapSnapshot;
/// Takes the image, or an error.
typedef void (^MKMapSnapshotCompletionHandler)(MKMapSnapshot * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

/// Makes an image of a map.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshotter : NSObject
/// Makes one.
- (nonnull instancetype)initWithOptions:(nonnull MKMapSnapshotOptions *)options __attribute__((objc_designated_initializer));
/// Makes the image, and calls a handler on the main queue.
- (void)startWithCompletionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler;
/// Makes the image, and calls a handler on a queue.
- (void)startWithQueue:(nonnull dispatch_queue_t)queue completionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler;
/// Stops it. The handler gets an error.
- (void)cancel;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@end

#ifdef __cplusplus
}
#endif
