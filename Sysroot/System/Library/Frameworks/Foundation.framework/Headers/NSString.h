/* Strings: UTF-16 text and what can be done with it. See NSString and
 * NSMutableString in Apple's Foundation documentation, and "String Format
 * Specifiers" for formats. */
#ifndef _SYSROOT_NS_STRING_H
#define _SYSROOT_NS_STRING_H

#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

@class NSArray<ObjectType>, NSCharacterSet, NSData, NSDictionary<KeyType, ObjectType>, NSError, NSLocale, NSURL;

typedef unsigned short unichar;

NS_ASSUME_NONNULL_BEGIN

/* How strings are compared and searched. */
typedef NS_OPTIONS(NSUInteger, NSStringCompareOptions) {
    NSCaseInsensitiveSearch NS_SWIFT_NAME(caseInsensitive) = 1,
    NSLiteralSearch NS_SWIFT_NAME(literal) = 2,
    NSBackwardsSearch NS_SWIFT_NAME(backwards) = 4,
    NSAnchoredSearch NS_SWIFT_NAME(anchored) = 8,
    NSNumericSearch NS_SWIFT_NAME(numeric) = 64,
    NSDiacriticInsensitiveSearch NS_SWIFT_NAME(diacriticInsensitive) = 128,
    NSWidthInsensitiveSearch NS_SWIFT_NAME(widthInsensitive) = 256,
    NSForcedOrderingSearch NS_SWIFT_NAME(forcedOrdering) = 512,
    NSRegularExpressionSearch NS_SWIFT_NAME(regularExpression) = 1024
} NS_SWIFT_NAME(NSString.CompareOptions);

/* Encodings. Swift's String.Encoding is made of these numbers. */
typedef NSUInteger NSStringEncoding;
NS_ENUM(NSStringEncoding) {
    /* Unicode, with a byte order mark or in the order named. */
    NSUTF8StringEncoding = 4,
    NSUnicodeStringEncoding = 10,
    NSUTF16StringEncoding = NSUnicodeStringEncoding,
    NSUTF16BigEndianStringEncoding = 0x90000100,
    NSUTF16LittleEndianStringEncoding = 0x94000100,
    NSUTF32StringEncoding = 0x8c000100,
    NSUTF32BigEndianStringEncoding = 0x98000100,
    NSUTF32LittleEndianStringEncoding = 0x9c000100,
    /* ASCII, alone or with other characters escaped, and its extensions. */
    NSASCIIStringEncoding = 1,
    NSNonLossyASCIIStringEncoding = 7,
    NSISOLatin1StringEncoding = 5,
    NSISOLatin2StringEncoding = 9,
    NSMacOSRomanStringEncoding = 30,
    NSNEXTSTEPStringEncoding = 2,
    NSSymbolStringEncoding = 6,
    NSWindowsCP1250StringEncoding = 15,
    NSWindowsCP1251StringEncoding = 11,
    NSWindowsCP1252StringEncoding = 12,
    NSWindowsCP1253StringEncoding = 13,
    NSWindowsCP1254StringEncoding = 14,
    /* Japanese. */
    NSJapaneseEUCStringEncoding = 3,
    NSShiftJISStringEncoding = 8,
    NSISO2022JPStringEncoding = 21
};

/* What a conversion to bytes may do with characters the encoding lacks. */
typedef NS_OPTIONS(NSUInteger, NSStringEncodingConversionOptions) {
    NSStringEncodingConversionAllowLossy = 1,
    NSStringEncodingConversionExternalRepresentation = 2
} NS_SWIFT_NAME(NSString.EncodingConversionOptions);

