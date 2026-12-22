#pragma once
#include <os/availability.h>
#import <Virtualization/VZSerialPortAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZFileSerialPortAttachment : VZSerialPortAttachment
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithURL:(nonnull NSURL *)url append:(BOOL)shouldAppend error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly) BOOL append;
@end

#ifdef __cplusplus
}
#endif
