#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureDescription.h>
#import <CoreML/MLModelMetadataKeys.h>
#import <CoreML/MLExport.h>

@class MLParameterKey;
@class MLParameterDescription;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLModelDescription : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSDictionary<NSString *,MLFeatureDescription *> * _Nonnull inputDescriptionsByName;
@property (readonly, nonatomic) NSDictionary<NSString *,MLFeatureDescription *> * _Nonnull outputDescriptionsByName;
@property (readonly, nonatomic) NSDictionary<NSString *,MLFeatureDescription *> * _Nonnull stateDescriptionsByName API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, copy, nonatomic, nullable) NSString *predictedFeatureName;
@property (readonly, copy, nonatomic, nullable) NSString *predictedProbabilitiesName;
@property (readonly, nonatomic) NSDictionary<MLModelMetadataKey,id> * _Nonnull metadata;
@property (readonly, copy, nonatomic, nullable) NSArray<id> *classLabels API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0))
@interface MLModelDescription(MLUpdateAdditions)
@property (readonly, nonatomic) BOOL isUpdatable;
@property (readonly, nonatomic) NSDictionary<NSString *,MLFeatureDescription *> * _Nonnull trainingInputDescriptionsByName;
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0))
@interface MLModelDescription(MLParameters)
@property (readonly, nonatomic) NSDictionary<MLParameterKey *,MLParameterDescription *> * _Nonnull parameterDescriptionsByKey;
@end

#ifdef __cplusplus
}
#endif
