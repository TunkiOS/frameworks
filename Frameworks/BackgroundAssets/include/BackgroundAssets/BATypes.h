#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BAContentRequest : NSInteger;
typedef enum BAContentRequest BAContentRequest;

enum API_AVAILABLE(ios(16.1), macos(13), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos) BAContentRequest : NSInteger {
    BAContentRequestInstall = 1,
    BAContentRequestUpdate,
    BAContentRequestPeriodic,
    BAContentRequestLanguageChange API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27))
};

#ifdef __cplusplus
}
#endif
