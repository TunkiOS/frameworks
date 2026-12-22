#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZSharedDirectory : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly __attribute__((objc_designated_initializer));
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly, getter=isReadOnly) BOOL readOnly;
@end

#ifdef __cplusplus
}
#endif
