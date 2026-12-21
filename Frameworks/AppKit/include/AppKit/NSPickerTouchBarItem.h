#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSImage, NSColor;
#if TARGET_OS_IPHONE
@class UIImage, UIColor;
#endif

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that offers a row of options, each a label or an
/// image, and sends its action when the choice changes.
API_AVAILABLE(macos(10.15), ios(13.0))
@interface NSPickerTouchBarItem : NSTouchBarItem
/// Whether the options show in a row or behind a single button.
@property NSPickerTouchBarItemControlRepresentation controlRepresentation;
/// The words on the button shown when the options are collapsed.
@property (copy) NSString *collapsedRepresentationLabel;
#if !TARGET_OS_IPHONE
/// The image on the button shown when the options are collapsed.
@property (nullable, strong) NSImage *collapsedRepresentationImage;
#else
/// The image on the button shown when the options are collapsed.
@property (nullable, strong) UIImage *collapsedRepresentationImage;
#endif
/// The chosen option; -1 for none.
@property NSInteger selectedIndex;
#if !TARGET_OS_IPHONE
/// The colour a chosen option is marked with; the standard one when nil.
@property (nullable, copy) NSColor *selectionColor;
#else
/// The colour a chosen option is marked with; the standard one when nil.
@property (nullable, copy) UIColor *selectionColor;
#endif
/// Whether one option, any number of them, or none stays chosen.
@property NSPickerTouchBarItemSelectionMode selectionMode;
/// How many options there are; new ones are blank.
@property NSInteger numberOfOptions;
#if !TARGET_OS_IPHONE
/// Shows an image for an option.
- (void)setImage:(nullable NSImage *)image atIndex:(NSInteger)index;
/// The image of an option.
- (nullable NSImage *)imageAtIndex:(NSInteger)index;
#else
/// Shows an image for an option.
- (void)setImage:(nullable UIImage *)image atIndex:(NSInteger)index;
/// The image of an option.
- (nullable UIImage *)imageAtIndex:(NSInteger)index;
#endif
/// Shows a label for an option.
- (void)setLabel:(NSString *)label atIndex:(NSInteger)index;
/// The label of an option.
- (nullable NSString *)labelAtIndex:(NSInteger)index;
/// The object the action is sent to; not kept alive by the item.
@property (nullable, weak) id target;
/// The message sent when the choice changes.
@property (nullable) SEL action;
/// Whether the picker can be used.
@property (getter=isEnabled) BOOL enabled;
/// Makes one option usable or not.
- (void)setEnabled:(BOOL)enabled atIndex:(NSInteger)index;
/// Whether an option can be chosen; no for an option that is not there.
- (BOOL)isEnabledAtIndex:(NSInteger)index;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
@end

/// The ways of making pickers.
@interface NSPickerTouchBarItem (NSPickerTouchBarItemFactories)
/// A picker whose options are the labels given.
+ (instancetype)pickerTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier labels:(NSArray<NSString *> *)labels selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action;
#if !TARGET_OS_IPHONE
/// A picker whose options are the images given.
+ (instancetype)pickerTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier images:(NSArray<NSImage *> *)images selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action;
#else
/// A picker whose options are the images given.
+ (instancetype)pickerTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier images:(NSArray<UIImage *> *)images selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action;
#endif
@end

NS_ASSUME_NONNULL_END
