#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios)
@interface JRSInputMethodController : NSObject
+ (JRSInputMethodController *)controller API_UNAVAILABLE(ios);
- (NSArray *)availableInputMethodLocales API_UNAVAILABLE(ios);
- (NSString *)currentInputMethodName API_UNAVAILABLE(ios);
- (NSString *)currentInputMethodLocale API_UNAVAILABLE(ios);
- (void)setCurrentInputMethodForLocale:(NSString *)theLocale API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
