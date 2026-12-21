#import <Foundation/Foundation.h>
#import <AppKit/NSButton.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSPopUpButtonCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage;
@class NSMenuItem;

NS_ASSUME_NONNULL_BEGIN

/// A button that chooses one item of a menu (a pop-up) or offers a list of
/// commands under a title (a pull-down). Everything is kept by its cell.
NS_SWIFT_UI_ACTOR
@interface NSPopUpButton : NSButton

/// Makes a pop-up button with the menu, choosing its first item, sending the action to the target.
+ (instancetype)popUpButtonWithMenu:(NSMenu *)menu target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(popUpButton(menu:target:action:));
/// Makes a pull-down button with the title and the menu.
+ (instancetype)pullDownButtonWithTitle:(NSString *)title menu:(NSMenu *)menu NS_SWIFT_NAME(pullDownButton(title:menu:));
/// Makes a pull-down button with the image and the menu.
+ (instancetype)pullDownButtonWithImage:(NSImage *)image menu:(NSMenu *)menu NS_SWIFT_NAME(pullDownButton(image:menu:));
/// Makes a pull-down button with the title, the image and the menu.
+ (instancetype)pullDownButtonWithTitle:(NSString *)title image:(NSImage *)image menu:(NSMenu *)menu NS_SWIFT_NAME(pullDownButton(title:image:menu:));

/// Makes a pop-up button with the frame.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a pop-up button with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a pop-up or pull-down button with the frame and an empty menu.
- (instancetype)initWithFrame:(NSRect)buttonFrame pullsDown:(BOOL)flag;

/// The menu of items.
@property (strong, nullable) NSMenu *menu;
/// Whether the button pulls down a list of commands.
@property BOOL pullsDown;
/// Whether the menu enables its items itself.
@property BOOL autoenablesItems;
/// The edge the menu prefers to open on.
@property NSRectEdge preferredEdge;
/// Whether the button shows the chosen item.
@property BOOL usesItemFromMenu;
/// Whether choosing an item turns it on and the previous one off.
@property BOOL altersStateOfSelectedItem;
/// Adds an item with the title, removing an item that had the title.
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
/// Chooses the item with the tag; no if there is none.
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
/// The tag of the chosen item, or -1.
@property (readonly) NSInteger selectedTag;
/// The shown item's title. Setting it retitles a pull-down button's first item; a pop-up button chooses the item with the title, adding one if none has it.
@property (copy) NSString *title;

@end

NS_ASSUME_NONNULL_END
