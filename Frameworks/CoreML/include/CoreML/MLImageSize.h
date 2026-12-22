#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLImageSize : NSObject <NSSecureCoding>
@property (readonly) NSInteger pixelsWide;
@property (readonly) NSInteger pixelsHigh;
@end

#ifdef __cplusplus
}
#endif
