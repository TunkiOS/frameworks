/* Values to strings and back: what every formatter is. See NSFormatter in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FORMATTER_H
#define _SYSROOT_NS_FORMATTER_H

#include <Foundation/NSAttributedString.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

@class NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* Where the string stands, which in some languages changes its capitals. */
typedef NS_ENUM(NSInteger, NSFormattingContext) {
    NSFormattingContextUnknown = 0,
    /* Not known until the string is put into another. */
    NSFormattingContextDynamic = 1,
    NSFormattingContextStandalone = 2,
    NSFormattingContextListItem = 3,
    NSFormattingContextBeginningOfSentence = 4,
    NSFormattingContextMiddleOfSentence = 5
} NS_SWIFT_NAME(Formatter.Context);

/* How much of a unit's name is written. */
typedef NS_ENUM(NSInteger, NSFormattingUnitStyle) {
    NSFormattingUnitStyleShort = 1,
    NSFormattingUnitStyleMedium,
    NSFormattingUnitStyleLong
} NS_SWIFT_NAME(Formatter.UnitStyle);

FOUNDATION_EXPORT NS_SWIFT_NAME(Formatter)
@interface NSFormatter : NSObject <NSCopying, NSCoding>

/* For a subclass to give. */
- (nullable NSString *)stringForObjectValue:(nullable id)object;
- (nullable NSAttributedString *)attributedStringForObjectValue:(id)object
                                          withDefaultAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes;
- (nullable NSString *)editingStringForObjectValue:(id)object;
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

/* May the text become this while it is typed? */
- (BOOL)isPartialStringValid:(NSString *)text
            newEditingString:(NSString *_Nullable *_Nullable)replacement
            errorDescription:(NSString *_Nullable *_Nullable)error
    NS_SWIFT_NAME(isPartialStringValid(_:newEditingString:errorDescription:));

@end

NS_ASSUME_NONNULL_END

#endif
