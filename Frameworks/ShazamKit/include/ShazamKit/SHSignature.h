#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHSignature : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign, atomic) NSTimeInterval duration;
@property (readonly, atomic, strong) NSData * _Nonnull dataRepresentation;
+ (nullable SHSignature *)signatureWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
