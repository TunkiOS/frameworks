#import <Foundation/Foundation.h>
#import <UIKit/UIAccessibilityElement.h>
#import <UIKit/UIBarItem.h>
#import <UIKit/UIImage.h>
#import <UIKit/UIMenuElement.h>
#import <UIKit/UITab.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// An object that tests and tools can find by a name the user never hears.
@protocol UIAccessibilityIdentification <NSObject>
/// The name, nil until the program gives one. It is neither shown nor spoken.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIView (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the view by; it is not archived with the view.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIBarItem (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the item by; it is not archived with the item.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIImage (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the image by; images made from this one do not take it along.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIMenuElement (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the element by; copies have it too.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UITab (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the tab by, apart from the tab's own `identifier`.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIAccessibilityElement (UIAccessibility) <UIAccessibilityIdentification>
/// The name tests find the element by.
@property (nonatomic, copy, nullable) NSString *accessibilityIdentifier NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

@interface UIView (UIAccessibilityInvertColors)
/// Whether the view, a photo say, asks to be left as it is when the person inverts the screen's colors.
/// False by default. The answer is the view's own: subviews do not report it.
@property (nonatomic) BOOL accessibilityIgnoresInvertColors API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
