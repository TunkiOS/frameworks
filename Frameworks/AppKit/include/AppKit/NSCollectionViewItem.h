#import <Foundation/Foundation.h>
#import <AppKit/NSViewController.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCollectionView;
@class NSImageView;
@class NSTextField;
@class NSDraggingImageComponent;

NS_ASSUME_NONNULL_BEGIN

/// A view controller for one item of a collection view: it knows its
/// collection view, whether it is selected or highlighted, and the image
/// view and text field its view shows.
API_UNAVAILABLE(macCatalyst)
@interface NSCollectionViewItem : NSViewController <NSCopying>

/// Whether the item is in its collection view's selection.
@property (getter=isSelected) BOOL selected;
/// How the item is highlighted while a selection or drop is proposed.
@property NSCollectionViewItemHighlightState highlightState API_AVAILABLE(macos(10.11));
/// The parts a drag of the item is drawn from: the image view and the text field, or the whole view when it has neither.
@property (readonly) NSArray<NSDraggingImageComponent *> *draggingImageComponents API_AVAILABLE(macos(10.7));

@end

/// The references the system declares weak, which a Swift implementation
/// cannot give a computed property; their accessors are written in
/// Objective-C over what the Swift class keeps.
@interface NSCollectionViewItem (UnretainedReferences)
/// The collection view that shows the item, or nil. Not retained.
@property (readonly, nullable, weak) NSCollectionView *collectionView;
/// The image view of the item's view, or nil.
@property (nullable, weak) IBOutlet NSImageView *imageView API_AVAILABLE(macos(10.7));
/// The text field of the item's view, or nil.
@property (nullable, weak) IBOutlet NSTextField *textField API_AVAILABLE(macos(10.7));
@end

NS_ASSUME_NONNULL_END
