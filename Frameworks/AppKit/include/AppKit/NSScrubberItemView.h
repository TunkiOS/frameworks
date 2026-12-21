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
@end

/// The view of one item in a scrubber; subclasses draw the item.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberItemView : NSScrubberArrangedView
@end

NS_ASSUME_NONNULL_END
