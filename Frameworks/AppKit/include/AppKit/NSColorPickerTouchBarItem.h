#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSColor, NSImage, NSColorList, NSColorSpace;
#if TARGET_OS_IPHONE
@class UIColor, UIImage;
#endif

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows a button which opens a strip of colours to
/// pick from, and sends its action when the colour changes.
API_AVAILABLE(macos(10.12.2), ios(13.0))
@interface NSColorPickerTouchBarItem : NSTouchBarItem
#if !TARGET_OS_IPHONE
/// The colour picked; black unless set.
@property (copy) NSColor *color;
#else
/// The colour picked; black unless set.
@property (copy) UIColor *color;
#endif
/// Whether the strip offers transparency.
@property BOOL showsAlpha;
/// The colour spaces a picked colour may be in; any when nil.
@property (copy, nullable) NSArray<NSColorSpace *> *allowedColorSpaces API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, macCatalyst);
/// The colours offered; the standard list when set to nil.
@property (strong, null_resettable) NSColorList *colorList API_UNAVAILABLE(ios, macCatalyst);
/// The name the customization palette shows; "Color Picker" until set.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
/// The object the action is sent to; not kept alive by the item.
@property (weak, nullable) id target;
/// The message sent when the colour changes.
@property (nullable) SEL action;
/// Whether the picker can be used.
@property (getter=isEnabled) BOOL enabled;
@end

/// The ways of making color pickers.
@interface NSColorPickerTouchBarItem (NSColorPickerTouchBarItemFactories)
/// A picker whose button shows the colour picked.
+ (instancetype)colorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier;
/// A picker whose button shows a letter in the colour picked, for text.
+ (instancetype)textColorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier;
/// A picker whose button shows a pen stroke in the colour picked.
+ (instancetype)strokeColorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier;
#if !TARGET_OS_IPHONE
/// A picker whose button shows the image given.
+ (instancetype)colorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier buttonImage:(NSImage *)image;
#else
/// A picker whose button shows the image given.
+ (instancetype)colorPickerWithIdentifier:(NSTouchBarItemIdentifier)identifier buttonImage:(UIImage *)image;
#endif
@end

NS_ASSUME_NONNULL_END
