#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSUserInterfaceValidation.h>

@class NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// The three values of a two-or-three-state element such as a menu item
/// with a check mark.
typedef NS_ENUM(NSInteger, NSControlStateValue) {
    /// A dash: some of what the item stands for is on.
    NSControlStateValueMixed = -1,
    /// No mark.
    NSControlStateValueOff = 0,
    /// A check mark.
    NSControlStateValueOn = 1,
};

/// One entry of a menu: a title, an action to send, a key equivalent, or a
/// submenu to open. A separator is an item that only draws a line. An item
/// belongs to at most one menu, and that menu owns it.
NS_SWIFT_UI_ACTOR
@interface NSMenuItem : NSObject <NSCopying, NSValidatedUserInterfaceItem>

/// Makes an item with the title "NSMenuItem", no action and no key equivalent.
- (instancetype)init;
/// Makes an item. The key equivalent's modifier mask starts as the command key.
- (instancetype)initWithTitle:(NSString *)string action:(nullable SEL)selector keyEquivalent:(NSString *)charCode NS_DESIGNATED_INITIALIZER;

/// A separator: it has no title or action, and is never enabled.
+ (NSMenuItem *)separatorItem NS_SWIFT_NAME(separator());
/// A heading that groups the items that follow it; the title is all it has.
+ (NSMenuItem *)sectionHeaderWithTitle:(NSString *)title NS_SWIFT_NAME(sectionHeader(title:));

/// The menu the item is in, or nil. Not retained.
@property (nullable, weak) NSMenu *menu;
/// The text of the item.
@property (copy) NSString *title;
/// The action the item sends, or nil.
@property (nullable) SEL action;
/// The object the action goes to, or nil to find a target along the responder chain. Not retained.
@property (nullable, weak) id target;
/// The key that chooses the item with the menu's modifier keys held; empty if none.
@property (copy) NSString *keyEquivalent;
/// The modifier keys that go with the key equivalent: the command key unless set otherwise.
@property NSEventModifierFlags keyEquivalentModifierMask;
/// Whether the key equivalent still chooses the item while it is hidden.
@property BOOL allowsKeyEquivalentWhenHidden;
/// A number the program may use to tell items apart.
@property NSInteger tag;
/// Whether the item has a check mark, a dash, or neither.
@property NSControlStateValue state;
/// Whether the item can be chosen. A menu that enables its items itself sets it on every update.
@property (getter=isEnabled) BOOL enabled NS_SWIFT_NAME(isEnabled);
/// Whether the item is left out of the menu as shown.
@property (getter=isHidden) BOOL hidden NS_SWIFT_NAME(isHidden);
/// Whether the item or an item above it in the menu tree is hidden.
@property (readonly, getter=isHiddenOrHasHiddenAncestor) BOOL hiddenOrHasHiddenAncestor NS_SWIFT_NAME(isHiddenOrHasHiddenAncestor);
/// Whether the item is a separator.
@property (readonly, getter=isSeparatorItem) BOOL separatorItem NS_SWIFT_NAME(isSeparatorItem);
/// Whether the item is a section header.
@property (readonly, getter=isSectionHeader) BOOL sectionHeader NS_SWIFT_NAME(isSectionHeader);
/// The menu the item opens, or nil. Setting it makes this item the menu's parent.
@property (nullable, strong) NSMenu *submenu;
/// Whether the item has a submenu.
@property (readonly) BOOL hasSubmenu;
/// The item whose submenu holds this one, or nil.
@property (nullable, readonly, strong) NSMenuItem *parentItem NS_SWIFT_NAME(parentItem);
/// An object the program associates with the item.
@property (nullable, strong) id representedObject;
/// How far the title is indented, from 0 to 15.
@property NSInteger indentationLevel;
/// The text shown when the pointer rests on the item.
@property (nullable, copy) NSString *toolTip;

@end

NS_ASSUME_NONNULL_END
