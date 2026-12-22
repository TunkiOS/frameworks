#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVPlayerItemMediaDataCollectorInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0))
@interface AVPlayerItemMediaDataCollector : NSObject {
@private
    AVPlayerItemMediaDataCollectorInternal *_collectorInternal;
}
@end

@protocol AVPlayerItemMetadataCollectorPushDelegate;
@class AVPlayerItemMetadataCollectorInternal;
@class AVDateRangeMetadataGroup;

API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0))
@interface AVPlayerItemMetadataCollector : AVPlayerItemMediaDataCollector {
@private
    AVPlayerItemMetadataCollectorInternal *_metadataCollectorInternal;
}
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers classifyingLabels:(nullable NSArray<NSString *> *)classifyingLabels;
- (void)setDelegate:(nullable id<AVPlayerItemMetadataCollectorPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemMetadataCollectorPushDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@end

@protocol AVPlayerItemMetadataCollectorPushDelegate <NSObject>
- (void)metadataCollector:(nonnull AVPlayerItemMetadataCollector *)metadataCollector didCollectDateRangeMetadataGroups:(nonnull NSArray<AVDateRangeMetadataGroup *> *)metadataGroups indexesOfNewGroups:(nonnull NSIndexSet *)indexesOfNewGroups indexesOfModifiedGroups:(nonnull NSIndexSet *)indexesOfModifiedGroups;
@end

#ifdef __cplusplus
}
#endif
