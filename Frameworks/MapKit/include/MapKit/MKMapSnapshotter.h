#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKMapSnapshotOptions;
@class MKMapSnapshot;
typedef void (^MKMapSnapshotCompletionHandler)(MKMapSnapshot * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshotter : NSObject
- (nonnull instancetype)initWithOptions:(nonnull MKMapSnapshotOptions *)options __attribute__((objc_designated_initializer));
- (void)startWithCompletionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler;
- (void)startWithQueue:(nonnull dispatch_queue_t)queue completionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler;
- (void)cancel;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@end

#ifdef __cplusplus
}
#endif
