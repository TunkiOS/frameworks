/* Archives with keys. See NSKeyedArchiver and NSKeyedUnarchiver in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_KEYEDARCHIVER_H
#define _SYSROOT_NS_KEYEDARCHIVER_H

#include <Foundation/NSCoder.h>
#include <Foundation/NSException.h>
#include <Foundation/NSGeometry.h>
#include <Foundation/NSPropertyList.h>

@class NSArray<ObjectType>, NSData, NSMutableData, NSString;
@protocol NSKeyedArchiverDelegate, NSKeyedUnarchiverDelegate;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT const NSExceptionName NSInvalidArchiveOperationException;
FOUNDATION_EXPORT const NSExceptionName NSInvalidUnarchiveOperationException;

/* The key of an archive's one object. */
FOUNDATION_EXPORT NSString *const NSKeyedArchiveRootObjectKey;

FOUNDATION_EXPORT
@interface NSKeyedArchiver : NSCoder

/* All at once. */
+ (nullable NSData *)archivedDataWithRootObject:(id)object
                          requiringSecureCoding:(BOOL)secure
                                          error:(NSError **)error;

/* Object by object, and then the data. */
- (instancetype)initRequiringSecureCoding:(BOOL)secure;
- (void)finishEncoding;
@property (readonly, strong) NSData *encodedData;
@property NSPropertyListFormat outputFormat;
@property (readwrite) BOOL requiresSecureCoding;
@property (nullable, assign) id<NSKeyedArchiverDelegate> delegate;

/* The name a class has in every archive, or in this one. */
+ (void)setClassName:(nullable NSString *)name forClass:(Class)type;
+ (nullable NSString *)classNameForClass:(Class)type;
- (void)setClassName:(nullable NSString *)name forClass:(Class)type;
- (nullable NSString *)classNameForClass:(Class)type;

- (void)encodeObject:(nullable id)object forKey:(NSString *)key;
- (void)encodeConditionalObject:(nullable id)object forKey:(NSString *)key;
- (void)encodeBool:(BOOL)value forKey:(NSString *)key;
- (void)encodeInt:(int)value forKey:(NSString *)key;
- (void)encodeInt32:(int32_t)value forKey:(NSString *)key;
- (void)encodeInt64:(int64_t)value forKey:(NSString *)key;
- (void)encodeFloat:(float)value forKey:(NSString *)key;
- (void)encodeDouble:(double)value forKey:(NSString *)key;
- (void)encodeBytes:(nullable const uint8_t *)bytes length:(NSUInteger)length forKey:(NSString *)key;

@end

FOUNDATION_EXPORT
@interface NSKeyedUnarchiver : NSCoder

/* All at once, checking the classes. Swift's versions take types. */
+ (nullable id)unarchivedObjectOfClass:(Class)type fromData:(NSData *)data error:(NSError **)error NS_REFINED_FOR_SWIFT;
+ (nullable id)unarchivedObjectOfClasses:(NSSet<Class> *)types fromData:(NSData *)data error:(NSError **)error NS_REFINED_FOR_SWIFT;
+ (nullable id)unarchiveTopLevelObjectWithData:(NSData *)data error:(NSError **)error;

/* Object by object. */
- (nullable instancetype)initForReadingFromData:(NSData *)data error:(NSError **)error;
- (void)finishDecoding;
@property (readwrite) BOOL requiresSecureCoding;
@property (readwrite) NSDecodingFailurePolicy decodingFailurePolicy;
@property (nullable, assign) id<NSKeyedUnarchiverDelegate> delegate;

/* The class a name stands for in every archive, or in this one. */
+ (void)setClass:(nullable Class)type forClassName:(NSString *)name;
+ (nullable Class)classForClassName:(NSString *)name;
- (void)setClass:(nullable Class)type forClassName:(NSString *)name;
- (nullable Class)classForClassName:(NSString *)name;

- (BOOL)containsValueForKey:(NSString *)key;
- (nullable id)decodeObjectForKey:(NSString *)key;
- (BOOL)decodeBoolForKey:(NSString *)key;
- (int)decodeIntForKey:(NSString *)key;
- (int32_t)decodeInt32ForKey:(NSString *)key;
- (int64_t)decodeInt64ForKey:(NSString *)key;
- (float)decodeFloatForKey:(NSString *)key;
- (double)decodeDoubleForKey:(NSString *)key;
- (nullable const uint8_t *)decodeBytesForKey:(NSString *)key returnedLength:(nullable NSUInteger *)length NS_RETURNS_INNER_POINTER;

@end

/* Told of each object, and may put another in its place. */
@protocol NSKeyedArchiverDelegate <NSObject>
@optional
- (nullable id)archiver:(NSKeyedArchiver *)archiver willEncodeObject:(id)object;
- (void)archiver:(NSKeyedArchiver *)archiver didEncodeObject:(nullable id)object;
- (void)archiver:(NSKeyedArchiver *)archiver willReplaceObject:(nullable id)object withObject:(nullable id)replacement;
- (void)archiverWillFinish:(NSKeyedArchiver *)archiver;
- (void)archiverDidFinish:(NSKeyedArchiver *)archiver;
@end

@protocol NSKeyedUnarchiverDelegate <NSObject>
@optional
- (nullable Class)unarchiver:(NSKeyedUnarchiver *)unarchiver
    cannotDecodeObjectOfClassName:(NSString *)name
                  originalClasses:(NSArray<NSString *> *)classNames;
- (nullable id)unarchiver:(NSKeyedUnarchiver *)unarchiver didDecodeObject:(nullable id) NS_RELEASES_ARGUMENT object NS_RETURNS_RETAINED;
- (void)unarchiver:(NSKeyedUnarchiver *)unarchiver willReplaceObject:(id)object withObject:(id)replacement;
- (void)unarchiverWillFinish:(NSKeyedUnarchiver *)unarchiver;
- (void)unarchiverDidFinish:(NSKeyedUnarchiver *)unarchiver;
@end

/* The class to archive as, for keyed archives alone. */
@interface NSObject (NSKeyedArchiverObjectSubstitution)
@property (nullable, readonly) Class classForKeyedArchiver;
- (nullable id)replacementObjectForKeyedArchiver:(NSKeyedArchiver *)archiver;
+ (NSArray<NSString *> *)classFallbacksForKeyedArchiver;
@end

@interface NSObject (NSKeyedUnarchiverObjectSubstitution)
+ (Class)classForKeyedUnarchiver;
@end

NS_ASSUME_NONNULL_END

#endif
