/* Several things as one phrase: "a, b and c". See NSListFormatter in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_LISTFORMATTER_H
#define _SYSROOT_NS_LISTFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSArray<ObjectType>, NSLocale, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(ListFormatter)
@interface NSListFormatter : NSFormatter

@property (null_resettable, copy) NSLocale *locale;
/* For the things themselves; without one, their descriptions. */
@property (nullable, copy) NSFormatter *itemFormatter;

- (nullable NSString *)stringFromItems:(NSArray *)items NS_SWIFT_NAME(string(from:));
- (nullable NSString *)stringForObjectValue:(nullable id)object;
+ (NSString *)localizedStringByJoiningStrings:(NSArray<NSString *> *)strings;

@end

NS_ASSUME_NONNULL_END

#endif
