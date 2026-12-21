#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSTableView.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextField;
@class NSImageView;

NS_ASSUME_NONNULL_BEGIN

/// A cell of a view-based table: a view with the row's object value and an
/// optional text field and image view that show it.
NS_SWIFT_UI_ACTOR
@interface NSTableCellView : NSView

/// The value the cell shows, which the table sets.
@property (nullable, strong) id objectValue;
/// The text field that shows the value, or nil. Not retained.
@property (nullable, assign) NSTextField *textField;
/// The image view that shows the value, or nil. Not retained.
@property (nullable, assign) NSImageView *imageView;
/// How the cell draws against its row: set by the row view, and passed to the cells of the controls inside.
@property NSBackgroundStyle backgroundStyle;
/// The row size the cell is laid out for.
@property NSTableViewRowSizeStyle rowSizeStyle;
/// Called before the table gives the view to another row.
- (void)prepareForReuse;
/// The parts of the drag image for the cell; none.
@property (readonly, strong) NSArray<NSDraggingImageComponent *> *draggingImageComponents;

@end

NS_ASSUME_NONNULL_END
