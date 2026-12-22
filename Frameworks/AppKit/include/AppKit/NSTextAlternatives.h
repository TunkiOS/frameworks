#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A string together with other strings that could stand in its place, such
/// as the candidates of dictation. It is kept as the value of an attribute of
/// the text it covers.
API_UNAVAILABLE(macCatalyst) @interface NSTextAlternatives : NSObject <NSSecureCoding>
/// Makes alternatives for the primary string.
- (nonnull instancetype)initWithPrimaryString:(nonnull NSString *)primaryString alternativeStrings:(nonnull NSArray<NSString *> *)alternativeStrings API_UNAVAILABLE(macCatalyst);
/// The string shown in the text.
@property(readonly, copy) NSString * _Nonnull primaryString API_UNAVAILABLE(macCatalyst);
/// The strings that could replace it.
@property(readonly, copy) NSArray<NSString *> * _Nonnull alternativeStrings API_UNAVAILABLE(macCatalyst);
/// Tells observers that the user picked one of the alternatives: posts the selected-alternative notification with the string under "NSAlternativeString".
- (void)noteSelectedAlternativeString:(nonnull NSString *)alternativeString API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
