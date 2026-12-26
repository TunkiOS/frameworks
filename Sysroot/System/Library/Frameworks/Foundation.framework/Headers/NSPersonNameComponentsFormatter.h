/* People's names as text, in the order their language has, and back. See
 * NSPersonNameComponentsFormatter in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_PERSONNAMECOMPONENTSFORMATTER_H
#define _SYSROOT_NS_PERSONNAMECOMPONENTSFORMATTER_H

#include <Foundation/NSFormatter.h>
#include <Foundation/NSPersonNameComponents.h>

@class NSLocale;

NS_ASSUME_NONNULL_BEGIN

/* How much of the name: a short form the person's settings choose, the
 * usual parts, all of them, or initials. */
typedef NS_ENUM(NSInteger, NSPersonNameComponentsFormatterStyle) {
    NSPersonNameComponentsFormatterStyleDefault = 0,
    NSPersonNameComponentsFormatterStyleShort = 1,
    NSPersonNameComponentsFormatterStyleMedium = 2,
    NSPersonNameComponentsFormatterStyleLong = 3,
    NSPersonNameComponentsFormatterStyleAbbreviated = 4
} NS_SWIFT_NAME(PersonNameComponentsFormatter.Style);

typedef NS_OPTIONS(NSUInteger, NSPersonNameComponentsFormatterOptions) {
    /* The phonetic parts in place of the others. */
    NSPersonNameComponentsFormatterPhonetic = 1UL << 1
} NS_SWIFT_NAME(PersonNameComponentsFormatter.Options);

FOUNDATION_EXPORT NS_SWIFT_NAME(PersonNameComponentsFormatter)
@interface NSPersonNameComponentsFormatter : NSFormatter

@property NSPersonNameComponentsFormatterStyle style;
@property (getter=isPhonetic) BOOL phonetic;
@property (null_resettable, copy) NSLocale *locale;

- (NSString *)stringFromPersonNameComponents:(NSPersonNameComponents *)components;
+ (NSString *)localizedStringFromPersonNameComponents:(NSPersonNameComponents *)components
                                                style:(NSPersonNameComponentsFormatterStyle)style
                                              options:(NSPersonNameComponentsFormatterOptions)options;
/* The text, with an attribute that says which part is which. */
- (NSAttributedString *)annotatedStringFromPersonNameComponents:(NSPersonNameComponents *)components;

- (nullable NSPersonNameComponents *)personNameComponentsFromString:(NSString *)string;
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

@end

/* That attribute, and its values. */
FOUNDATION_EXPORT NSString *const NSPersonNameComponentKey;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentPrefix;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentGivenName;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentMiddleName;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentFamilyName;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentSuffix;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentNickname;
FOUNDATION_EXPORT NSString *const NSPersonNameComponentDelimiter;

NS_ASSUME_NONNULL_END

#endif
