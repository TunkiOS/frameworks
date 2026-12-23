#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BAContentRequest : NSInteger;
typedef enum BAContentRequest BAContentRequest;

/// Why the extension is asked for downloads.
enum API_AVAILABLE(ios(16.1), macos(13), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos) BAContentRequest : NSInteger {
    /// The program was installed.
    BAContentRequestInstall = 1,
    /// The program was updated.
    BAContentRequestUpdate,
    /// Some time has passed.
    BAContentRequestPeriodic,
    /// The user prefers other languages now.
    BAContentRequestLanguageChange API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27))
};

#ifdef __cplusplus
}
#endif
