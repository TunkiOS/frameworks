#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A file that is a field of a record.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKAsset : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes an asset of a file on this device.
- (nonnull instancetype)initWithFileURL:(nonnull NSURL *)fileURL;
/// Where the file is, for as long as the asset is there, or nil if it wasn't fetched.
@property (readonly, copy, nullable) NSURL *fileURL;
@end

#ifdef __cplusplus
}
#endif
