#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZEFISignature;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZEFISignatureList : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSignatures:(nonnull NSArray<VZEFISignature *> *)signatures __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy) NSArray<VZEFISignature *> *signatures __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
