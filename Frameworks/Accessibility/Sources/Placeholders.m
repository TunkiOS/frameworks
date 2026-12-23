// Placeholder bodies for what Accessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Accessibility/Accessibility.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Accessibility: %s is not implemented\n", name);
    abort();
}

NSString * _Nonnull AXNameFromColor(CGColorRef _Nonnull color) { Stop(__func__); }

@implementation AXBrailleMap
- (CGSize)dimensions { Stop(__func__); }
- (void)setHeight:(float)status atPoint:(CGPoint)point { Stop(__func__); }
- (float)heightAtPoint:(CGPoint)point { Stop(__func__); }
- (void)presentImage:(nonnull CGImageRef)image { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AXBrailleTable
- (NSString *)identifier { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)providerIdentifier { Stop(__func__); }
- (NSString *)localizedProviderName { Stop(__func__); }
- (NSString *)language { Stop(__func__); }
- (NSSet<NSLocale *> *)locales { Stop(__func__); }
- (BOOL)isEightDot { Stop(__func__); }
+ (nonnull NSSet<NSLocale *> *)supportedLocales { Stop(__func__); }
+ (nullable AXBrailleTable *)defaultTableForLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSSet<AXBrailleTable *> *)tablesForLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSSet<AXBrailleTable *> *)languageAgnosticTables { Stop(__func__); }
- (nullable instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation AXBrailleTranslationResult
- (NSString *)resultString { Stop(__func__); }
- (NSArray<NSNumber *> *)locationMap { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation AXBrailleTranslator
- (nonnull instancetype)initWithBrailleTable:(nonnull AXBrailleTable *)brailleTable { Stop(__func__); }
- (nonnull AXBrailleTranslationResult *)translatePrintText:(nonnull NSString *)printText { Stop(__func__); }
- (nonnull AXBrailleTranslationResult *)backTranslateBraille:(nonnull NSString *)braille { Stop(__func__); }
@end

