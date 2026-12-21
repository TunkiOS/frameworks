#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

/// A view a scrubber places: an item, or the look of a selection.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberArrangedView : NSView
/// Whether the view's item is selected.
@property (getter=isSelected) BOOL selected;
/// Whether the view's item is highlighted.
@property (getter=isHighlighted) BOOL highlighted;
/// Takes the frame and other attributes a layout gives the view; the base
/// class takes none, and subclasses call it from their overrides.
- (void)applyLayoutAttributes:(__kindof NSScrubberLayoutAttributes *)layoutAttributes NS_REQUIRES_SUPER;
@end

/// The view of one item in a scrubber; subclasses draw the item.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberItemView : NSScrubberArrangedView
@end

NS_ASSUME_NONNULL_END
