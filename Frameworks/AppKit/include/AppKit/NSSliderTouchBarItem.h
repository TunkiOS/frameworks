#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>
#import <AppKit/NSUserInterfaceCompression.h>

@class NSSliderAccessory, NSSlider, NSView;

NS_ASSUME_NONNULL_BEGIN

/// The width of the room given to each of a slider item's accessories.
extern const NSSliderAccessoryWidth NSSliderAccessoryWidthDefault API_AVAILABLE(macos(10.12.2), ios(13.0));
/// A wider room for each accessory.
extern const NSSliderAccessoryWidth NSSliderAccessoryWidthWide API_AVAILABLE(macos(10.12.2), ios(13.0));

/// A touch bar item that shows a slider, with an optional label and an
/// accessory at either end.
API_AVAILABLE(macos(10.12.2), ios(13.0))
@interface NSSliderTouchBarItem : NSTouchBarItem
/// The view holding the label, slider and accessories.
@property (readonly, nonnull) NSView<NSUserInterfaceCompression> *view API_UNAVAILABLE(macCatalyst);
/// The slider shown.
@property (strong) NSSlider *slider API_UNAVAILABLE(macCatalyst);
/// The slider's value.
@property double doubleValue API_AVAILABLE(macos(10.15), ios(13.0));
/// The narrowest the slider gets.
@property CGFloat minimumSliderWidth API_AVAILABLE(macos(10.15), ios(13.0));
/// The widest the slider gets.
@property CGFloat maximumSliderWidth API_AVAILABLE(macos(10.15), ios(13.0));
/// The words shown before the slider; none unless set.
@property (nullable, copy) NSString *label;
/// The accessory at the low end; none unless set.
@property (strong, nullable) NSSliderAccessory *minimumValueAccessory;
/// The accessory at the high end; none unless set.
@property (strong, nullable) NSSliderAccessory *maximumValueAccessory;
/// The room given to each accessory.
@property NSSliderAccessoryWidth valueAccessoryWidth;
/// The object the action is sent to; not kept alive by the item.
@property (weak, nullable) id target;
/// The message sent when the slider moves.
@property (nullable) SEL action;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
@end

NS_ASSUME_NONNULL_END
