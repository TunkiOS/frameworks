/* A number of 128 bits that no two things share (RFC 9562). See NSUUID in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_UUID_H
#define _SYSROOT_NS_UUID_H

#include <CoreFoundation/CFUUID.h>
#include <Foundation/NSObject.h>
#include <uuid/uuid.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("UUID")
@interface NSUUID : NSObject <NSCopying, NSSecureCoding>

/* A random one. */
+ (instancetype)UUID;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithUUIDString:(NSString *)string;
- (instancetype)initWithUUIDBytes:(const uuid_t _Nullable)bytes;

@property (readonly, copy) NSString *UUIDString;
- (void)getUUIDBytes:(uuid_t _Nonnull)bytes;
- (NSComparisonResult)compare:(NSUUID *)other;

@end

NS_ASSUME_NONNULL_END

#endif
