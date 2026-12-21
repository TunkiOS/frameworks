#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSView, NSViewController;

NS_ASSUME_NONNULL_BEGIN

/// An item that shows a view the program gives it.
API_AVAILABLE(macos(10.12.2))
@interface NSCustomTouchBarItem : NSTouchBarItem
/// The view shown: the one set, the controller's, or an empty view made the
/// first time it is asked for.
@property (readwrite, strong) __kindof NSView *view;
/// A controller whose view the item shows; setting a view takes it away.
@property (readwrite, strong, nullable) __kindof NSViewController *viewController;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel;
@end

NS_ASSUME_NONNULL_END
