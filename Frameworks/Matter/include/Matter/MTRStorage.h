#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4))
@protocol MTRStorage <NSObject>
- (NSData * _Nullable)storageDataForKey:(nonnull NSString *)key;
- (BOOL)setStorageData:(nonnull NSData *)value forKey:(nonnull NSString *)key;
- (BOOL)removeStorageDataForKey:(nonnull NSString *)key __attribute__((swift_name("removeStorageData(forKey:)")));
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4))
@protocol MTRPersistentStorageDelegate <MTRStorage>
@end

#ifdef __cplusplus
}
#endif
