#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AXBrailleTable : NSObject <NSCopying, NSCoding>
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@property (readonly, nonatomic) NSString * _Nonnull providerIdentifier;
@property (readonly, nonatomic) NSString * _Nonnull localizedProviderName;
@property (readonly, nonatomic) NSString *language __attribute__((swift_private));
@property (readonly, nonatomic) NSSet<NSLocale *> * _Nonnull locales;
@property (readonly, nonatomic) BOOL isEightDot;
+ (nonnull NSSet<NSLocale *> *)supportedLocales;
+ (nullable AXBrailleTable *)defaultTableForLocale:(nonnull NSLocale *)locale;
+ (nonnull NSSet<AXBrailleTable *> *)tablesForLocale:(nonnull NSLocale *)locale;
+ (nonnull NSSet<AXBrailleTable *> *)languageAgnosticTables;
- (nullable instancetype)initWithIdentifier:(nonnull NSString *)identifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (NSSet);
int (nullable);
int (NSSet);
int (NSSet);
int (nullable);
int (id);
int (id);
#endif
#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AXBrailleTranslationResult : NSObject <NSCopying, NSCoding>
@property (readonly, nonatomic) NSString * _Nonnull resultString;
@property (readonly, nonatomic) NSArray<NSNumber *> *locationMap __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (id);
int (id);
#endif
#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AXBrailleTranslator : NSObject
- (nonnull instancetype)initWithBrailleTable:(nonnull AXBrailleTable *)brailleTable;
- (nonnull AXBrailleTranslationResult *)translatePrintText:(nonnull NSString *)printText;
- (nonnull AXBrailleTranslationResult *)backTranslateBraille:(nonnull NSString *)braille;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (AXBrailleTranslationResult);
int (AXBrailleTranslationResult);
int (id);
int (id);
#endif

#ifdef __cplusplus
}
#endif
