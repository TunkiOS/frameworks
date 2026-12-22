#pragma once
#include <os/availability.h>
#import <Virtualization/VZSerialPortAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZFileHandleSerialPortAttachment : VZSerialPortAttachment
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithFileHandleForReading:(nullable NSFileHandle *)fileHandleForReading fileHandleForWriting:(nullable NSFileHandle *)fileHandleForWriting __attribute__((objc_designated_initializer));
@property (readonly, strong, nullable) NSFileHandle *fileHandleForReading;
@property (readonly, strong, nullable) NSFileHandle *fileHandleForWriting;
@end

#ifdef __cplusplus
}
#endif
