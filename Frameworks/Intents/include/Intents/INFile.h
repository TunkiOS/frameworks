#pragma once
#include <os/availability.h>
#import <Intents/INObject.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFile : NSObject <NSSecureCoding>
+ (nonnull INFile *)fileWithData:(nonnull NSData *)data filename:(nonnull NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier;
+ (nonnull INFile *)fileWithFileURL:(nonnull NSURL *)fileURL filename:(nullable NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier;
@property (readonly, copy, atomic) NSData * _Nonnull data;
@property (copy, atomic) NSString * _Nonnull filename;
@property (readonly, copy, atomic, nullable) NSString *typeIdentifier;
@property (readonly, atomic, strong, nullable) NSURL *fileURL;
@property (assign, atomic) BOOL removedOnCompletion API_AVAILABLE(ios(15.1), macos(12.0), watchos(8.1));
@end

#ifdef __cplusplus
}
#endif
