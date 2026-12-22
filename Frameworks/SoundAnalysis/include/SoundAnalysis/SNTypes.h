#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SoundAnalysis/SNDefines.h>

typedef NSString *SNClassifierIdentifier __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SNClassifierIdentifier SNClassifierIdentifierVersion1 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
