#import <Foundation/Foundation.h>
#import <AppKit/NSTextFieldCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The cell of a combo box: an editable, bezeled text cell with a list of
/// items beside it, its own or a data source's. The index of the chosen item
/// is kept apart from the text.
NS_SWIFT_UI_ACTOR
@interface NSComboBoxCell : NSTextFieldCell

/// Makes an empty combo box cell.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a combo box cell with the text.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a combo box cell for the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// Whether the list has a vertical scroller.
@property BOOL hasVerticalScroller;
/// The space around the list's items.
@property NSSize intercellSpacing;
/// The height of a row of the list.
@property CGFloat itemHeight;
/// The number of rows the list shows at once.
@property NSInteger numberOfVisibleItems;
/// Whether the button has a border.
@property (getter=isButtonBordered) BOOL buttonBordered;
/// Asks the data source again; nothing is cached here.
- (void)reloadData;
/// Takes note that the data source has another number of items.
- (void)noteNumberOfItemsChanged;
/// Whether the items come from the data source rather than the list.
@property BOOL usesDataSource;
/// Nothing: the list is not shown here.
- (void)scrollItemAtIndexToTop:(NSInteger)index NS_SWIFT_NAME(scrollItemAtIndexToTop(_:));
/// Nothing: the list is not shown here.
- (void)scrollItemAtIndexToVisible:(NSInteger)index;
/// Chooses the item at the index, which becomes the text; none outside the items.
- (void)selectItemAtIndex:(NSInteger)index;
/// Unchooses the item at the index if it is the chosen one, emptying the text.
- (void)deselectItemAtIndex:(NSInteger)index;
/// The index of the chosen item, or -1. Typing does not change it.
@property (readonly) NSInteger indexOfSelectedItem;
/// The number of items.
@property (readonly) NSInteger numberOfItems;
/// Whether typing is completed from the items.
@property BOOL completes;
/// The first item that starts with the text, or nil.
- (nullable NSString *)completedString:(NSString *)string;
/// The data source; not retained.
@property (assign, nullable) id<NSComboBoxCellDataSource> dataSource;
/// Adds an item at the end.
- (void)addItemWithObjectValue:(id)object NS_SWIFT_NAME(addItem(withObjectValue:));
/// Adds items at the end.
- (void)addItemsWithObjectValues:(NSArray *)objects NS_SWIFT_NAME(addItems(withObjectValues:));
/// Inserts an item at the index.
- (void)insertItemWithObjectValue:(id)object atIndex:(NSInteger)index NS_SWIFT_NAME(insertItem(withObjectValue:at:));
/// Removes every item equal to the object.
- (void)removeItemWithObjectValue:(id)object NS_SWIFT_NAME(removeItem(withObjectValue:));
/// Removes the item at the index; a chosen index past the end is dropped.
- (void)removeItemAtIndex:(NSInteger)index;
/// Removes every item; the text stays.
- (void)removeAllItems;
/// Chooses the first item equal to the object; with none the choice stays.
- (void)selectItemWithObjectValue:(nullable id)object NS_SWIFT_NAME(selectItem(withObjectValue:));
/// The item at the index.
- (id)itemObjectValueAtIndex:(NSInteger)index;
/// The chosen item, or nil.
@property (readonly, strong, nullable) id objectValueOfSelectedItem;
/// The index of the first item equal to the object, or NSNotFound.
- (NSInteger)indexOfItemWithObjectValue:(id)object NS_SWIFT_NAME(indexOfItem(withObjectValue:));
/// The items of the list.
@property (readonly, copy) NSArray *objectValues;

@end

NS_ASSUME_NONNULL_END
