/* A machine's names and addresses. See Host in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_HOST_H
#define _SYSROOT_NS_HOST_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(Host)
@interface NSHost : NSObject

/* This one, or another by a name or a numeric address. */
+ (instancetype)currentHost;
+ (instancetype)hostWithName:(nullable NSString *)name;
+ (instancetype)hostWithAddress:(NSString *)address;
- (BOOL)isEqualToHost:(NSHost *)host;

/* One of each, and all. */
@property (nullable, readonly, copy) NSString *name;
@property (readonly, copy) NSArray<NSString *> *names;
@property (nullable, readonly, copy) NSString *address;
@property (readonly, copy) NSArray<NSString *> *addresses;
/* What System Settings calls this one. */
@property (nullable, readonly, copy) NSString *localizedName;

@end

NS_ASSUME_NONNULL_END

#endif
