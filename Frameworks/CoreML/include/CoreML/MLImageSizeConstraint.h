#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLImageSize.h>
#import <CoreML/MLImageSizeConstraintType.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLImageSizeConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLImageSizeConstraintType type;
@property (readonly, nonatomic) NSRange pixelsWideRange;
@property (readonly, nonatomic) NSRange pixelsHighRange;
@property (readonly, nonatomic) NSArray<MLImageSize *> * _Nonnull enumeratedImageSizes;
@end

#ifdef __cplusplus
}
#endif
