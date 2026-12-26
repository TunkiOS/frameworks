/* What a hash table, map table or pointer array does with the pointers it
 * holds. See NSPointerFunctions in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_POINTERFUNCTIONS_H
#define _SYSROOT_NS_POINTERFUNCTIONS_H

#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, NSPointerFunctionsOptions) {
    /* How long what is pointed at stays: one of these. */
    NSPointerFunctionsStrongMemory NS_SWIFT_NAME(strongMemory) = 0,
    NSPointerFunctionsOpaqueMemory = 2,
    NSPointerFunctionsMallocMemory = 3,
    NSPointerFunctionsMachVirtualMemory = 4,
    NSPointerFunctionsWeakMemory = 5,
    /* How two are compared, hashed and described: one of these. */
    NSPointerFunctionsObjectPersonality NS_SWIFT_NAME(objectPersonality) = 0x0,
    NSPointerFunctionsOpaquePersonality = 0x100,
    NSPointerFunctionsObjectPointerPersonality = 0x200,
    NSPointerFunctionsCStringPersonality = 0x300,
    NSPointerFunctionsStructPersonality = 0x400,
    NSPointerFunctionsIntegerPersonality = 0x500,
    /* What is added is copied. */
    NSPointerFunctionsCopyIn = 0x10000
} NS_SWIFT_NAME(NSPointerFunctions.Options);

FOUNDATION_EXPORT
@interface NSPointerFunctions : NSObject <NSCopying>

- (instancetype)initWithOptions:(NSPointerFunctionsOptions)options NS_DESIGNATED_INITIALIZER;
+ (NSPointerFunctions *)pointerFunctionsWithOptions:(NSPointerFunctionsOptions)options;

@property (nullable) NSUInteger (*hashFunction)(const void *item, NSUInteger (*_Nullable size)(const void *item));
@property (nullable) BOOL (*isEqualFunction)(const void *left, const void *right, NSUInteger (*_Nullable size)(const void *item));
@property (nullable) NSUInteger (*sizeFunction)(const void *item);
@property (nullable) NSString *_Nullable (*descriptionFunction)(const void *item);
@property (nullable) void (*relinquishFunction)(const void *item, NSUInteger (*_Nullable size)(const void *item));
@property (nullable) void *_Nonnull (*acquireFunction)(const void *item, NSUInteger (*_Nullable size)(const void *item), BOOL copies);

@end

NS_ASSUME_NONNULL_END

#endif
