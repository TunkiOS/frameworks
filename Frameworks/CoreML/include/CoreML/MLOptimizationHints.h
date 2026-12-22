#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>
#import <CoreML/MLReshapeFrequencyHint.h>
#import <CoreML/MLSpecializationStrategy.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4)) __attribute__((visibility("default"))) __attribute__((swift_private))
@interface MLOptimizationHints : NSObject <NSCopying, NSSecureCoding>
@property (assign, readwrite, nonatomic) MLReshapeFrequencyHint reshapeFrequency;
@property (assign, readwrite, nonatomic) MLSpecializationStrategy specializationStrategy API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@end

#ifdef __cplusplus
}
#endif
