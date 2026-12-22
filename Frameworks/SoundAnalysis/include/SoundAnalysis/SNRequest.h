#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SoundAnalysis/SNDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0))
@protocol SNRequest <NSObject>
@end

#ifdef __cplusplus
}
#endif
