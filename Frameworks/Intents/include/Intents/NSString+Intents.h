#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(10.14), tvos(14.0), watchos(5.0))
@interface NSString(Intents)
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format, ... __attribute__((format(NSString, 1, 2)));
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format fromTable:(nullable NSString *)table, ... __attribute__((format(NSString, 1, 3)));
+ (nonnull NSString *)deferredLocalizedIntentsStringWithFormat:(nonnull NSString *)format fromTable:(nullable NSString *)table arguments:(va_list)arguments __attribute__((format(NSString, 1, 0))) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
