#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSColor, NSImage;
#if TARGET_OS_IPHONE
@class UIColor, UIImage;
#endif

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows a button with a title, an image or both,
/// and sends its action when pressed.
API_AVAILABLE(macos(10.15), ios(13.0))
@interface NSButtonTouchBarItem : NSTouchBarItem
/// The button's title; empty unless set.
@property (copy) NSString *title;
#if !TARGET_OS_IPHONE
/// The button's image; none unless set.
@property (nullable, strong) NSImage *image;
/// The colour of the button's bezel; the standard one when nil.
@property (nullable, copy) NSColor *bezelColor;
#else
/// The button's image; none unless set.
@property (nullable, strong) UIImage *image;
/// The colour of the button's bezel; the standard one when nil.
@property (nullable, copy) UIColor *bezelColor;
#endif
/// The object the action is sent to; not kept alive by the item.
@property (nullable, weak) id target;
/// The message sent when the button is pressed.
@property (nullable) SEL action;
/// Whether the button can be pressed.
@property (getter=isEnabled) BOOL enabled;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
@end

/// The ways of making button items.
@interface NSButtonTouchBarItem (NSButtonTouchBarItemFactories)
/// A button item with a title.
+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier title:(NSString *)title target:(nullable id)target action:(nullable SEL)action;
#if !TARGET_OS_IPHONE
/// A button item with an image.
+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier image:(NSImage *)image target:(nullable id)target action:(nullable SEL)action;
/// A button item with a title and an image.
+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier title:(NSString *)title image:(NSImage *)image target:(nullable id)target action:(nullable SEL)action;
#else
/// A button item with an image.
+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier image:(UIImage *)image target:(nullable id)target action:(nullable SEL)action;
/// A button item with a title and an image.
+ (instancetype)buttonTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier title:(NSString *)title image:(UIImage *)image target:(nullable id)target action:(nullable SEL)action;
#endif
@end

NS_ASSUME_NONNULL_END
