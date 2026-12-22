#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSMenuItem.h>

@class NSScreen, NSView, NSFont, NSColor, NSImage;
@protocol NSMenuDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A list of menu items, which may nest through submenus. This holds the
/// tree and the rules for choosing from it: validation, key equivalents,
/// tracking an open menu through the application's events, and sending the
/// chosen item's action. It draws nothing; a platform backend shows the menus
/// and the menu bar from the state kept here.
NS_SWIFT_UI_ACTOR
@interface NSMenu : NSObject <NSCopying>

/// The zone menus were made in; none.
+ (null_unspecified NSZone *)menuZone API_DEPRECATED("", macos(10.0,10.11));

/// Makes a menu with an empty title.
- (instancetype)init;
/// Makes a menu with the title.
- (instancetype)initWithTitle:(NSString *)title NS_DESIGNATED_INITIALIZER;
/// Makes a menu from an archive: its title, items and the name a nib gives the menus the application keeps.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Writes the title, items and name to an archive.
- (void)encodeWithCoder:(NSCoder *)coder;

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
/// Whether adding, removing and changing items tells observers. Yes by default.
@property BOOL menuChangedMessagesEnabled;
/// The action of an item that opens a submenu; it does nothing.
- (void)submenuAction:(nullable id)sender;

/// The font of the items: the menu font unless one was set.
@property (strong, null_resettable) NSFont *font;
/// The size the menu takes when shown: its visible items' rows and the width their titles and key equivalents need.
@property (readonly) NSSize size;
/// Brings the shown size up to date; nothing needs doing, as the size is measured when it is asked for.
- (void)sizeToFit;
/// The height of the menu bar for the main menu, and 0 for any other menu.
@property (readonly) CGFloat menuBarHeight;
/// Shows or hides the menu bar.
+ (void)setMenuBarVisible:(BOOL)visible;
/// Whether the menu bar shows. Yes by default.
+ (BOOL)menuBarVisible;
/// Whether other applications may add items to a context menu. Yes by default.
@property BOOL allowsContextMenuPlugIns;
/// The direction the items are laid out in.
@property NSUserInterfaceLayoutDirection userInterfaceLayoutDirection;

/// Opens the menu with the item over the location in the view (or the menu's top left there, when there is no
/// item) and tracks it until the user chooses or dismisses; the chosen item's action is then sent. The location is
/// in screen coordinates when there is no view. The answer is whether an item was chosen.
- (BOOL)popUpMenuPositioningItem:(nullable NSMenuItem *)item atLocation:(NSPoint)location inView:(nullable NSView *)view NS_SWIFT_NAME(popUp(positioning:at:in:));
/// Opens a context menu at the place of the mouse event in the view, and tracks it.
+ (void)popUpContextMenu:(NSMenu *)menu withEvent:(NSEvent *)event forView:(NSView *)view;
/// Opens a context menu at the place of the mouse event in the view, in a font, and tracks it.
+ (void)popUpContextMenu:(NSMenu *)menu withEvent:(NSEvent *)event forView:(NSView *)view withFont:(nullable NSFont *)font;
/// Ends tracking of the menu, if it is open, without a choice.
- (void)cancelTracking;
/// Ends tracking of the menu, if it is open, without a choice and at once.
- (void)cancelTrackingWithoutAnimation;
/// The item highlighted while the menu is tracked, or nil.
@property (readonly, strong, nullable) NSMenuItem *highlightedItem;

/// Whether the system adds its writing tools items to the menu when it shows. Yes by default.
@property BOOL automaticallyInsertsWritingToolsItems API_AVAILABLE(macos(15.2));
/// A palette menu with an item for each color, titled from the titles in order; any item may be on, and the handler runs after a choice changes the selection.
+ (instancetype)paletteMenuWithColors:(NSArray<NSColor *> *)colors
                               titles:(NSArray<NSString *> *)itemTitles
                     selectionHandler:(nullable void (^)(NSMenu *))onSelectionChange
API_AVAILABLE(macos(14.0)) NS_REFINED_FOR_SWIFT;
/// A palette menu as above whose items show the template image, tinted with their colors.
+ (instancetype)paletteMenuWithColors:(NSArray<NSColor *> *)colors
                               titles:(NSArray<NSString *> *)itemTitles
                        templateImage:(NSImage *)image
                     selectionHandler:(nullable void (^)(NSMenu *))onSelectionChange
API_AVAILABLE(macos(14.0)) NS_REFINED_FOR_SWIFT;
/// How the menu's items are laid out: as rows, or side by side as a palette.
@property NSMenuPresentationStyle presentationStyle API_AVAILABLE(macos(14.0));
/// How choosing items changes their states: not at all, one item on at a time, or each item on or off by itself.
@property NSMenuSelectionMode selectionMode API_AVAILABLE(macos(14.0));
/// The items that are on, separators left out. Setting it turns off the items not given and switches each given item: an item that was on goes off.
@property (copy) NSArray<NSMenuItem *> *selectedItems API_AVAILABLE(macos(14.0));
/// The item properties a delegate is to bring up to date; only to be asked from menuNeedsUpdate:.
@property (readonly) NSMenuProperties propertiesToUpdate API_AVAILABLE(macos(10.6));

