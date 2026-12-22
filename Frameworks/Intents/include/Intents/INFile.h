#pragma once
#include <os/availability.h>
#import <Intents/INObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A file in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFile : NSObject <NSSecureCoding>
/// Makes one of data.
+ (nonnull INFile *)fileWithData:(nonnull NSData *)data filename:(nonnull NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier;
/// Makes one of a file.
+ (nonnull INFile *)fileWithFileURL:(nonnull NSURL *)fileURL filename:(nullable NSString *)filename typeIdentifier:(nullable NSString *)typeIdentifier;
/// The data.
@property (readonly, copy, atomic) NSData * _Nonnull data;
/// The filename.
@property (copy, atomic) NSString * _Nonnull filename;
/// The type identifier.
@property (readonly, copy, atomic, nullable) NSString *typeIdentifier;
/// The file URL.
@property (readonly, atomic, strong, nullable) NSURL *fileURL;
/// Whether the file is deleted after the request.
@property (assign, atomic) BOOL removedOnCompletion API_AVAILABLE(ios(15.1), macos(12.0), watchos(8.1));
@end

#ifdef __cplusplus
}
#endif
