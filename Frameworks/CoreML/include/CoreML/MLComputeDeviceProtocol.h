#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@protocol MLComputeDeviceProtocol <NSObject>
@end

#ifdef __cplusplus
}
#endif
