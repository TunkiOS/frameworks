#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSScrubberLayoutAttributes, NSTextField, NSImageView, NSImage;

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

/// A view that draws the look of a selected item, behind or over it.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberSelectionView : NSScrubberArrangedView
@end

/// The view of one item in a scrubber; subclasses draw the item.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberItemView : NSScrubberArrangedView
@end

/// An item view that shows a line of text, centred.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberTextItemView : NSScrubberItemView
/// The field that shows the text.
@property (strong, readonly) NSTextField *textField;
/// The text shown; empty unless set.
@property (copy) NSString *title;
@end

/// An item view that shows an image.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberImageItemView : NSScrubberItemView
/// The view that shows the image.
@property (strong, readonly) NSImageView *imageView;
/// The image shown; none unless set.
@property (copy) NSImage *image;
/// Where the image sits in the view; centred unless set.
@property NSImageAlignment imageAlignment;
@end

NS_ASSUME_NONNULL_END
