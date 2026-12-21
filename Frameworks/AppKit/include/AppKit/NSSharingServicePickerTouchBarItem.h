#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSImage;
@protocol NSSharingServicePickerTouchBarItemDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows a Share button, which offers the services
/// that can share the items its delegate gives.
API_AVAILABLE(macos(10.12.2), ios(10.13))
@interface NSSharingServicePickerTouchBarItem : NSTouchBarItem
/// The object asked for the items to share; not kept alive by the item.
@property (weak) id<NSSharingServicePickerTouchBarItemDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// Whether the button can be pressed.
@property (getter=isEnabled) BOOL enabled API_UNAVAILABLE(macCatalyst);
/// The button's words; empty unless set.
@property (copy) NSString *buttonTitle API_UNAVAILABLE(macCatalyst);
/// The button's image: the standard share image unless set.
@property (nullable, strong) NSImage *buttonImage API_UNAVAILABLE(macCatalyst);
@end

/// What a sharing picker item asks of its delegate.
@protocol NSSharingServicePickerTouchBarItemDelegate <NSSharingServicePickerDelegate>
@required
/// The items to share when the button is pressed.
- (NSArray *)itemsForSharingServicePickerTouchBarItem:(NSSharingServicePickerTouchBarItem *)pickerTouchBarItem NS_SWIFT_UI_ACTOR API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
