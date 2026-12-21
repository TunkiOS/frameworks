#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSMenuItem.h>

@class NSScreen;
@protocol NSMenuDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A list of menu items, which may nest through submenus. This holds the
/// tree and the rules for choosing from it: validation, key equivalents and
/// sending the chosen item's action. It does not show anything or track the
/// pointer; a platform backend does that, and calls performActionForItemAtIndex:
/// when the user chooses an item.
NS_SWIFT_UI_ACTOR
@interface NSMenu : NSObject <NSCopying>

/// Makes a menu with an empty title.
- (instancetype)init;
/// Makes a menu with the title.
- (instancetype)initWithTitle:(NSString *)title NS_DESIGNATED_INITIALIZER;
/// Makes a menu from an archive: its title and items.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The title of the menu; the text of the menu bar entry for a submenu with no item title.
@property (copy) NSString *title;
/// The menu whose item opens this one, or nil. Not retained.
@property (nullable, assign) NSMenu *supermenu;
/// The object asked about the menu's items and key equivalents. Not retained.
@property (nullable, weak) id<NSMenuDelegate> delegate;

/// Puts the item last. An item already in a menu is left where it is.
- (void)addItem:(NSMenuItem *)newItem NS_SWIFT_NAME(addItem(_:));
/// Puts the item at the index, which is clamped to the item count.
- (void)insertItem:(NSMenuItem *)newItem atIndex:(NSInteger)index NS_SWIFT_NAME(insertItem(_:at:));
/// Makes an item and puts it last.
- (NSMenuItem *)addItemWithTitle:(NSString *)string action:(nullable SEL)selector keyEquivalent:(NSString *)charCode;
/// Makes an item and puts it at the index.
- (NSMenuItem *)insertItemWithTitle:(NSString *)string action:(nullable SEL)selector keyEquivalent:(NSString *)charCode atIndex:(NSInteger)index;
/// Takes the item out; nothing happens if it is not here.
- (void)removeItem:(NSMenuItem *)item NS_SWIFT_NAME(removeItem(_:));
/// Takes out the item at the index; nothing happens for an index out of range.
- (void)removeItemAtIndex:(NSInteger)index;
/// Takes out every item.
- (void)removeAllItems;
/// Makes the menu the item's submenu.
- (void)setSubmenu:(nullable NSMenu *)menu forItem:(NSMenuItem *)item;

/// The items in order; setting it replaces them.
@property (copy) NSArray<NSMenuItem *> *itemArray NS_SWIFT_NAME(items);
/// How many items the menu has.
@property (readonly) NSInteger numberOfItems;
/// The item at the index, or nil if it is out of range.
- (nullable NSMenuItem *)itemAtIndex:(NSInteger)index;
/// The first item with the title, or nil.
- (nullable NSMenuItem *)itemWithTitle:(NSString *)title;
/// The first item with the tag, or nil.
- (nullable NSMenuItem *)itemWithTag:(NSInteger)tag;
/// The index of the item, or -1.
- (NSInteger)indexOfItem:(NSMenuItem *)item NS_SWIFT_NAME(index(of:));
/// The index of the first item with the title, or -1.
- (NSInteger)indexOfItemWithTitle:(NSString *)title NS_SWIFT_NAME(indexOfItem(withTitle:));
/// The index of the first item with the tag, or -1.
- (NSInteger)indexOfItemWithTag:(NSInteger)tag NS_SWIFT_NAME(indexOfItem(withTag:));
/// The index of the first item whose represented object is equal to the object, or -1.
- (NSInteger)indexOfItemWithRepresentedObject:(nullable id)object NS_SWIFT_NAME(indexOfItem(withRepresentedObject:));
/// The index of the item that opens the submenu, or -1.
- (NSInteger)indexOfItemWithSubmenu:(nullable NSMenu *)submenu NS_SWIFT_NAME(indexOfItem(withSubmenu:));
/// The index of the first item with the target and action, or -1.
- (NSInteger)indexOfItemWithTarget:(nullable id)target andAction:(nullable SEL)actionSelector NS_SWIFT_NAME(indexOfItem(withTarget:andAction:));

/// Whether the menu enables and disables its items itself, by asking each one's target. Yes by default.
@property BOOL autoenablesItems;
/// Whether space is left for the check mark column. Yes by default.
@property BOOL showsStateColumn;
/// The least width the menu is shown at.
@property CGFloat minimumWidth;

/// Sets the enabled state of every item, and of the items in submenus, when the menu enables its items itself: an item that opens a submenu is enabled; one with no action is not; one with an action is enabled if its target (or the first object along the responder chain that responds to the action) agrees, asking it to validate the item if it can.
- (void)update;
/// Looks for the item whose key equivalent the key-down event is, searching submenus, and chooses it. The answer is yes if there was one, even if it is disabled and so did nothing. Shift, caps lock and the function and numeric pad flags do not count in the match.
- (BOOL)performKeyEquivalent:(NSEvent *)event NS_SWIFT_NAME(performKeyEquivalent(with:));
/// Tells observers that the item changed, with a notification that has the item's index in its user info. The item's own setters do this when a value really changes; there is no need to call it otherwise.
- (void)itemChanged:(NSMenuItem *)item;
/// Chooses the item at the index: sends its action unless it is disabled, and posts notifications around it.
- (void)performActionForItemAtIndex:(NSInteger)index;

@end

/// What a menu asks of an object that validates its items one at a time.
@protocol NSMenuItemValidation <NSObject>
/// Whether the item may be chosen now.
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem NS_SWIFT_NAME(validateMenuItem(_:)) NS_SWIFT_UI_ACTOR;
@end

/// What a menu asks of its delegate. Every method is optional.
@protocol NSMenuDelegate <NSObject>
@optional
/// Called before the menu is searched for key equivalents, unless the delegate answers menuHasKeyEquivalent, so the delegate can bring the items up to date.
- (void)menuNeedsUpdate:(NSMenu *)menu NS_SWIFT_UI_ACTOR;
/// Asked before the menu's own items are searched; answering yes with a target and action chooses that.
- (BOOL)menuHasKeyEquivalent:(NSMenu *)menu forEvent:(NSEvent *)event target:(_Nullable id * _Nonnull)target action:(_Nullable SEL * _Nonnull)action NS_SWIFT_UI_ACTOR;
@optional
- (NSInteger)numberOfItemsInMenu:(nonnull NSMenu *)menu;
- (BOOL)menu:(nonnull NSMenu *)menu updateItem:(nonnull NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel;
- (void)menuWillOpen:(nonnull NSMenu *)menu;
- (void)menuDidClose:(nonnull NSMenu *)menu;
- (void)menu:(nonnull NSMenu *)menu willHighlightItem:(nullable NSMenuItem *)item;
- (NSRect)confinementRectForMenu:(nonnull NSMenu *)menu onScreen:(nullable NSScreen *)screen;
@end

NS_ASSUME_NONNULL_END
