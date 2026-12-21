#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

@class NSColor;

/// A view that shows its content on a pane of glass: a rounded translucent fill under a content
/// view pinned to its edges.
API_AVAILABLE(macos(26.0))
@interface NSGlassEffectView : NSView
/// The view shown on the glass, kept the size of the glass.
@property (nullable, strong) __kindof NSView *contentView;
/// A colour the glass is filled with instead of its own.
@property (nullable, copy) NSColor *tintColor;
/// How clear the glass is.
@property NSGlassEffectViewStyle style;
@end

NS_ASSUME_NONNULL_END
