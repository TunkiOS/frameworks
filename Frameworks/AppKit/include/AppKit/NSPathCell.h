#import <Foundation/Foundation.h>
#import <AppKit/NSActionCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor, NSPathComponentCell;

NS_ASSUME_NONNULL_BEGIN

/// The cell of a path control: a location and a component cell for each
/// part of its path.
API_AVAILABLE(macos(10.5)) NS_SWIFT_UI_ACTOR
@interface NSPathCell : NSActionCell

/// How the path is shown.
@property NSPathStyle pathStyle;
/// The location shown; setting it makes a component cell for each part of its path.
@property (nullable, copy) NSURL *URL;
/// The object told about the cell's menus and panels.
@property (nullable, weak) id<NSPathCellDelegate> delegate;
/// The class of the component cells: NSPathComponentCell.
@property (class, readonly) Class pathComponentCellClass;
/// A cell for each part of the path, first to last.
@property (copy) NSArray<__kindof NSPathComponentCell *> *pathComponentCells;
/// The component cell clicked while the action is sent; nil otherwise.
@property (nullable, readonly, strong) NSPathComponentCell *clickedPathComponentCell;
/// The message sent to the target on a double click.
@property (nullable) SEL doubleAction;
/// The color behind the path, or nil for none.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// The text shown with no path.
@property (nullable, copy) NSString *placeholderString;
/// The styled text shown with no path.
@property (nullable, copy) NSAttributedString *placeholderAttributedString;

@end

NS_ASSUME_NONNULL_END
