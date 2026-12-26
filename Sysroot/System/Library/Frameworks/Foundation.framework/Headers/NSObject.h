/* Copying, archiving, and what Foundation adds to NSObject. See NSCopying,
 * NSSecureCoding and NSObject in Apple's documentation. */
#ifndef _SYSROOT_NS_OBJECT_H
#define _SYSROOT_NS_OBJECT_H

#include <Foundation/NSObjCRuntime.h>
#include <Foundation/NSZone.h>
#include <objc/NSObject.h>

@class NSCoder;

NS_ASSUME_NONNULL_BEGIN

/* A copy that does not change, and one that can. */
@protocol NSCopying
- (id)copyWithZone:(nullable NSZone *)zone;
@end

@protocol NSMutableCopying
- (id)mutableCopyWithZone:(nullable NSZone *)zone;
@end

/* Written to an archive and read back. */
@protocol NSCoding
- (void)encodeWithCoder:(NSCoder *)coder;
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
@end

/* The same, by a class that checks the classes of what it reads. */
@protocol NSSecureCoding <NSCoding>
@property (class, readonly) BOOL supportsSecureCoding;
@end

@interface NSObject (NSCoderMethods)

/* The class's version in archives that have no keys. */
+ (NSInteger)version;
+ (void)setVersion:(NSInteger)version;

/* What is archived in the object's place, and as which class. */
@property (readonly) Class classForCoder;
- (nullable id)replacementObjectForCoder:(NSCoder *)coder;
- (nullable id)awakeAfterUsingCoder:(NSCoder *)coder NS_REPLACES_RECEIVER;

@end

NS_ASSUME_NONNULL_END

#endif
