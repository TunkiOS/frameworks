#import <UIKit/UIMenuElement.h>
#import <UIKit/UIMenuDisplayPreferences.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// The name a menu goes by, unique among the menus of a menu tree.
typedef NSString *UIMenuIdentifier NS_SWIFT_NAME(UIMenu.Identifier) NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

/// How a menu shows its children.
typedef NS_OPTIONS(NSUInteger, UIMenuOptions) {
    /// The children appear in the parent menu, between separators, instead of as a submenu.
    UIMenuOptionsDisplayInline  = 1 << 0,
    /// The menu destroys something, and is drawn to warn of it.
    UIMenuOptionsDestructive    = 1 << 1,
    /// At most one child is on at a time.
    UIMenuOptionsSingleSelection API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) = 1 << 5,
    /// The children appear side by side, as a palette.
    UIMenuOptionsDisplayAsPalette API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) = 1 << 7,
} NS_SWIFT_NAME(UIMenu.Options) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

/// How large a menu draws its children.
typedef NS_ENUM(NSInteger, UIMenuElementSize) {
    /// Small, several to a row.
    UIMenuElementSizeSmall = 0,
    /// Medium, a few to a row.
    UIMenuElementSizeMedium,
    /// Large, one to a row.
    UIMenuElementSizeLarge,
    /// The menu decides.
    UIMenuElementSizeAutomatic API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) = -1,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenu.ElementSize);

/// A menu element that holds other elements: actions, commands and submenus.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMenu : UIMenuElement

/// The menu's name, given or generated.
@property (nonatomic, readonly) UIMenuIdentifier identifier;
/// How the menu shows its children.
@property (nonatomic, readonly) UIMenuOptions options;
/// How large the children are drawn.
@property (nonatomic) UIMenuElementSize preferredElementSize API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// The elements the menu holds, in order.
@property (nonatomic, readonly) NSArray<UIMenuElement *> *children;
/// The actions and commands that are on, from the children and their submenus.
@property (nonatomic, readonly) NSArray <UIMenuElement *> *selectedElements API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// How the menu would like its elements laid out.
@property (nonatomic, nullable, copy) UIMenuDisplayPreferences *displayPreferences API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// Makes a menu from its values; the class factories and Swift's
/// initializer call it.
- (instancetype)initWithCompatTitle:(NSString *)title
                               image:(nullable UIImage *)image
                          identifier:(nullable UIMenuIdentifier)identifier
                             options:(UIMenuOptions)options
                            children:(NSArray<UIMenuElement *> *)children NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTitle:image:identifier:options:children:));
/// Reads a menu from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// A copy of the menu, with the same identifier, holding other children.
- (UIMenu *)menuByReplacingChildren:(NSArray<UIMenuElement *> *)newChildren;

@end

/// The class factories, which Swift reaches through the initializer of the overlay.
@interface UIMenu (UIMenuFactories)

/// A menu with an empty title, no image, a generated identifier and no options.
+ (UIMenu *)menuWithChildren:(NSArray<UIMenuElement *> *)children API_AVAILABLE(ios(14.0)) NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:options:children:) instead") API_UNAVAILABLE(watchos);
/// A menu with a title, no image, a generated identifier and no options.
+ (UIMenu *)menuWithTitle:(NSString *)title
                 children:(NSArray<UIMenuElement *> *)children NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:options:children:) instead") API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A menu with every value given; a nil identifier is generated.
+ (UIMenu *)menuWithTitle:(NSString *)title
                    image:(nullable UIImage *)image
               identifier:(nullable UIMenuIdentifier)identifier
                  options:(UIMenuOptions)options
                 children:(NSArray<UIMenuElement *> *)children NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:options:children:) instead") API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// The application menu.
