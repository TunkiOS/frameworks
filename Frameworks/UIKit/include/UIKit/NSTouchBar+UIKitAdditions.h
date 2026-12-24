#import <TargetConditionals.h>
#if TARGET_OS_MACCATALYST
#import <Foundation/Foundation.h>
#import <UIKit/UIKitDefines.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIActivityItemsConfigurationReading.h>
// AppKit's Touch Bar classes, from this repository's AppKit.
#import <AppKit/NSTouchBar.h>
#import <AppKit/NSSharingServicePickerTouchBarItem.h>

NS_ASSUME_NONNULL_BEGIN

/// A responder provides a Touch Bar, as AppKit's responders do: its
/// `touchBar` and `makeTouchBar` are declared with the responder.
@interface UIResponder (NSTouchBarProvider) <NSTouchBarProvider>
@end

/// What a sharing Touch Bar item shares, given the way UIKit describes it.
@interface NSSharingServicePickerTouchBarItem (UIActivityItemsConfiguration)
/// The items to share; kept as given, and nil until set.
@property (nonatomic, nullable, strong) id<UIActivityItemsConfigurationReading> activityItemsConfiguration;
@end

NS_ASSUME_NONNULL_END

#endif
