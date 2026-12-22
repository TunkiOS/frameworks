#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLPredictionOptions : NSObject
@property (readwrite, nonatomic) BOOL usesCPUOnly API_DEPRECATED("No longer supported.", ios(11.0, 15.0), macos(10.13, 12.0), tvos(11.0, 15.0), watchos(4.0, 8.0));
@property (readwrite, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull outputBackings API_AVAILABLE(ios(16.0), macos(11.0), tvos(16.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