/* The pieces -enumerateSubstringsInRange:options:usingBlock: gives. */
typedef NS_OPTIONS(NSUInteger, NSStringEnumerationOptions) {
    NSStringEnumerationByLines NS_SWIFT_NAME(byLines) = 0,
    NSStringEnumerationByParagraphs = 1,
    NSStringEnumerationByComposedCharacterSequences = 2,
    NSStringEnumerationByWords = 3,
    NSStringEnumerationBySentences = 4,
    NSStringEnumerationByCaretPositions = 5,
    NSStringEnumerationByDeletionClusters = 6,
    NSStringEnumerationReverse = 1UL << 8,
    NSStringEnumerationSubstringNotRequired = 1UL << 9,
    NSStringEnumerationLocalized = 1UL << 10
} NS_SWIFT_NAME(NSString.EnumerationOptions);

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("Swift.String")
@interface NSString : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/* The two methods a subclass must have: UTF-16 units. */
@property (readonly) NSUInteger length;
- (unichar)characterAtIndex:(NSUInteger)index;

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@end

/* Transforms of text, named as ICU names them. */
typedef NSString *NSStringTransform NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(StringTransform);
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToKatakana;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToHiragana;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToHangul;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToArabic;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToHebrew;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToThai;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToCyrillic;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformLatinToGreek;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformToLatin;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformMandarinToLatin;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformHiraganaToKatakana;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformFullwidthToHalfwidth;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformToXMLHex;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformToUnicodeName;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformStripCombiningMarks;
FOUNDATION_EXPORT const NSStringTransform NSStringTransformStripDiacritics;

@interface NSString (NSStringExtensionMethods)

/* Parts of it. */
- (NSString *)substringFromIndex:(NSUInteger)from;
- (NSString *)substringToIndex:(NSUInteger)to;
- (NSString *)substringWithRange:(NSRange)range;
- (void)getCharacters:(unichar *)buffer range:(NSRange)range;
- (NSRange)rangeOfComposedCharacterSequenceAtIndex:(NSUInteger)index;
- (NSRange)rangeOfComposedCharacterSequencesForRange:(NSRange)range;

/* Comparing. */
- (BOOL)isEqualToString:(NSString *)other;
- (NSComparisonResult)compare:(NSString *)other;
- (NSComparisonResult)compare:(NSString *)other options:(NSStringCompareOptions)options;
- (NSComparisonResult)compare:(NSString *)other options:(NSStringCompareOptions)options range:(NSRange)range;
- (NSComparisonResult)compare:(NSString *)other
                      options:(NSStringCompareOptions)options
                        range:(NSRange)range
                       locale:(nullable id)locale;
- (NSComparisonResult)caseInsensitiveCompare:(NSString *)other;
- (NSComparisonResult)localizedCompare:(NSString *)other;
- (NSComparisonResult)localizedCaseInsensitiveCompare:(NSString *)other;
- (NSComparisonResult)localizedStandardCompare:(NSString *)other;

/* Searching. */
- (BOOL)hasPrefix:(NSString *)prefix;
- (BOOL)hasSuffix:(NSString *)suffix;
- (NSString *)commonPrefixWithString:(NSString *)other options:(NSStringCompareOptions)options;
- (BOOL)containsString:(NSString *)other;
- (BOOL)localizedCaseInsensitiveContainsString:(NSString *)other;
- (BOOL)localizedStandardContainsString:(NSString *)other;
- (NSRange)localizedStandardRangeOfString:(NSString *)other;
- (NSRange)rangeOfString:(NSString *)other;
- (NSRange)rangeOfString:(NSString *)other options:(NSStringCompareOptions)options;
- (NSRange)rangeOfString:(NSString *)other options:(NSStringCompareOptions)options range:(NSRange)range;
- (NSRange)rangeOfString:(NSString *)other
                 options:(NSStringCompareOptions)options
                   range:(NSRange)range
                  locale:(nullable NSLocale *)locale;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet *)set;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet *)set options:(NSStringCompareOptions)options;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet *)set options:(NSStringCompareOptions)options range:(NSRange)range;

/* Making another string of it. */
- (NSString *)stringByAppendingString:(NSString *)other;
- (NSString *)stringByAppendingFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
- (NSString *)stringByPaddingToLength:(NSUInteger)length
                           withString:(NSString *)padding
                      startingAtIndex:(NSUInteger)start NS_SWIFT_NAME(padding(toLength:withPad:startingAt:));
