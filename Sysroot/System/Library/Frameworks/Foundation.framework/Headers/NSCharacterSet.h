/* Sets of Unicode's characters. See NSCharacterSet and
 * NSMutableCharacterSet in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_CHARACTERSET_H
#define _SYSROOT_NS_CHARACTERSET_H

#include <CoreFoundation/CFCharacterSet.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>
#include <Foundation/NSString.h>

@class NSData;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("CharacterSet")
@interface NSCharacterSet : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/* By Unicode's general categories. */
@property (readonly, class, copy) NSCharacterSet *controlCharacterSet
    __attribute__((__swift_name__("controlCharacters")));
@property (readonly, class, copy) NSCharacterSet *whitespaceCharacterSet __attribute__((__swift_name__("whitespaces")));
@property (readonly, class, copy) NSCharacterSet *whitespaceAndNewlineCharacterSet
    __attribute__((__swift_name__("whitespacesAndNewlines")));
@property (readonly, class, copy) NSCharacterSet *newlineCharacterSet __attribute__((__swift_name__("newlines")));
@property (readonly, class, copy) NSCharacterSet *decimalDigitCharacterSet
    __attribute__((__swift_name__("decimalDigits")));
@property (readonly, class, copy) NSCharacterSet *letterCharacterSet __attribute__((__swift_name__("letters")));
@property (readonly, class, copy) NSCharacterSet *lowercaseLetterCharacterSet
    __attribute__((__swift_name__("lowercaseLetters")));
@property (readonly, class, copy) NSCharacterSet *uppercaseLetterCharacterSet
    __attribute__((__swift_name__("uppercaseLetters")));
@property (readonly, class, copy) NSCharacterSet *capitalizedLetterCharacterSet
    __attribute__((__swift_name__("capitalizedLetters")));
@property (readonly, class, copy) NSCharacterSet *alphanumericCharacterSet
    __attribute__((__swift_name__("alphanumerics")));
@property (readonly, class, copy) NSCharacterSet *punctuationCharacterSet
    __attribute__((__swift_name__("punctuationCharacters")));
@property (readonly, class, copy) NSCharacterSet *symbolCharacterSet __attribute__((__swift_name__("symbols")));
@property (readonly, class, copy) NSCharacterSet *nonBaseCharacterSet
    __attribute__((__swift_name__("nonBaseCharacters")));
@property (readonly, class, copy) NSCharacterSet *decomposableCharacterSet
    __attribute__((__swift_name__("decomposables")));
@property (readonly, class, copy) NSCharacterSet *illegalCharacterSet
    __attribute__((__swift_name__("illegalCharacters")));

/* Of a range of code points, a string's characters, or a bitmap: a bit for
 * each code point of a plane, the lowest first. */
+ (NSCharacterSet *)characterSetWithRange:(NSRange)range;
+ (NSCharacterSet *)characterSetWithCharactersInString:(NSString *)string;
+ (NSCharacterSet *)characterSetWithBitmapRepresentation:(NSData *)bitmap;
+ (nullable NSCharacterSet *)characterSetWithContentsOfFile:(NSString *)path;
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) NSData *bitmapRepresentation;

- (BOOL)characterIsMember:(unichar)character;
- (BOOL)longCharacterIsMember:(UTF32Char)character;
- (BOOL)hasMemberInPlane:(uint8_t)plane NS_SWIFT_NAME(hasMemberInPlane(_:));
- (BOOL)isSupersetOfSet:(NSCharacterSet *)other;
@property (readonly, copy) NSCharacterSet *invertedSet;

@end

FOUNDATION_EXPORT
@interface NSMutableCharacterSet : NSCharacterSet <NSCopying, NSMutableCopying, NSSecureCoding>

- (void)addCharactersInRange:(NSRange)range;
- (void)addCharactersInString:(NSString *)string;
- (void)removeCharactersInRange:(NSRange)range;
- (void)removeCharactersInString:(NSString *)string;
- (void)formUnionWithCharacterSet:(NSCharacterSet *)other;
- (void)formIntersectionWithCharacterSet:(NSCharacterSet *)other;
- (void)invert;

/* The constructors again, for sets that change. */
+ (NSMutableCharacterSet *)characterSetWithRange:(NSRange)range;
+ (NSMutableCharacterSet *)characterSetWithCharactersInString:(NSString *)string;
+ (NSMutableCharacterSet *)characterSetWithBitmapRepresentation:(NSData *)bitmap;
+ (nullable NSMutableCharacterSet *)characterSetWithContentsOfFile:(NSString *)path;

@end

NS_ASSUME_NONNULL_END

#endif