extern const UIMenuIdentifier UIMenuApplication API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The File menu.
extern const UIMenuIdentifier UIMenuFile API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The Edit menu.
extern const UIMenuIdentifier UIMenuEdit API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The View menu.
extern const UIMenuIdentifier UIMenuView API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The Window menu.
extern const UIMenuIdentifier UIMenuWindow API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The Help menu.
extern const UIMenuIdentifier UIMenuHelp API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The about group of the main menu.
extern const UIMenuIdentifier UIMenuAbout API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The preferences group of the main menu.
extern const UIMenuIdentifier UIMenuPreferences API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The services group of the main menu.
extern const UIMenuIdentifier UIMenuServices API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The hide group of the main menu.
extern const UIMenuIdentifier UIMenuHide API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The quit group of the main menu.
extern const UIMenuIdentifier UIMenuQuit API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The new item group of the main menu.
extern const UIMenuIdentifier UIMenuNewItem API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// The new scene group of the main menu.
extern const UIMenuIdentifier UIMenuNewScene API_DEPRECATED_WITH_REPLACEMENT("UIMenuNewItem", ios(13.0, 26.0)) API_UNAVAILABLE(watchos);
/// The open group of the main menu.
extern const UIMenuIdentifier UIMenuOpen API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The open recent group of the main menu.
extern const UIMenuIdentifier UIMenuOpenRecent API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The close group of the main menu.
extern const UIMenuIdentifier UIMenuClose API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The print group of the main menu.
extern const UIMenuIdentifier UIMenuPrint API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The document group of the main menu.
extern const UIMenuIdentifier UIMenuDocument API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// The undo redo group of the main menu.
extern const UIMenuIdentifier UIMenuUndoRedo API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The standard edit group of the main menu.
extern const UIMenuIdentifier UIMenuStandardEdit API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The find group of the main menu.
extern const UIMenuIdentifier UIMenuFind API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The find panel group of the main menu.
extern const UIMenuIdentifier UIMenuFindPanel API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// The replace group of the main menu.
extern const UIMenuIdentifier UIMenuReplace API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The share group of the main menu.
extern const UIMenuIdentifier UIMenuShare API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The text style group of the main menu.
extern const UIMenuIdentifier UIMenuTextStyle API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The spelling group of the main menu.
extern const UIMenuIdentifier UIMenuSpelling API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The spelling panel group of the main menu.
extern const UIMenuIdentifier UIMenuSpellingPanel API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The spelling options group of the main menu.
extern const UIMenuIdentifier UIMenuSpellingOptions API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The substitutions group of the main menu.
extern const UIMenuIdentifier UIMenuSubstitutions API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The substitutions panel group of the main menu.
extern const UIMenuIdentifier UIMenuSubstitutionsPanel API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The substitution options group of the main menu.
extern const UIMenuIdentifier UIMenuSubstitutionOptions API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The transformations group of the main menu.
extern const UIMenuIdentifier UIMenuTransformations API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The speech group of the main menu.
extern const UIMenuIdentifier UIMenuSpeech API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The lookup group of the main menu.
extern const UIMenuIdentifier UIMenuLookup API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The learn group of the main menu.
extern const UIMenuIdentifier UIMenuLearn API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The format group of the main menu.
extern const UIMenuIdentifier UIMenuFormat API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The auto fill group of the main menu.
extern const UIMenuIdentifier UIMenuAutoFill API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// The font group of the main menu.
extern const UIMenuIdentifier UIMenuFont API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The text size group of the main menu.
extern const UIMenuIdentifier UIMenuTextSize API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The text color group of the main menu.
extern const UIMenuIdentifier UIMenuTextColor API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The text style pasteboard group of the main menu.
extern const UIMenuIdentifier UIMenuTextStylePasteboard API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The text group of the main menu.
extern const UIMenuIdentifier UIMenuText API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The writing direction group of the main menu.
extern const UIMenuIdentifier UIMenuWritingDirection API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The alignment group of the main menu.
extern const UIMenuIdentifier UIMenuAlignment API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The toolbar group of the main menu.
extern const UIMenuIdentifier UIMenuToolbar API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The sidebar group of the main menu.
extern const UIMenuIdentifier UIMenuSidebar API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// The fullscreen group of the main menu.
extern const UIMenuIdentifier UIMenuFullscreen API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The minimize and zoom group of the main menu.
extern const UIMenuIdentifier UIMenuMinimizeAndZoom API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The bring all to front group of the main menu.
extern const UIMenuIdentifier UIMenuBringAllToFront API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The menu bar itself, which holds the others.
extern const UIMenuIdentifier UIMenuRoot API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