- (NSString *)stringByTrimmingCharactersInSet:(NSCharacterSet *)set;
- (NSString *)stringByFoldingWithOptions:(NSStringCompareOptions)options locale:(nullable NSLocale *)locale;
- (NSString *)stringByReplacingOccurrencesOfString:(NSString *)target
                                        withString:(NSString *)replacement
                                           options:(NSStringCompareOptions)options
                                             range:(NSRange)range;
- (NSString *)stringByReplacingOccurrencesOfString:(NSString *)target withString:(NSString *)replacement;
- (NSString *)stringByReplacingCharactersInRange:(NSRange)range withString:(NSString *)replacement;
- (nullable NSString *)stringByApplyingTransform:(NSStringTransform)transform reverse:(BOOL)reverse;

/* Upper and lower case, by Unicode's rules or a locale's. */
@property (readonly, copy) NSString *uppercaseString __attribute__((__swift_name__("uppercased")));
@property (readonly, copy) NSString *lowercaseString __attribute__((__swift_name__("lowercased")));
@property (readonly, copy) NSString *capitalizedString __attribute__((__swift_name__("capitalized")));
@property (readonly, copy) NSString *localizedUppercaseString;
@property (readonly, copy) NSString *localizedLowercaseString;
@property (readonly, copy) NSString *localizedCapitalizedString;
- (NSString *)uppercaseStringWithLocale:(nullable NSLocale *)locale NS_SWIFT_NAME(uppercased(with:));
- (NSString *)lowercaseStringWithLocale:(nullable NSLocale *)locale NS_SWIFT_NAME(lowercased(with:));
- (NSString *)capitalizedStringWithLocale:(nullable NSLocale *)locale NS_SWIFT_NAME(capitalized(with:));

/* Unicode's normalization forms D, KD, C and KC. */
@property (readonly, copy) NSString *decomposedStringWithCanonicalMapping;
@property (readonly, copy) NSString *decomposedStringWithCompatibilityMapping;
@property (readonly, copy) NSString *precomposedStringWithCanonicalMapping;
@property (readonly, copy) NSString *precomposedStringWithCompatibilityMapping;

/* The number it begins with, or zero. */
@property (readonly) double doubleValue;
@property (readonly) float floatValue;
@property (readonly) int intValue;
@property (readonly) NSInteger integerValue;
@property (readonly) long long longLongValue;
@property (readonly) BOOL boolValue;

/* Dividing it. */
- (NSArray<NSString *> *)componentsSeparatedByString:(NSString *)separator NS_SWIFT_NAME(components(separatedBy:));
- (NSArray<NSString *> *)componentsSeparatedByCharactersInSet:(NSCharacterSet *)separators
    NS_SWIFT_NAME(components(separatedBy:));
- (void)getLineStart:(nullable NSUInteger *)start
                 end:(nullable NSUInteger *)end
         contentsEnd:(nullable NSUInteger *)contentsEnd
            forRange:(NSRange)range;
- (NSRange)lineRangeForRange:(NSRange)range NS_SWIFT_NAME(lineRange(for:));
- (void)getParagraphStart:(nullable NSUInteger *)start
                      end:(nullable NSUInteger *)end
              contentsEnd:(nullable NSUInteger *)contentsEnd
                 forRange:(NSRange)range;
- (NSRange)paragraphRangeForRange:(NSRange)range NS_SWIFT_NAME(paragraphRange(for:));
- (void)enumerateSubstringsInRange:(NSRange)range
                           options:(NSStringEnumerationOptions)options
                        usingBlock:(void (^)(NSString *_Nullable substring, NSRange substringRange,
                                             NSRange enclosingRange, BOOL *stop))block;
- (void)enumerateLinesUsingBlock:(void (^)(NSString *line, BOOL *stop))block;

