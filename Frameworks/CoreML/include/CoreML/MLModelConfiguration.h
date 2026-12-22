#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>
#import <CoreML/MLOptimizationHints.h>

@class MLParameterKey;
@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLComputeUnits : NSInteger;
typedef enum MLComputeUnits MLComputeUnits;

enum API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) MLComputeUnits : NSInteger {
    MLComputeUnitsCPUOnly = 0,
    MLComputeUnitsCPUAndGPU = 1,
    MLComputeUnitsAll = 2,
    MLComputeUnitsCPUAndNeuralEngine API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 3
};

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLModelConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (readwrite, copy, nullable) NSString *modelDisplayName API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readwrite) MLComputeUnits computeUnits;
@property (readwrite, copy, nonatomic) MLOptimizationHints *optimizationHints __attribute__((swift_private)) API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MLModelConfiguration(MLGPUConfigurationOptions)
@property (readwrite) BOOL allowLowPrecisionAccumulationOnGPU;
@property (readwrite, nonatomic, nullable) id<MTLDevice> preferredMetalDevice;
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MLModelConfiguration(MLModelParameterAdditions)
@property (readwrite, nonatomic, nullable) NSDictionary<MLParameterKey *,id> *parameters;
@end

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0))
@interface MLModelConfiguration(MultiFunctions)
@property (readwrite, copy, nonatomic, nullable) NSString *functionName API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@end

#ifdef __cplusplus
}
#endif
