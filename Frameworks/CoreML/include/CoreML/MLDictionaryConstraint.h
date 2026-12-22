#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureType.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLDictionaryConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLFeatureType keyType;
@end

#ifdef __cplusplus
}
#endif
