#import <UIKit/UIMenu.h>
#import <UIKit/UIAction.h>
#import <UIKit/UICommand.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

@class UIMenuSystem;

/// Edits a menu tree while a menu system is being built: finds menus,
/// actions and commands anywhere in it, and replaces, inserts and removes
/// them. An edit naming something the tree does not have changes nothing.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIMenuBuilder

/// The menu system being built.
@property (nonatomic, readonly) UIMenuSystem *system;
/// The menu with the identifier, anywhere in the tree.
- (nullable UIMenu *)menuForIdentifier:(UIMenuIdentifier)identifier NS_SWIFT_NAME(menu(for:));
/// The action with the identifier, anywhere in the tree.
- (nullable UIAction *)actionForIdentifier:(UIActionIdentifier)identifier NS_SWIFT_NAME(action(for:));
/// The command with the action and property list, anywhere in the tree.
- (nullable UICommand *)commandForAction:(SEL)action propertyList:(nullable id)propertyList NS_REFINED_FOR_SWIFT;
/// Puts a menu where the menu with the identifier was.
- (void)replaceMenuForIdentifier:(UIMenuIdentifier)replacedIdentifier withMenu:(UIMenu *)replacementMenu NS_SWIFT_NAME(replace(menu:with:));
/// Gives the menu with the identifier the children the block makes from its current ones.
- (void)replaceChildrenOfMenuForIdentifier:(UIMenuIdentifier)parentIdentifier fromChildrenBlock:(NSArray<UIMenuElement *> *(NS_NOESCAPE ^)(NSArray<UIMenuElement *> *))childrenBlock NS_SWIFT_NAME(replaceChildren(ofMenu:from:));
/// Puts elements where the menu with the identifier was.
- (void)replaceMenuForIdentifier:(UIMenuIdentifier)replacedIdentifier withElements:(NSArray<UIMenuElement *> *)replacementElements API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(replace(menu:with:));
/// Puts elements where the action with the identifier was.
- (void)replaceActionForIdentifier:(UIActionIdentifier)replacedIdentifier withElements:(NSArray<UIMenuElement *> *)replacementElements API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(replace(action:with:));
/// Puts elements where the command with the action and property list was.
- (void)replaceCommandForAction:(SEL)replacedAction propertyList:(nullable id)replacedPropertyList withElements:(NSArray<UIMenuElement *> *)replacementElements API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Puts a menu just before the menu with the identifier.
- (void)insertSiblingMenu:(UIMenu *)siblingMenu beforeMenuForIdentifier:(UIMenuIdentifier)siblingIdentifier NS_SWIFT_NAME(insertSibling(_:beforeMenu:));
/// Puts elements just before the menu with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements beforeMenuForIdentifier:(UIMenuIdentifier)siblingIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:beforeMenu:));
/// Puts elements just after the menu with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements afterMenuForIdentifier:(UIMenuIdentifier)siblingIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:afterMenu:));
/// Puts a menu just after the menu with the identifier.
- (void)insertSiblingMenu:(UIMenu *)siblingMenu afterMenuForIdentifier:(UIMenuIdentifier)siblingIdentifier NS_SWIFT_NAME(insertSibling(_:afterMenu:));
/// Puts a menu first in the menu with the identifier.
- (void)insertChildMenu:(UIMenu *)childMenu atStartOfMenuForIdentifier:(UIMenuIdentifier)parentIdentifier NS_SWIFT_NAME(insertChild(_:atStartOfMenu:));
/// Puts elements just before the action with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements beforeActionForIdentifier:(UIActionIdentifier)siblingIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:beforeAction:));
/// Puts elements just after the action with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements afterActionForIdentifier:(UIActionIdentifier)siblingIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:afterAction:));
/// Puts elements just before the command with the action and property list.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements beforeCommandForAction:(SEL)siblingAction propertyList:(nullable id)siblingPropertyList API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Puts elements just after the command with the action and property list.
- (void)insertElements:(NSArray<UIMenuElement *> *)insertedElements afterCommandForAction:(SEL)siblingAction propertyList:(nullable id)siblingPropertyList API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Puts elements first in the menu with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)childElements atStartOfMenuForIdentifier:(UIMenuIdentifier)parentIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:atStartOfMenu:));
/// Puts a menu last in the menu with the identifier.
- (void)insertChildMenu:(UIMenu *)childMenu atEndOfMenuForIdentifier:(UIMenuIdentifier)parentIdentifier NS_SWIFT_NAME(insertChild(_:atEndOfMenu:));
/// Puts elements last in the menu with the identifier.
- (void)insertElements:(NSArray<UIMenuElement *> *)childElements atEndOfMenuForIdentifier:(UIMenuIdentifier)parentIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(insertElements(_:atEndOfMenu:));
/// Takes the menu with the identifier out of the tree.
- (void)removeMenuForIdentifier:(UIMenuIdentifier)removedIdentifier NS_SWIFT_NAME(remove(menu:));
/// Takes the action with the identifier out of the tree.
- (void)removeActionForIdentifier:(UIActionIdentifier)removedIdentifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(remove(action:));
/// Takes the command with the action and property list out of the tree.
- (void)removeCommandForAction:(SEL)removedAction propertyList:(nullable id)removedPropertyList API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

@end

/// What responders do for menu systems.
@interface UIResponder (UIMenuBuilding)

/// Adds to or changes the menus being built; a plain responder leaves them alone.
- (void)buildMenuWithBuilder:(id<UIMenuBuilder>)builder API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Updates a command this responder performs before it is shown; a plain
/// responder leaves it alone.
- (void)validateCommand:(UICommand *)command API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
