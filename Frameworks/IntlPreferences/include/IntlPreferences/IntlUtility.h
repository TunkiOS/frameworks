// Written for this project: Apple publishes no header for it. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Knows how languages and places write.
@interface IntlUtility : NSObject

/// The one that everybody can use.
+ (IntlUtility *)sharedIntlUtility NS_SWIFT_NAME(shared());

/// The digits a locale uses, by their Unicode name, such as `latn`. Those that its name asks for win.
+ (NSString *)numberingSystemForLocaleID:(nullable NSString *)localeID;
/// The same.
+ (NSString *)defaultNumberingSystemForLocaleID:(nullable NSString *)localeID;
/// All digits a locale uses, its own first.
+ (NSArray<NSString *> *)numberingSystemsForLocaleID:(nullable NSString *)localeID;

/// Whether a language, given without a region, is written from right to left.
- (BOOL)isBidiLanguage:(NSString *)language;

@end

NS_ASSUME_NONNULL_END
