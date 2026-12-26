/* Reading numbers and words out of a string, one after another. See
 * NSScanner in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_SCANNER_H
#define _SYSROOT_NS_SCANNER_H

#include <Foundation/NSObject.h>

@class NSCharacterSet, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(Scanner)
@interface NSScanner : NSObject <NSCopying>

- (instancetype)initWithString:(NSString *)string NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) NSString *string;
@property NSUInteger scanLocation;
/* What is passed over before each item: white space, at first. */
@property (nullable, copy) NSCharacterSet *charactersToBeSkipped;
@property BOOL caseSensitive;
@property (nullable, retain) id locale;

@end

/* Each says whether it found what it looks for and gives it. The place
 * moves on only then. */
@interface NSScanner (NSExtendedScanner)

- (BOOL)scanInt:(nullable int *)result NS_SWIFT_NAME(scanInt32(_:));
- (BOOL)scanInteger:(nullable NSInteger *)result NS_SWIFT_NAME(scanInt(_:));
- (BOOL)scanLongLong:(nullable long long *)result NS_SWIFT_NAME(scanInt64(_:));
- (BOOL)scanUnsignedLongLong:(nullable unsigned long long *)result;
- (BOOL)scanFloat:(nullable float *)result;
- (BOOL)scanDouble:(nullable double *)result;
- (BOOL)scanHexInt:(nullable unsigned *)result NS_SWIFT_NAME(scanHexInt32(_:));
- (BOOL)scanHexLongLong:(nullable unsigned long long *)result NS_SWIFT_NAME(scanHexInt64(_:));
- (BOOL)scanHexFloat:(nullable float *)result;
- (BOOL)scanHexDouble:(nullable double *)result;

- (BOOL)scanString:(NSString *)string intoString:(NSString *_Nullable *_Nullable)result
    NS_SWIFT_NAME(scanString(_:into:));
- (BOOL)scanCharactersFromSet:(NSCharacterSet *)set intoString:(NSString *_Nullable *_Nullable)result
    NS_SWIFT_NAME(scanCharacters(from:into:));
- (BOOL)scanUpToString:(NSString *)string intoString:(NSString *_Nullable *_Nullable)result
    NS_SWIFT_NAME(scanUpTo(_:into:));
- (BOOL)scanUpToCharactersFromSet:(NSCharacterSet *)set intoString:(NSString *_Nullable *_Nullable)result
    NS_SWIFT_NAME(scanUpToCharacters(from:into:));

@property (getter=isAtEnd, readonly) BOOL atEnd;

+ (instancetype)scannerWithString:(NSString *)string;
+ (id)localizedScannerWithString:(NSString *)string;

@end

NS_ASSUME_NONNULL_END

#endif
