#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSEntityIdentifier : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init;
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid;
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid qualifier:(uint64_t)qualifier;
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid data:(nonnull NSData *)qualifierData API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (nullable instancetype)initWithUUID:(nonnull NSUUID *)uuid qualifierData:(nonnull NSData *)qualifierData API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@property (copy) NSUUID * _Nonnull uuid;
@property (copy, nullable) NSData *qualifier;
@end

#ifdef __cplusplus
}
#endif
