#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSTableView.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// One row of a view-based table: its cell views side by side, with the
/// selection and the row's background drawn behind them.
NS_SWIFT_UI_ACTOR
@interface NSTableRowView : NSView

/// How the selection is drawn: the table's, once the row is in one.
@property NSTableViewSelectionHighlightStyle selectionHighlightStyle;
/// Whether the selection shows in the accent color, as when the table has the keyboard.
@property (getter=isEmphasized) BOOL emphasized;
/// Whether the row is a group row, drawn as a heading.
@property (getter=isGroupRowStyle) BOOL groupRowStyle;
/// Whether the row is selected.
@property (getter=isSelected) BOOL selected;
/// Whether the row above is selected.
@property (getter=isPreviousRowSelected) BOOL previousRowSelected;
/// Whether the row below is selected.
@property (getter=isNextRowSelected) BOOL nextRowSelected;
/// Whether the row floats above the others as a group row does.
@property (getter=isFloating) BOOL floating;
/// Whether the row is the target of a drop.
@property (getter=isTargetForDropOperation) BOOL targetForDropOperation;
/// How far in the drop indicator starts.
@property CGFloat indentationForDropOperation;
/// How the cell views should draw: emphasized on an emphasized selection, else normal.
@property (readonly) NSBackgroundStyle interiorBackgroundStyle;
/// The color behind the row, or nil for none.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// How the row shows that it is the target of a drop; regular until set.
@property NSTableViewDraggingDestinationFeedbackStyle draggingDestinationFeedbackStyle API_UNAVAILABLE(macCatalyst);

/// Fills the background color, or a group row's band.
- (void)drawBackgroundInRect:(NSRect)dirtyRect;
/// Fills the selection.
- (void)drawSelectionInRect:(NSRect)dirtyRect;
/// Draws the line between rows: nothing.
- (void)drawSeparatorInRect:(NSRect)dirtyRect;
/// Draws the drop target feedback: nothing.
- (void)drawDraggingDestinationFeedbackInRect:(NSRect)dirtyRect;
/// The cell view of a column, or nil.
- (nullable id)viewAtColumn:(NSInteger)column;
/// The number of cell views.
@property (readonly) NSInteger numberOfColumns;

@end

NS_ASSUME_NONNULL_END
