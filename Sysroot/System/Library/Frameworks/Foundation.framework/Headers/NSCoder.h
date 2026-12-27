/* Writing objects and values to an archive and reading them back, with keys
 * or in order. See NSCoder in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_CODER_H
#define _SYSROOT_NS_CODER_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSError, NSSet<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What a failure to decode does: raises, or gives nothing and leaves the
 * error in -error. */
typedef NS_ENUM(NSInteger, NSDecodingFailurePolicy) {
    NSDecodingFailurePolicyRaiseException,
    NSDecodingFailurePolicySetErrorAndReturn
} NS_SWIFT_NAME(NSCoder.DecodingFailurePolicy);

FOUNDATION_EXPORT
@interface NSCoder : NSObject

/* The methods a subclass must have. A type is an @encode string. */
- (void)encodeValueOfObjCType:(const char *)type at:(const void *)address;
- (void)encodeDataObject:(NSData *)data NS_SWIFT_NAME(encode(_:));
- (nullable NSData *)decodeDataObject NS_SWIFT_NAME(decodeData());
- (void)decodeValueOfObjCType:(const char *)type at:(void *)data size:(NSUInteger)size;
- (NSInteger)versionForClassName:(NSString *)name;

@end

@interface NSCoder (NSExtendedCoder)

/* In order. */
- (void)encodeObject:(nullable id)object;
- (void)encodeRootObject:(id)object;
- (void)encodeBycopyObject:(nullable id)object;
- (void)encodeByrefObject:(nullable id)object;
- (void)encodeConditionalObject:(nullable id)object;
- (void)encodeArrayOfObjCType:(const char *)type count:(NSUInteger)count at:(const void *)array;
/* A value for each type in the string, whose addresses follow it. */
- (void)encodeValuesOfObjCTypes:(const char *)types, ...;
- (void)decodeValuesOfObjCTypes:(const char *)types, ...;
- (void)encodeBytes:(nullable const void *)bytes length:(NSUInteger)length;
- (nullable id)decodeObject;
- (void)decodeArrayOfObjCType:(const char *)type count:(NSUInteger)count at:(void *)array;
- (nullable void *)decodeBytesWithReturnedLength:(NSUInteger *)length NS_RETURNS_INNER_POINTER;

/* The version of the system that wrote the archive. */
@property (readonly) unsigned int systemVersion;

/* With keys, which not every coder has. */
@property (readonly) BOOL allowsKeyedCoding;
- (BOOL)containsValueForKey:(NSString *)key;
- (void)encodeObject:(nullable id)object forKey:(NSString *)key;
- (void)encodeConditionalObject:(nullable id)object forKey:(NSString *)key;
- (void)encodeBool:(BOOL)value forKey:(NSString *)key;
- (void)encodeInt:(int)value forKey:(NSString *)key NS_SWIFT_NAME(encodeCInt(_:forKey:));
- (void)encodeInt32:(int32_t)value forKey:(NSString *)key;
- (void)encodeInt64:(int64_t)value forKey:(NSString *)key;
- (void)encodeInteger:(NSInteger)value forKey:(NSString *)key;
- (void)encodeFloat:(float)value forKey:(NSString *)key;
- (void)encodeDouble:(double)value forKey:(NSString *)key;
- (void)encodeBytes:(nullable const uint8_t *)bytes length:(NSUInteger)length forKey:(NSString *)key;
- (nullable id)decodeObjectForKey:(NSString *)key;
- (nullable id)decodeTopLevelObjectForKey:(NSString *)key error:(NSError **)error NS_SWIFT_UNAVAILABLE("use decodeTopLevelObject(of:forKey:)");
- (BOOL)decodeBoolForKey:(NSString *)key;
- (int)decodeIntForKey:(NSString *)key NS_SWIFT_NAME(decodeCInt(forKey:));
- (int32_t)decodeInt32ForKey:(NSString *)key;
- (int64_t)decodeInt64ForKey:(NSString *)key;
- (NSInteger)decodeIntegerForKey:(NSString *)key;
- (float)decodeFloatForKey:(NSString *)key;
- (double)decodeDoubleForKey:(NSString *)key;
- (nullable const uint8_t *)decodeBytesForKey:(NSString *)key returnedLength:(nullable NSUInteger *)length NS_RETURNS_INNER_POINTER;

/* Checking what is read: only the classes named, and, when secure coding
 * is required, only those that adopt it. Swift's versions take types. */
@property (readonly) BOOL requiresSecureCoding;
@property (nullable, readonly, copy) NSSet<Class> *allowedClasses;
- (nullable id)decodeObjectOfClass:(Class)type forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable id)decodeObjectOfClasses:(nullable NSSet<Class> *)types forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable NSArray *)decodeArrayOfObjectsOfClass:(Class)type forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable NSArray *)decodeArrayOfObjectsOfClasses:(NSSet<Class> *)types forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable NSDictionary *)decodeDictionaryWithKeysOfClass:(Class)keyType objectsOfClass:(Class)type forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable NSDictionary *)decodeDictionaryWithKeysOfClasses:(NSSet<Class> *)keyTypes
                                            objectsOfClasses:(NSSet<Class> *)types
                                                      forKey:(NSString *)key NS_REFINED_FOR_SWIFT;
- (nullable id)decodePropertyListForKey:(NSString *)key;

- (void)failWithError:(NSError *)error;
@property (readonly) NSDecodingFailurePolicy decodingFailurePolicy;
@property (nullable, readonly, copy) NSError *error;

@end

NS_ASSUME_NONNULL_END

#endif