/* Its bytes in an encoding. */
@property (nullable, readonly) const char *UTF8String NS_RETURNS_INNER_POINTER;
@property (readonly) NSStringEncoding fastestEncoding;
@property (readonly) NSStringEncoding smallestEncoding;
- (nullable NSData *)dataUsingEncoding:(NSStringEncoding)encoding allowLossyConversion:(BOOL)lossy
    NS_SWIFT_NAME(data(using:allowLossyConversion:));
- (nullable NSData *)dataUsingEncoding:(NSStringEncoding)encoding NS_SWIFT_NAME(data(using:));
- (BOOL)canBeConvertedToEncoding:(NSStringEncoding)encoding NS_SWIFT_NAME(canBeConverted(to:));
- (nullable const char *)cStringUsingEncoding:(NSStringEncoding)encoding NS_RETURNS_INNER_POINTER
    NS_SWIFT_NAME(cString(using:));
- (BOOL)getCString:(char *)buffer maxLength:(NSUInteger)size encoding:(NSStringEncoding)encoding;
- (BOOL)getBytes:(nullable void *)buffer
         maxLength:(NSUInteger)size
        usedLength:(nullable NSUInteger *)used
          encoding:(NSStringEncoding)encoding
           options:(NSStringEncodingConversionOptions)options
             range:(NSRange)range
    remainingRange:(nullable NSRangePointer)remaining
    NS_SWIFT_NAME(getBytes(_:maxLength:usedLength:encoding:options:range:remaining:));
- (NSUInteger)maximumLengthOfBytesUsingEncoding:(NSStringEncoding)encoding NS_SWIFT_NAME(maximumLengthOfBytes(using:));
- (NSUInteger)lengthOfBytesUsingEncoding:(NSStringEncoding)encoding NS_SWIFT_NAME(lengthOfBytes(using:));

/* Encodings: a list that ends with zero, C strings' own, and names. */
@property (class, readonly) const NSStringEncoding *availableStringEncodings;
@property (class, readonly) NSStringEncoding defaultCStringEncoding;
+ (NSString *)localizedNameOfStringEncoding:(NSStringEncoding)encoding NS_SWIFT_NAME(localizedName(of:));

@property (readonly) NSUInteger hash;
@property (readonly, copy) NSString *description;

/* Making a string. */
+ (instancetype)string;
+ (instancetype)stringWithString:(NSString *)string;
+ (instancetype)stringWithCharacters:(const unichar *)characters length:(NSUInteger)length;
+ (nullable instancetype)stringWithUTF8String:(const char *)bytes;
+ (instancetype)stringWithFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
+ (instancetype)localizedStringWithFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
+ (nullable instancetype)stringWithCString:(const char *)bytes encoding:(NSStringEncoding)encoding;
- (instancetype)initWithString:(NSString *)string;
- (instancetype)initWithCharacters:(const unichar *)characters length:(NSUInteger)length;
- (instancetype)initWithCharactersNoCopy:(unichar *)characters
                                  length:(NSUInteger)length
                            freeWhenDone:(BOOL)frees;
- (instancetype)initWithCharactersNoCopy:(unichar *)characters
                                  length:(NSUInteger)length
                             deallocator:(void (^_Nullable)(unichar *characters, NSUInteger length))deallocator;
- (nullable instancetype)initWithUTF8String:(const char *)bytes;
- (nullable instancetype)initWithCString:(const char *)bytes encoding:(NSStringEncoding)encoding;
- (nullable instancetype)initWithData:(NSData *)data encoding:(NSStringEncoding)encoding;
- (nullable instancetype)initWithBytes:(const void *)bytes
                                length:(NSUInteger)length
                              encoding:(NSStringEncoding)encoding;
- (nullable instancetype)initWithBytesNoCopy:(void *)bytes
                                      length:(NSUInteger)length
                                    encoding:(NSStringEncoding)encoding
                                freeWhenDone:(BOOL)frees;
- (nullable instancetype)initWithBytesNoCopy:(void *)bytes
                                      length:(NSUInteger)length
                                    encoding:(NSStringEncoding)encoding
                                 deallocator:(void (^_Nullable)(void *bytes, NSUInteger length))deallocator;
