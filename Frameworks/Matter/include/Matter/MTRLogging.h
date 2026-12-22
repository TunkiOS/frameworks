#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTRLogType : NSInteger;
typedef enum MTRLogType MTRLogType;

enum MTRLogType : NSInteger {
    MTRLogTypeError = 1,
    MTRLogTypeProgress = 2,
    MTRLogTypeDetail = 3
};
typedef void (^MTRLogCallback)(MTRLogType, NSString * _Nonnull __strong, NSString * _Nonnull);
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4)) extern void MTRSetLogCallback(MTRLogType logTypeThreshold, MTRLogCallback _Nullable callback);

#ifdef __cplusplus
}
#endif
