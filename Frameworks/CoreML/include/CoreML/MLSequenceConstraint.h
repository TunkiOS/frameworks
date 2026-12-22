#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

@class MLFeatureDescription;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLSequenceConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLFeatureDescription * _Nonnull valueDescription;
@property (readonly, nonatomic) NSRange countRange;
@end

#ifdef __cplusplus
}
#endif
