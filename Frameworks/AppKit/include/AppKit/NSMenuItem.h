#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSMenu, NSImage, NSView, NSMenuItemBadge;

NS_ASSUME_NONNULL_BEGIN

/// One entry of a menu: a title, an action to send, a key equivalent, or a
/// submenu to open. A separator is an item that only draws a line. An item
/// belongs to at most one menu, and that menu owns it.
NS_SWIFT_UI_ACTOR
@interface NSMenuItem : NSObject <NSCopying, NSValidatedUserInterfaceItem>

/// Makes an item with the title "NSMenuItem", no action and no key equivalent.
- (instancetype)init;
/// Makes an item. The key equivalent's modifier mask starts as the command key.
- (instancetype)initWithTitle:(NSString *)string action:(nullable SEL)selector keyEquivalent:(NSString *)charCode NS_DESIGNATED_INITIALIZER;
/// Makes an item from an archive, with its submenu.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Writes the item to an archive.
- (void)encodeWithCoder:(NSCoder *)coder;

/// A separator: it has no title or action, and is never enabled.
+ (NSMenuItem *)separatorItem NS_SWIFT_NAME(separator());
/// A heading that groups the items that follow it; the title is all it has.
+ (NSMenuItem *)sectionHeaderWithTitle:(NSString *)title NS_REFINED_FOR_SWIFT;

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
/// An object the program associates with the item.
@property (nullable, strong) id representedObject;
/// How far the title is indented, from 0 to 15.
@property NSInteger indentationLevel;
/// The text shown when the pointer rests on the item.
@property (nullable, copy) NSString *toolTip;

/// Whether the key equivalents the user set in the system's settings replace the items' own. Yes by default.
@property (class) BOOL usesUserKeyEquivalents;
/// The key equivalent the user set for the item: empty, as none are read here.
@property (readonly, copy) NSString *userKeyEquivalent;
/// A name that identifies the item to the program.
@property (nullable, copy) NSUserInterfaceItemIdentifier identifier;
/// The title with attributes, shown in place of the plain title when set.
@property (nullable, copy) NSAttributedString *attributedTitle;
/// A second line of text under the title.
@property (nullable, copy) NSString *subtitle;
/// Whether the key equivalent follows the keyboard layout. Yes by default.
@property BOOL allowsAutomaticKeyEquivalentLocalization;
/// Whether the key equivalent is mirrored in right-to-left interfaces. Yes by default.
@property BOOL allowsAutomaticKeyEquivalentMirroring;
/// The image shown beside the title.
@property (nullable, strong) NSImage *image;
/// Whether the image shows.
@property NSMenuItemImageVisibility preferredImageVisibility;
/// The image the state column shows for the on state.
@property (null_resettable, strong) NSImage *onStateImage;
/// The image the state column shows for the off state; none by default.
@property (nullable, strong) NSImage *offStateImage;
/// The image the state column shows for the mixed state.
@property (null_resettable, strong) NSImage *mixedStateImage;
/// Whether the item stands in for the one before it when its modifier keys are held.
@property (getter=isAlternate) BOOL alternate NS_SWIFT_NAME(isAlternate);
/// A view shown in place of the title.
@property (nullable, strong) NSView *view;
/// Whether the item is the highlighted one of a menu being tracked.
@property (readonly, getter=isHighlighted) BOOL highlighted NS_SWIFT_NAME(isHighlighted);

/// New items for the system's writing tools: one item whose submenu holds the tools, each sending showWritingTools:.
@property (class, readonly, copy) NSArray<NSMenuItem *> *writingToolsItems API_AVAILABLE(macos(15.2));
/// The badge shown beside the title, or nil.
@property (nullable, copy) NSMenuItemBadge *badge API_AVAILABLE(macos(14.0));
/// Does nothing: titles have no mnemonics.
- (void)setMnemonicLocation:(NSUInteger)location API_DEPRECATED("", macos(10.0,10.6));
/// Where the mnemonic is in the title; always NSNotFound.
- (NSUInteger)mnemonicLocation API_DEPRECATED("", macos(10.0,10.6));
/// The mnemonic character; always empty.
- (null_unspecified NSString *)mnemonic API_DEPRECATED("", macos(10.0,10.6));
/// Sets the title from the string with each single ampersand taken out and each double one made single.
- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand API_DEPRECATED_WITH_REPLACEMENT("setTitle:", macos(10.0,10.13));

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSMenuItem (UnretainedReferences)

/// The menu the item is in, or nil. Not retained.
@property (nullable, assign) NSMenu *menu;
/// The item whose submenu holds this one, or nil.
@property (nullable, readonly, assign) NSMenuItem *parentItem API_AVAILABLE(macos(10.6));

@end

NS_ASSUME_NONNULL_END