- (instancetype)initWithFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
- (instancetype)initWithFormat:(NSString *)format arguments:(va_list)arguments NS_FORMAT_FUNCTION(1, 0);
- (instancetype)initWithFormat:(NSString *)format locale:(nullable id)locale, ... NS_FORMAT_FUNCTION(1, 3);
- (instancetype)initWithFormat:(NSString *)format
                        locale:(nullable id)locale
                     arguments:(va_list)arguments NS_FORMAT_FUNCTION(1, 0);

/* Files. The encoding is the caller's, or found by reading. */
+ (nullable instancetype)stringWithContentsOfURL:(NSURL *)url
                                        encoding:(NSStringEncoding)encoding
                                           error:(NSError **)error;
+ (nullable instancetype)stringWithContentsOfFile:(NSString *)path
                                         encoding:(NSStringEncoding)encoding
                                            error:(NSError **)error;
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url
                                      encoding:(NSStringEncoding)encoding
                                         error:(NSError **)error;
- (nullable instancetype)initWithContentsOfFile:(NSString *)path
                                       encoding:(NSStringEncoding)encoding
                                          error:(NSError **)error;
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url
                                  usedEncoding:(nullable NSStringEncoding *)encoding
                                         error:(NSError **)error;
- (nullable instancetype)initWithContentsOfFile:(NSString *)path
                                   usedEncoding:(nullable NSStringEncoding *)encoding
                                          error:(NSError **)error;
- (BOOL)writeToURL:(NSURL *)url
        atomically:(BOOL)atomically
          encoding:(NSStringEncoding)encoding
             error:(NSError **)error;
- (BOOL)writeToFile:(NSString *)path
         atomically:(BOOL)atomically
           encoding:(NSStringEncoding)encoding
              error:(NSError **)error;

@end

FOUNDATION_EXPORT
@interface NSMutableString : NSString
/* The one method a subclass must add. */
- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)string;
@end

@interface NSMutableString (NSMutableStringExtensionMethods)
- (void)insertString:(NSString *)string atIndex:(NSUInteger)index;
- (void)deleteCharactersInRange:(NSRange)range;
- (void)appendString:(NSString *)string;
- (void)appendFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
- (void)setString:(NSString *)string;
/* How many were replaced. */
- (NSUInteger)replaceOccurrencesOfString:(NSString *)target
                              withString:(NSString *)replacement
                                 options:(NSStringCompareOptions)options
                                   range:(NSRange)range;
- (NSMutableString *)initWithCapacity:(NSUInteger)capacity;
+ (NSMutableString *)stringWithCapacity:(NSUInteger)capacity;
@end

/* Finding the encoding of text that does not say what it is. */
typedef NSString *NSStringEncodingDetectionOptionsKey NS_TYPED_ENUM;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionSuggestedEncodingsKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionDisallowedEncodingsKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionUseOnlySuggestedEncodingsKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionAllowLossyKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionFromWindowsKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionLossySubstitutionKey;
FOUNDATION_EXPORT const NSStringEncodingDetectionOptionsKey NSStringEncodingDetectionLikelyLanguageKey;

@interface NSString (NSStringEncodingDetection)
/* 0 when none fits; the text is given back too. */
+ (NSStringEncoding)stringEncodingForData:(NSData *)data
                          encodingOptions:(nullable NSDictionary<NSStringEncodingDetectionOptionsKey, id> *)options
                          convertedString:(NSString *_Nullable *_Nullable)string
                      usedLossyConversion:(nullable BOOL *)usedLossyConversion;
@end

@interface NSString (NSExtendedStringPropertyListParsing)
/* The property list it is the text of. */
- (id)propertyList;
- (nullable NSDictionary *)propertyListFromStringsFileFormat;
@end

/* What the compiler knows a constant string as. While a program runs, the
 * class of @"" is a private one. */
@interface NSSimpleCString : NSString
@end
@interface NSConstantString : NSSimpleCString
@end

NS_ASSUME_NONNULL_END

#endif
