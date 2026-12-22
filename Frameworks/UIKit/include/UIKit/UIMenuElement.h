#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// Whether a menu element shows a check mark: off, on, or mixed.
typedef NS_ENUM(NSInteger, UIMenuElementState) {
    UIMenuElementStateOff,
    UIMenuElementStateOn,
    UIMenuElementStateMixed
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuElement.State);

/// How a menu element behaves and looks.
typedef NS_OPTIONS(NSUInteger, UIMenuElementAttributes) {
    /// The element can't be chosen.
    UIMenuElementAttributesDisabled = 1 << 0,
    /// The element destroys something, and is drawn to warn of it.
    UIMenuElementAttributesDestructive = 1 << 1,
    /// The element is left out of the menu.
    UIMenuElementAttributesHidden = 1 << 2,
    /// Choosing the element leaves the menu open.
    UIMenuElementAttributesKeepsMenuPresented API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) = 1 << 3
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuElement.Attributes);

/// Whether holding down a menu element's keys performs it again and again.
typedef NS_ENUM(NSInteger, UIMenuElementRepeatBehavior) {
    /// The menu decides.
    UIMenuElementRepeatBehaviorAutomatic = 0,
    /// The element repeats.
    UIMenuElementRepeatBehaviorRepeatable,
    /// The element is performed once.
    UIMenuElementRepeatBehaviorNonRepeatable,
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuElement.RepeatBehavior);

/// Whether a menu element shows its image.
typedef NS_ENUM(NSInteger, UIMenuElementImageVisibility) {
    /// The menu decides.
    UIMenuElementImageVisibilityAutomatic = 0,
    /// The image is shown.
    UIMenuElementImageVisibilityVisible = 1,
    /// The image is left out.
    UIMenuElementImageVisibilityHidden = 2,
} API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuElement.ImageVisibility);

/// Something a menu shows: the common base of actions, commands and menus.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos)
@interface UIMenuElement : NSObject <NSCopying, NSSecureCoding>

/// Makes an element with an empty title; subclasses give it more.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading an element from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The text the element shows.
@property (nonatomic, readonly) NSString *title;
/// A second line of text under the title.
@property (nonatomic, nullable, copy) NSString *subtitle API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// The picture next to the title.
@property (nonatomic, nullable, readonly) UIImage *image;
/// Whether the image is shown.
@property (nonatomic) UIMenuElementImageVisibility preferredImageVisibility API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos);
/// Called when the element is highlighted in a menu or stops being so.
@property (nonatomic, copy, nullable) void (^highlightStateUpdateHandler)(UIMenuElement *element, BOOL isHighlighted) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
