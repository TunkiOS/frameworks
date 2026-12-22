#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSTouchBar, NSView, NSImage, NSGestureRecognizer;
#if TARGET_OS_IPHONE
@class UIImage;
#endif

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows a button which, pressed, puts a bar of its
/// own over the Touch Bar until it is dismissed.
API_AVAILABLE(macos(10.12.2), ios(13.0))
@interface NSPopoverTouchBarItem : NSTouchBarItem
/// The bar shown when the item is pressed.
@property (strong) NSTouchBar *popoverTouchBar;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
/// The view shown in the Touch Bar while the bar is closed: a button
/// showing the label and image unless set.
@property (strong) __kindof NSView *collapsedRepresentation API_UNAVAILABLE(macCatalyst);
#if !TARGET_OS_IPHONE
/// The image of the button shown while the bar is closed.
@property (strong, nullable) NSImage *collapsedRepresentationImage;
#else
/// The image of the button shown while the bar is closed.
@property (strong, nullable) UIImage *collapsedRepresentationImage;
#endif
/// The words of the button shown while the bar is closed.
@property (strong) NSString *collapsedRepresentationLabel;
/// The bar shown while the item is pressed and held, in place of the
/// popover bar; none unless set.
@property (strong, nullable) NSTouchBar *pressAndHoldTouchBar;
/// Whether the bar shown has a button that closes it.
@property BOOL showsCloseButton;
/// Opens the bar.
- (void)showPopover:(nullable id)sender;
/// Closes the bar.
- (void)dismissPopover:(nullable id)sender;
/// A press-and-hold recognizer that opens the press-and-hold bar, for a
/// custom collapsed view to add to itself.
- (NSGestureRecognizer *)makeStandardActivatePopoverGestureRecognizer API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
