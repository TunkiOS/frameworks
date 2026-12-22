#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCLossDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCYOLOLossDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) NSUInteger anchorBoxCount;
@property (readonly, copy, nonatomic, nonnull) NSData *anchorBoxes;
@property (readwrite, nonatomic) BOOL shouldRescore;
@property (readwrite, nonatomic) float scaleSpatialPositionLoss;
@property (readwrite, nonatomic) float scaleSpatialSizeLoss;
@property (readwrite, nonatomic) float scaleNoObjectConfidenceLoss;
@property (readwrite, nonatomic) float scaleObjectConfidenceLoss;
@property (readwrite, nonatomic) float scaleClassLoss;
@property (readwrite, nonatomic) float minimumIOUForObjectPresence;
@property (readwrite, nonatomic) float maximumIOUForObjectAbsence;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)descriptorWithAnchorBoxes:(nonnull NSData *)anchorBoxes anchorBoxCount:(NSUInteger)anchorBoxCount;
@end

#ifdef __cplusplus
}
#endif
