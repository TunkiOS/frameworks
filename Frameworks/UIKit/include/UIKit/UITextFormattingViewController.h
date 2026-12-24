#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFont, UIColor, UIFontPickerViewControllerConfiguration;
@protocol UITextFormattingViewControllerDelegate;

/// One control of the formatting panel, named by its key, at a preferred size.
API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextFormattingViewController.Component)
@interface UITextFormattingViewControllerComponent : NSObject <NSCopying, NSSecureCoding>
/// The key of the control.
@property (nonatomic, readonly) NSString *componentKey;
/// The size asked for, a UITextFormattingViewControllerComponentSize.
@property (nonatomic, readonly) NSInteger preferredSize;
/// A component of a key at a size.
- (instancetype)initWithComponentKey:(NSString *)componentKey preferredSize:(NSInteger)preferredSize NS_DESIGNATED_INITIALIZER;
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
