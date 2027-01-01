#import <UIKit/UIKit.h>

// Values that can be copied or archived on the system though the SDK does not declare it: their classes answer
// conformsToProtocol: with YES, so a program that checks (a collection that copies what it is given, a coder) treats
// them as such.
//
// QUIRK: these classes conform to NSCopying or NSSecureCoding without a declaration; observed with
// conformsToProtocol:, by copying and by archiving on Mac Catalyst 27.0, pinned by runClassCreationTests and
// runValueArchivingTests. Only the runtime learns of it here, as there: the headers and the Swift module say nothing.
//
// The methods are in the Swift sources, except for an image's copy. The compiler does not see them from here.
#pragma clang diagnostic ignored "-Wprotocol"

// An image does not change, so it is its own copy.
@interface UIImage (UndeclaredCopying) <NSCopying>
@end
@implementation UIImage (UndeclaredCopying)
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@interface UISceneActivationConditions (UndeclaredCopying) <NSCopying>
@end
@implementation UISceneActivationConditions (UndeclaredCopying)
@end

@interface UISceneActivationRequestOptions (UndeclaredCopying) <NSCopying>
@end
@implementation UISceneActivationRequestOptions (UndeclaredCopying)
@end

@interface UIWindowSceneActivationConfiguration (UndeclaredCopying) <NSCopying>
@end
@implementation UIWindowSceneActivationConfiguration (UndeclaredCopying)
@end

@interface UICollectionViewUpdateItem (UndeclaredCopying) <NSCopying>
@end
@implementation UICollectionViewUpdateItem (UndeclaredCopying)
@end

@interface UIUserNotificationSettings (UndeclaredConformances) <NSCopying, NSSecureCoding>
@end
@implementation UIUserNotificationSettings (UndeclaredConformances)
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0))
@interface UICornerRadius (UndeclaredCoding) <NSSecureCoding>
@end
@implementation UICornerRadius (UndeclaredCoding)
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0))
@interface UICornerConfiguration (UndeclaredCoding) <NSSecureCoding>
@end
@implementation UICornerConfiguration (UndeclaredCoding)
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0)) API_UNAVAILABLE(tvos)
@interface UIMenuSystemFindElementGroupConfiguration (UndeclaredCopying) <NSCopying>
@end
@implementation UIMenuSystemFindElementGroupConfiguration (UndeclaredCopying)
@end

// Classes that read and write archives themselves each say anew that they do so securely, as a secure coder asks for.
// A Swift override would add a symbol to what UIKit exports.
#define SecurelyCoded(Class) \
    @interface Class (SecureCoding) \
    @end \
    @implementation Class (SecureCoding) \
    + (BOOL)supportsSecureCoding { return YES; } \
    @end

SecurelyCoded(UIDeferredMenuElement)
SecurelyCoded(UINavigationBarAppearance)
SecurelyCoded(UITabBarAppearance)
SecurelyCoded(UIToolbarAppearance)
