#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// Lets the user pick a color from anywhere on the screen.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(macCatalyst)
@interface NSColorSampler : NSObject

/// Starts a sampling session and calls the handler on the main thread with the color chosen, or nil when the session is cancelled.
- (void)showSamplerWithSelectionHandler:(void (^)(NSColor * _Nullable selectedColor))selectionHandler NS_SWIFT_ASYNC_NAME(sample());

@end

NS_ASSUME_NONNULL_END
