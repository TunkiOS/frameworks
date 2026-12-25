#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFont, UIColor, UIFontPickerViewControllerConfiguration;
@protocol UITextFormattingViewControllerDelegate;

/// The name of one control of the formatting panel.
typedef NSString * UITextFormattingViewControllerComponentKey NS_TYPED_ENUM NS_SWIFT_NAME(UITextFormattingViewController.ComponentKey) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);

/// The control that picks a formatting style.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFormattingStylesComponentKey NS_SWIFT_NAME(formattingStyles) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The controls for bold, italic, underline and strikethrough.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontAttributesComponentKey NS_SWIFT_NAME(fontAttributes) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that opens the font picker.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontPickerComponentKey NS_SWIFT_NAME(fontPicker) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that steps the font size up and down.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontSizeComponentKey NS_SWIFT_NAME(fontSize) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that sets the font size in points.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerFontPointSizeComponentKey NS_SWIFT_NAME(fontPointSize) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control for text alignment.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextAlignmentComponentKey NS_SWIFT_NAME(textAlignment) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control for text alignment, with justification.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextAlignmentAndJustificationComponentKey NS_SWIFT_NAME(textAlignmentAndJustification) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that changes indentation.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextIndentationComponentKey NS_SWIFT_NAME(textIndentation) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control for line height.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerLineHeightComponentKey NS_SWIFT_NAME(lineHeight) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that picks a list style.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerListStylesComponentKey NS_SWIFT_NAME(listStyles) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that picks the text color.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerTextColorComponentKey NS_SWIFT_NAME(textColor) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that turns highlighting on and off.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerHighlightComponentKey NS_SWIFT_NAME(highlight) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);
/// The control that picks a highlight color.
extern UITextFormattingViewControllerComponentKey const UITextFormattingViewControllerHighlightPickerComponentKey NS_SWIFT_NAME(highlightPicker) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);

/// How large a control of the formatting panel is asked to be.
typedef NS_ENUM(NSInteger, UITextFormattingViewControllerComponentSize) {
    /// The size the panel picks.
    UITextFormattingViewControllerComponentSizeAutomatic = 0,
    /// The smallest size.
    UITextFormattingViewControllerComponentSizeMini = 1,
    /// A small size.
    UITextFormattingViewControllerComponentSizeSmall = 2,
    /// The regular size.
    UITextFormattingViewControllerComponentSizeRegular = 3,
    /// A large size.
    UITextFormattingViewControllerComponentSizeLarge = 4,
    /// The largest size.
    UITextFormattingViewControllerComponentSizeExtraLarge = 5,
} NS_SWIFT_NAME(UITextFormattingViewController.ComponentSize) API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos);

/// One control of the formatting panel, named by its key, at a preferred size.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextFormattingViewController.Component)
@interface UITextFormattingViewControllerComponent : NSObject <NSCopying, NSSecureCoding>
/// The key of the control.
@property (nonatomic, readonly) UITextFormattingViewControllerComponentKey componentKey;
/// The size asked for.
@property (nonatomic, readonly) UITextFormattingViewControllerComponentSize preferredSize;
/// A component of a key at a size.
- (instancetype)initWithComponentKey:(UITextFormattingViewControllerComponentKey)componentKey preferredSize:(UITextFormattingViewControllerComponentSize)preferredSize NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// Controls shown together in one row of the formatting panel.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextFormattingViewController.ComponentGroup)
@interface UITextFormattingViewControllerComponentGroup : NSObject <NSCopying, NSSecureCoding>
/// The controls, in order.
@property (nonatomic, readonly, copy) NSArray<UITextFormattingViewControllerComponent *> *components;
/// A group of controls.
- (instancetype)initWithComponents:(NSArray<UITextFormattingViewControllerComponent *> *)components NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A named set of attributes the formatting panel offers, like a paragraph style.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT
@interface UITextFormattingViewControllerFormattingStyle : NSObject <NSCopying, NSSecureCoding>
/// The key the style is known by.
@property (nonatomic, nonnull, readonly, copy) NSString *styleKey;
/// The name shown for the style.
@property (nonatomic, nonnull, readonly, copy) NSString *title;
/// The attributes the style applies.
@property (nonatomic, nonnull, readonly, copy) NSDictionary<NSAttributedStringKey, id> *attributes;
/// A style of a key, a name and attributes.
- (instancetype)initWithStyleKey:(NSString *)styleKey title:(NSString *)string attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes;
@end

/// What the formatting panel shows: its groups of controls, its styles and its font picker's configuration.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextFormattingViewController.Configuration)
@interface UITextFormattingViewControllerConfiguration : NSObject <NSCopying, NSSecureCoding>
/// The groups of controls, in order.
@property (nonatomic, readonly, copy) NSArray<UITextFormattingViewControllerComponentGroup *> *groups;
/// The styles offered, if any.
@property (nonatomic, nullable, copy) NSArray<UITextFormattingViewControllerFormattingStyle *> *formattingStyles NS_REFINED_FOR_SWIFT;
/// The configuration of the font picker the panel opens, if any.
@property (nonatomic, nullable, copy) UIFontPickerViewControllerConfiguration *fontPickerConfiguration;
/// The standard groups: styles, font attributes, font, font size and color, alignment and lists.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A configuration of groups.
- (instancetype)initWithGroups:(NSArray<UITextFormattingViewControllerComponentGroup *> *)groups;
@end

/// The formatting of the selected text, which the panel shows as current.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT
@interface UITextFormattingViewControllerFormattingDescriptor : NSObject <NSCopying, NSSecureCoding>
/// Formatting with nothing set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The formatting of a range of an attributed string.
- (instancetype)initWithString:(NSAttributedString *)string range:(NSRange)range;
/// The formatting of a set of attributes.
- (instancetype)initWithAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes;
/// The fonts in the text.
@property (nonatomic, nullable, copy) NSArray<UIFont *> *fonts;
/// The colors of the text.
@property (nonatomic, nullable, copy) NSArray<UIColor *> *textColors;
/// The height of a line, 0 for the font's own.
@property (nonatomic) CGFloat lineHeight;
/// Whether any of the text is underlined.
@property (nonatomic) BOOL underlinePresent;
/// Whether any of the text is struck through.
@property (nonatomic) BOOL strikethroughPresent;
/// The alignments of the text's paragraphs.
@property (nonatomic, copy) NSSet<NSString *> *textAlignments;
/// The kinds of list the text is in.
@property (nonatomic, copy) NSSet<NSString *> *textLists;
/// The highlights of the text.
@property (nonatomic, copy) NSSet<NSString *> *highlights;
/// The key of the style the text has, if any.
@property (nonatomic, nullable, copy) NSString *formattingStyleKey;
@end

/// The panel of text formatting controls. It is a view controller with an empty view here; the controls are not drawn.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITextFormattingViewController : UIViewController
/// What the panel shows.
@property (nonatomic, readonly, copy) UITextFormattingViewControllerConfiguration *configuration;
/// The formatting the panel shows as current.
@property (nonatomic, nullable, copy) UITextFormattingViewControllerFormattingDescriptor *formattingDescriptor NS_REFINED_FOR_SWIFT;
/// Told of the changes asked for in the panel.
@property (nullable, nonatomic, weak) id<UITextFormattingViewControllerDelegate> delegate NS_REFINED_FOR_SWIFT;
/// A panel of the standard configuration.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
/// A panel of a configuration.
- (instancetype)initWithConfiguration:(UITextFormattingViewControllerConfiguration *)configuration NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
