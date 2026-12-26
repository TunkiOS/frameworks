/* JSON (RFC 8259) as data. See NSJSONSerialization in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_JSONSERIALIZATION_H
#define _SYSROOT_NS_JSONSERIALIZATION_H

#include <Foundation/NSObject.h>

@class NSData, NSError;

NS_ASSUME_NONNULL_BEGIN

/* Reading: containers or strings that can be changed, a value that is not
 * in an array or object, and JSON5. */
typedef NS_OPTIONS(NSUInteger, NSJSONReadingOptions) {
    NSJSONReadingMutableContainers = 1UL << 0,
    NSJSONReadingMutableLeaves = 1UL << 1,
    NSJSONReadingFragmentsAllowed = 1UL << 2,
    NSJSONReadingJSON5Allowed = 1UL << 3,
    NSJSONReadingTopLevelDictionaryAssumed = 1UL << 4,
    NSJSONReadingAllowFragments NS_SWIFT_NAME(allowFragments) = NSJSONReadingFragmentsAllowed
} NS_SWIFT_NAME(JSONSerialization.ReadingOptions);

/* Writing: on several lines, with keys in order, "/" as it is. */
typedef NS_OPTIONS(NSUInteger, NSJSONWritingOptions) {
    NSJSONWritingPrettyPrinted = 1UL << 0,
    NSJSONWritingSortedKeys = 1UL << 1,
    NSJSONWritingFragmentsAllowed = 1UL << 2,
    NSJSONWritingWithoutEscapingSlashes = 1UL << 3
} NS_SWIFT_NAME(JSONSerialization.WritingOptions);

FOUNDATION_EXPORT NS_SWIFT_NAME(JSONSerialization)
@interface NSJSONSerialization : NSObject
+ (BOOL)isValidJSONObject:(id)object;
+ (nullable NSData *)dataWithJSONObject:(id)object options:(NSJSONWritingOptions)options error:(NSError **)error;
+ (nullable id)JSONObjectWithData:(NSData *)data options:(NSJSONReadingOptions)options error:(NSError **)error;
@end

NS_ASSUME_NONNULL_END

#endif
