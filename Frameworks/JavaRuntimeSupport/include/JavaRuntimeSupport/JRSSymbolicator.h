#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios)
@interface JRSSymbolicator : NSObject
+ (JRSSymbolicator *)symbolicatorForPid:(pid_t)pid API_UNAVAILABLE(ios);
- (uint64_t)addressForSymbol:(NSString *)symbolName API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