/// Keeps the object that would draw the menu, telling it its menu.
- (void)setMenuRepresentation:(null_unspecified id)menuRep API_DEPRECATED("", macos(10.0,10.2));
/// The object that would draw the menu; nil unless set.
- (null_unspecified id)menuRepresentation API_DEPRECATED("", macos(10.0,10.2));
/// Keeps the object that would draw the menu as a context menu, telling it its menu.
- (void)setContextMenuRepresentation:(null_unspecified id)menuRep API_DEPRECATED("", macos(10.0,10.2));
/// The object that would draw the menu as a context menu; nil unless set.
- (null_unspecified id)contextMenuRepresentation API_DEPRECATED("", macos(10.0,10.2));
/// Keeps the object that would draw the menu torn off, telling it its menu.
- (void)setTearOffMenuRepresentation:(null_unspecified id)menuRep API_DEPRECATED("", macos(10.0,10.2));
/// The object that would draw the menu torn off; nil unless set.
- (null_unspecified id)tearOffMenuRepresentation API_DEPRECATED("", macos(10.0,10.2));
/// Does nothing: menus are not made in a zone of their own.
+ (void)setMenuZone:(null_unspecified NSZone *)zone API_DEPRECATED("", macos(10.0,10.2));
/// The submenu shown attached to this one; menus are not attached here, so nil.
- (null_unspecified NSMenu *)attachedMenu API_DEPRECATED("", macos(10.0,10.2));
/// Whether the menu is shown attached to its supermenu; never.
- (BOOL)isAttached API_DEPRECATED("", macos(10.0,10.2));
/// Where the submenu would be shown; the origin, as menus are not shown attached here.
- (NSPoint)locationForSubmenu:(null_unspecified NSMenu *)submenu API_DEPRECATED("", macos(10.0,10.2));
/// Help for the menu was asked for; there is none to show.
- (void)helpRequested:(NSEvent *)eventPtr API_DEPRECATED("", macos(10.0,10.11));
/// Whether the menu is torn off into a window of its own; never.
@property (getter=isTornOff, readonly) BOOL tornOff API_DEPRECATED("", macos(10.0,10.11));

/// The main menu as a menu bar shows it: one dictionary for each item, with its "title", "separator", "hidden",
/// "enabled", "state", "keyEquivalent", "keyEquivalentModifierMask" and, for an item with a submenu, "submenu",
/// the same for its items. The first top-level item is titled with the application's name when it has no title.
+ (NSArray<NSDictionary<NSString *, id> *> *)_compatMenuBarEntries NS_SWIFT_NAME(_compatMenuBarEntries());
/// Brings the menu at a path of item indexes in the main menu up to date before a menu bar opens it: its delegate
/// fills it, and its items are validated.
+ (void)_compatPrepareMenuBarMenuAtPath:(NSArray<NSNumber *> *)path NS_SWIFT_NAME(_compatPrepareMenuBarMenu(at:));
/// Chooses the item at a path of item indexes in the main menu, as a menu bar's click does: its menu is brought up
/// to date and, if the item is still enabled, its action is sent. The answer is whether it was.
+ (BOOL)_compatChooseMenuBarItemAtPath:(NSArray<NSNumber *> *)path NS_SWIFT_NAME(_compatChooseMenuBarItem(at:));

@end

/// What a menu asks of an object that validates its items one at a time.
@protocol NSMenuItemValidation <NSObject>
/// Whether the item may be chosen now.
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem NS_SWIFT_NAME(validateMenuItem(_:)) NS_SWIFT_UI_ACTOR;
@end

/// What a menu asks of its delegate. Every method is optional.
@protocol NSMenuDelegate <NSObject>
@optional
/// Called before the menu opens, and before it is searched for key equivalents unless the delegate answers menuHasKeyEquivalent, so the delegate can bring the items up to date.
- (void)menuNeedsUpdate:(NSMenu *)menu NS_SWIFT_UI_ACTOR;
/// Asked before the menu's own items are searched; answering yes with a target and action chooses that.
- (BOOL)menuHasKeyEquivalent:(NSMenu *)menu forEvent:(NSEvent *)event target:(_Nullable id * _Nonnull)target action:(_Nullable SEL * _Nonnull)action NS_SWIFT_UI_ACTOR;
@optional
/// How many items the menu should have before it opens; the menu adds or removes items to that count.
- (NSInteger)numberOfItemsInMenu:(nonnull NSMenu *)menu;
/// Fills in an item before the menu opens; answering no stops the filling.
- (BOOL)menu:(nonnull NSMenu *)menu updateItem:(nonnull NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel;
/// The menu is about to open.
- (void)menuWillOpen:(nonnull NSMenu *)menu;
/// The menu closed.
- (void)menuDidClose:(nonnull NSMenu *)menu;
/// An item is about to be highlighted, or nil when the highlight goes.
- (void)menu:(nonnull NSMenu *)menu willHighlightItem:(nullable NSMenuItem *)item;
/// The rectangle on the screen the menu has to stay inside; an empty one leaves it to the menu.
- (NSRect)confinementRectForMenu:(nonnull NSMenu *)menu onScreen:(nullable NSScreen *)screen;
@end

NS_ASSUME_NONNULL_END
