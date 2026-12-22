#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureValue.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol MLFeatureProvider
@property (readonly, nonatomic) NSSet<NSString *> * _Nonnull featureNames;
- (nullable MLFeatureValue *)featureValueForName:(nonnull NSString *)featureName;
@end

#ifdef __cplusplus
}
#endif
