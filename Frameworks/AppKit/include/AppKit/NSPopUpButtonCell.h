#import <Foundation/Foundation.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSMenuItemCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSMenuItem;
@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The cell of a pop-up button: a menu, the item chosen from it and the way
/// the button shows it. A pop-up shows its chosen item; a pull-down shows its
/// first item as a title and chooses none. Items with no action of their own
/// choose through the cell. With no menu tracking here, a click chooses the
/// chosen item again.
NS_SWIFT_UI_ACTOR
@interface NSPopUpButtonCell : NSMenuItemCell <NSMenuItemValidation>

/// Makes a pop-up cell with an empty menu.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a pop-up cell with an empty menu.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a pop-up or pull-down cell with an empty menu.
- (instancetype)initTextCell:(NSString *)stringValue pullsDown:(BOOL)pullDown NS_DESIGNATED_INITIALIZER;

/// The menu of items.
@property (strong, nullable) NSMenu *menu;
/// Whether the button pulls down a list of commands rather than choosing a value.
@property BOOL pullsDown;
/// Whether the menu enables its items by asking their targets.
@property BOOL autoenablesItems;
/// The edge the menu prefers to open on.
@property NSRectEdge preferredEdge;
/// Whether the button shows the chosen item rather than the item set with menuItem.
@property BOOL usesItemFromMenu;
/// Whether choosing an item turns it on and the previous one off.
@property BOOL altersStateOfSelectedItem;
/// Adds an item with the title at the end, removing an item that had the title.
- (void)addItemWithTitle:(NSString *)title;
/// Adds items with the titles.
- (void)addItemsWithTitles:(NSArray<NSString *> *)itemTitles;
/// Inserts an item with the title, removing an item that had the title.
- (void)insertItemWithTitle:(NSString *)title atIndex:(NSInteger)index;
/// Removes the item with the title.
- (void)removeItemWithTitle:(NSString *)title;
/// Removes the item at the index.
- (void)removeItemAtIndex:(NSInteger)index;
/// Removes every item.
- (void)removeAllItems;
/// The items.
@property (readonly, copy) NSArray<NSMenuItem *> *itemArray;
/// The number of items.
@property (readonly) NSInteger numberOfItems;
/// The index of the item, or -1.
- (NSInteger)indexOfItem:(NSMenuItem *)item;
/// The index of the first item with the title, or -1.
- (NSInteger)indexOfItemWithTitle:(NSString *)title;
/// The index of the first item with the tag, or -1.
- (NSInteger)indexOfItemWithTag:(NSInteger)tag;
/// The index of the first item standing for the object, or -1.
- (NSInteger)indexOfItemWithRepresentedObject:(nullable id)obj;
/// The index of the first item with the target and action, or -1.
- (NSInteger)indexOfItemWithTarget:(nullable id)target andAction:(nullable SEL)actionSelector;
/// The item at the index, or nil.
- (nullable NSMenuItem *)itemAtIndex:(NSInteger)index;
/// The first item with the title, or nil.
- (nullable NSMenuItem *)itemWithTitle:(NSString *)title;
/// The last item, or nil.
@property (readonly, strong, nullable) NSMenuItem *lastItem;
/// Chooses the item, or none for nil.
- (void)selectItem:(nullable NSMenuItem *)item;
/// Chooses the item at the index, or none outside the items.
- (void)selectItemAtIndex:(NSInteger)index;
/// Chooses the item with the title, or none.
- (void)selectItemWithTitle:(NSString *)title;
/// Chooses the item with the tag; no, choosing nothing new, if there is none.
- (BOOL)selectItemWithTag:(NSInteger)tag;
/// The chosen item, or nil.
@property (readonly, strong, nullable) NSMenuItem *selectedItem;
/// The index of the chosen item, or -1.
@property (readonly) NSInteger indexOfSelectedItem;
/// Shows the chosen item again.
- (void)synchronizeTitleAndSelectedItem;
/// The title of the item at the index, or an empty string.
- (NSString *)itemTitleAtIndex:(NSInteger)index;
/// The titles of the items.
@property (readonly, copy) NSArray<NSString *> *itemTitles;
/// The title of the chosen item, or nil.
@property (readonly, copy, nullable) NSString *titleOfSelectedItem;
/// Announces that the menu is about to show; there is no menu window here.
- (void)attachPopUpWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Nothing to dismiss: no menu is shown here.
- (void)dismissPopUp;
/// Announces the menu and, as no menu is shown, chooses the chosen item again.
- (void)performClickWithFrame:(NSRect)frame inView:(NSView *)controlView;
/// Where the arrows are drawn.
@property NSPopUpArrowPosition arrowPosition;
/// Items of the menu are always enabled.
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem NS_SWIFT_NAME(validateMenuItem(_:));
/// The action of the items that choose through the cell: the item becomes the choice and the button's action goes out.
- (void)_popUpItemAction:(nullable id)sender;
/// Makes a cell from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@end

NS_ASSUME_NONNULL_END
