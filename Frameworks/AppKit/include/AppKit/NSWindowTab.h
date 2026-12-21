#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class NSWindow, NSView, NSImage;

/// What the tab of a window shows: by default the window's title.
API_AVAILABLE(macos(10.13))
@interface NSWindowTab : NSObject
/// The tab's title; the window's title until set, and again after nil is set.
@property (copy, null_resettable) NSString *title;
/// A styled title shown in place of the plain one.
@property (copy, nullable) NSAttributedString *attributedTitle;
/// The tab's help tag; the tab's title until set, and again after nil is set.
@property (copy, null_resettable) NSString *toolTip;
/// A view shown in the tab beside its title.
@property (strong, nullable) NSView *accessoryView;
@end

NS_ASSUME_NONNULL_END
