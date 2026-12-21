#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A hierarchy shown as columns side by side, a column for each level. The
/// browser keeps its settings and a selected row in each loaded column, and
/// asks its delegate for the rows.
NS_SWIFT_UI_ACTOR
@interface NSBrowser : NSControl

/// Starts over at the first column, with nothing selected.
- (void)loadColumnZero;
/// The message sent to the target on a double click.
@property (nullable) SEL doubleAction;
/// Sets the class of the cells that show rows.
- (void)setCellClass:(Class)factoryId;
/// The cell copied for each row.
@property (null_resettable, strong) id cellPrototype;
/// The object that supplies the rows.
@property (nullable, weak) id<NSBrowserDelegate> delegate;
/// Whether a horizontal scroller is shown.
@property BOOL hasHorizontalScroller;
/// Whether columns are drawn apart.
@property BOOL separatesColumns;
/// Whether columns have titles.
@property (getter=isTitled) BOOL titled;
/// The narrowest a column can be.
@property CGFloat minColumnWidth;
/// The most columns shown at once.
@property NSInteger maxVisibleColumns;
/// Whether several rows can be selected.
@property BOOL allowsMultipleSelection;
/// Whether the selection can be empty.
@property BOOL allowsEmptySelection;
/// Sets a column's title.
- (void)setTitle:(NSString *)string ofColumn:(NSInteger)column;
/// A column's title, or nil.
- (nullable NSString *)titleOfColumn:(NSInteger)column;
/// The string between the parts of a path.
@property (copy) NSString *pathSeparator;
/// Selects along a path; whether it could.
- (BOOL)setPath:(NSString *)path;
/// The path to the selection.
- (NSString *)path;
/// The rightmost column with a selection, or -1.
@property (readonly) NSInteger selectedColumn;
/// Selects a row in a column, dropping the columns to its right.
- (void)selectRow:(NSInteger)row inColumn:(NSInteger)column;
/// The row selected in a column, or -1.
- (NSInteger)selectedRowInColumn:(NSInteger)column;
/// Asks for a column's rows again.
- (void)reloadColumn:(NSInteger)column;
/// Checks the visible columns are still right.
- (void)validateVisibleColumns;
/// Scrolls so the column shows.
- (void)scrollColumnToVisible:(NSInteger)column;
/// The last loaded column.
@property NSInteger lastColumn;
/// How many columns show.
@property (readonly) NSInteger numberOfVisibleColumns;
/// The first column that shows.
@property (readonly) NSInteger firstVisibleColumn;
/// The last column that shows.
@property (readonly) NSInteger lastVisibleColumn;
/// Lays out the columns.
- (void)tile;

@end

/// The class a browser makes its cells from.
@interface NSBrowser (NSBrowserCellClass)
/// The class of the cells that show rows: NSBrowserCell.
@property (class, readonly) Class cellClass;
@end

NS_ASSUME_NONNULL_END
