#import <Foundation/Foundation.h>
#import <AppKit/NSButton.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The button a status item shows: no border, its image before its title.
@interface NSStatusBarButton : NSButton

/// Whether the button looks disabled while it still takes clicks.
@property BOOL appearsDisabled;

@end

NS_ASSUME_NONNULL_END
