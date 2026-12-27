/// Toolbars and toolbar items.
#ifndef __HITOOLBAR__
#define __HITOOLBAR__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIObject.h>
#include <HIToolbox/Menus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HI toolbar ref type.
typedef HIObjectRef HIToolbarRef;

/// The HI toolbar item ref type.
typedef HIObjectRef HIToolbarItemRef;

/// HI toolbar identifier key.
#define kHIToolbarIdentifierKey CFSTR ("identifier")

/// HI toolbar data key.
#define kHIToolbarDataKey CFSTR ("data")

/// HI toolbar separator identifier.
#define kHIToolbarSeparatorIdentifier CFSTR ("com.apple.hitoolbox.toolbar.separator")

/// HI toolbar space identifier.
#define kHIToolbarSpaceIdentifier CFSTR ("com.apple.hitoolbox.toolbar.space")

/// HI toolbar flexible space identifier.
#define kHIToolbarFlexibleSpaceIdentifier CFSTR ("com.apple.hitoolbox.toolbar.flexiblespace")

/// HI toolbar customize identifier.
#define kHIToolbarCustomizeIdentifier CFSTR ("com.apple.hitoolbox.toolbar.customize")

/// HI toolbar print item identifier.
#define kHIToolbarPrintItemIdentifier CFSTR ("com.apple.hitoolbox.toolbar.print")

/// HI toolbar fonts item identifier.
#define kHIToolbarFontsItemIdentifier CFSTR ("com.apple.hitoolbox.toolbar.fonts")

/// HI toolbar display mode values.
enum {
    /// HI toolbar display mode: default.
    kHIToolbarDisplayModeDefault = 0,
    /// HI toolbar display mode: icon and label.
    kHIToolbarDisplayModeIconAndLabel = 1,
    /// HI toolbar display mode: icon only.
    kHIToolbarDisplayModeIconOnly = 2,
    /// HI toolbar display mode: label only.
    kHIToolbarDisplayModeLabelOnly = 3
};

/// The HI toolbar display mode type.
typedef UInt32 HIToolbarDisplayMode;

/// HI toolbar display size values.
enum {
    /// HI toolbar display size: default.
    kHIToolbarDisplaySizeDefault = 0,
    /// HI toolbar display size: normal.
    kHIToolbarDisplaySizeNormal = 1,
    /// HI toolbar display size: small.
    kHIToolbarDisplaySizeSmall = 2
};

/// The HI toolbar display size type.
typedef UInt32 HIToolbarDisplaySize;

/// HI toolbar values.
enum {
    /// HI toolbar: no attributes.
    kHIToolbarNoAttributes = 0,
    /// HI toolbar: auto saves config.
    kHIToolbarAutoSavesConfig = (1 << 0),
    /// HI toolbar: is configurable.
    kHIToolbarIsConfigurable = (1 << 1),
    /// HI toolbar: valid attrs.
    kHIToolbarValidAttrs = kHIToolbarAutoSavesConfig | kHIToolbarIsConfigurable
};

/// HI values.
enum {
    /// HI: command customize toolbar.
    kHICommandCustomizeToolbar = 'tcfg',
    /// HI: command show toolbar.
    kHICommandShowToolbar = 'tbsh',
    /// HI: command hide toolbar.
    kHICommandHideToolbar = 'tbhd',
    /// HI: command toggle toolbar.
    kHICommandToggleToolbar = 'tbtg',
    /// HI: command toggle all toolbars.
    kHICommandToggleAllToolbars = 'tbta',
    /// HI: command cycle toolbar mode smaller.
    kHICommandCycleToolbarModeSmaller = 'tbms',
    /// HI: command cycle toolbar mode larger.
    kHICommandCycleToolbarModeLarger = 'tbml',
    /// HI: toolbar command press action.
    kHIToolbarCommandPressAction = 'tbpr'
};

/// Constants.
enum {
    /// Event param toolbar.
    kEventParamToolbar = 'tbar',
    /// Event param toolbar item.
    kEventParamToolbarItem = 'tbit',
    /// Event param toolbar item identifier.
    kEventParamToolbarItemIdentifier = 'tbii',
    /// Event param toolbar item config data.
    kEventParamToolbarItemConfigData = 'tbid',
    /// Type HI toolbar ref.
    typeHIToolbarRef = 'tbar',
    /// Type HI toolbar item ref.
    typeHIToolbarItemRef = 'tbit'
};

/// Constants.
enum {
    /// Event toolbar get default identifiers.
    kEventToolbarGetDefaultIdentifiers = 1
};

/// Constants.
enum {
    /// Event toolbar get allowed identifiers.
    kEventToolbarGetAllowedIdentifiers = 2
};

/// Constants.
enum {
    /// Event toolbar get selectable identifiers.
    kEventToolbarGetSelectableIdentifiers = 10
};

/// Constants.
enum {
    /// Event toolbar create item with identifier.
    kEventToolbarCreateItemWithIdentifier = 3
};

/// Constants.
enum {
    /// Event toolbar create item from drag.
    kEventToolbarCreateItemFromDrag = 4
};

/// Constants.
enum {
    /// Event toolbar item added.
    kEventToolbarItemAdded = 5
};

/// Constants.
enum {
    /// Event toolbar item removed.
    kEventToolbarItemRemoved = 6
};

/// Constants.
enum {
    /// Event toolbar display mode changed.
    kEventToolbarDisplayModeChanged = 7
};

/// Constants.
enum {
    /// Event toolbar display size changed.
    kEventToolbarDisplaySizeChanged = 8
};

/// Constants.
enum {
    /// Event toolbar layout changed.
    kEventToolbarLayoutChanged = 9
};

/// Constants.
enum {
    /// Event toolbar begin multi change.
    kEventToolbarBeginMultiChange = 12
};

/// Constants.
enum {
    /// Event toolbar end multi change.
    kEventToolbarEndMultiChange = 13
};

/// Constants.
enum {
    /// Event toolbar item image changed.
    kEventToolbarItemImageChanged = 1
};

/// Constants.
enum {
    /// Event toolbar item label changed.
    kEventToolbarItemLabelChanged = 2
};

/// Constants.
enum {
    /// Event toolbar item help text changed.
    kEventToolbarItemHelpTextChanged = 3
};

/// Constants.
enum {
    /// Event toolbar item command ID changed.
    kEventToolbarItemCommandIDChanged = 4
};

/// Constants.
enum {
    /// Event toolbar item get persistent data.
    kEventToolbarItemGetPersistentData = 5
};

/// Constants.
enum {
    /// Event toolbar item create custom view.
    kEventToolbarItemCreateCustomView = 6
};

/// Constants.
enum {
    /// Event toolbar item enabled state changed.
    kEventToolbarItemEnabledStateChanged = 7
};

/// Constants.
enum {
    /// Event toolbar item selected state changed.
    kEventToolbarItemSelectedStateChanged = 12
};

/// Constants.
enum {
    /// Event toolbar item perform action.
    kEventToolbarItemPerformAction = 8
};

/// Constants.
enum {
    /// Event toolbar item would accept drop.
    kEventToolbarItemWouldAcceptDrop = 10
};

/// Constants.
enum {
    /// Event toolbar item accept drop.
    kEventToolbarItemAcceptDrop = 11
};

/// Constants.
enum {
    /// Event param toolbar display mode.
    kEventParamToolbarDisplayMode = 'tbdm',
    /// Event param toolbar display size.
    kEventParamToolbarDisplaySize = 'tbds',
    /// Type HI toolbar display mode.
    typeHIToolbarDisplayMode = 'tbdm',
    /// Type HI toolbar display size.
    typeHIToolbarDisplaySize = 'tbds'
};

/// Constants.
enum {
    /// Event toolbar item view config for mode.
    kEventToolbarItemViewConfigForMode = 3
};

/// Constants.
enum {
    /// Event toolbar item view config for size.
    kEventToolbarItemViewConfigForSize = 4
};

/// Constants.
enum {
    /// Event toolbar item view enter config mode.
    kEventToolbarItemViewEnterConfigMode = 5
};

/// Constants.
enum {
    /// Event toolbar item view exit config mode.
    kEventToolbarItemViewExitConfigMode = 6
};

/// HI toolbar item values.
enum {
    /// HI toolbar item: no attributes.
    kHIToolbarItemNoAttributes = 0,
    /// HI toolbar item: allow duplicates.
    kHIToolbarItemAllowDuplicates = (1 << 0),
    /// HI toolbar item: cant be removed.
    kHIToolbarItemCantBeRemoved = (1 << 1),
    /// HI toolbar item: anchored left.
    kHIToolbarItemAnchoredLeft = (1 << 2),
    /// HI toolbar item: is separator.
    kHIToolbarItemIsSeparator = (1 << 3),
    /// HI toolbar item: send cmd to user focus.
    kHIToolbarItemSendCmdToUserFocus = (1 << 4),
    /// HI toolbar item: label disabled.
    kHIToolbarItemLabelDisabled = (1 << 5),
    /// HI toolbar item: disabled.
    kHIToolbarItemDisabled = (1 << 6),
    /// HI toolbar item: selected.
    kHIToolbarItemSelected = (1 << 7),
    /// HI toolbar item: valid attrs.
    kHIToolbarItemValidAttrs = kHIToolbarItemAllowDuplicates | kHIToolbarItemIsSeparator | kHIToolbarItemCantBeRemoved | kHIToolbarItemAnchoredLeft | kHIToolbarItemSendCmdToUserFocus | kHIToolbarItemLabelDisabled | kHIToolbarItemDisabled | kHIToolbarItemSelected,
    /// HI toolbar item: mutable attrs.
    kHIToolbarItemMutableAttrs = kHIToolbarItemCantBeRemoved | kHIToolbarItemAnchoredLeft | kHIToolbarItemLabelDisabled | kHIToolbarItemDisabled | kHIToolbarItemSelected
};

/// The HIObject class identifier of the HI toolbar item.
#define kHIToolbarItemClassID CFSTR ("com.apple.hitoolbaritem")

#if !__LP64__

/// Makes a toolbar, which windows can share. It needs an identifier.
extern OSStatus HIToolbarCreate(CFStringRef inIdentifier, OptionBits inAttributes, HIToolbarRef *outToolbar);

/// Gives a toolbar's attributes.
extern OSStatus HIToolbarGetAttributes(HIToolbarRef inToolbar, OptionBits *outAttributes);

/// Sets some of a toolbar's attributes and clears others.
extern OSStatus HIToolbarChangeAttributes(HIToolbarRef inToolbar, OptionBits inAttrsToSet, OptionBits inAttrsToClear);

/// Tells whether a toolbar shows its items' icons, labels or both.
extern OSStatus HIToolbarGetDisplayMode(HIToolbarRef inToolbar, HIToolbarDisplayMode *outDisplayMode);

/// Chooses whether a toolbar shows its items' icons, labels or both.
extern OSStatus HIToolbarSetDisplayMode(HIToolbarRef inToolbar, HIToolbarDisplayMode inDisplayMode);

/// Gives the size a toolbar shows its items at.
extern OSStatus HIToolbarGetDisplaySize(HIToolbarRef inToolbar, HIToolbarDisplaySize *outSize);

/// Sets the size a toolbar shows its items at.
extern OSStatus HIToolbarSetDisplaySize(HIToolbarRef inToolbar, HIToolbarDisplaySize inSize);

/// Gives a toolbar's identifier, which the caller releases.
extern OSStatus HIToolbarCopyIdentifier(HIToolbarRef inToolbar, CFStringRef *outIdentifier);

/// Replaces a toolbar's items with new ones. Each entry is an identifier, or a dictionary with one and the item's data.
extern OSStatus HIToolbarSetItemsWithIdentifiers(HIToolbarRef inToolbar, CFArrayRef inArray);

/// Gives an array of a toolbar's items, which the caller releases.
extern OSStatus HIToolbarCopyItems(HIToolbarRef inToolbar, CFArrayRef *outItems);

/// Makes an item: the delegate's for the identifier, or else a standard one. It isn't put in the toolbar.
extern OSStatus HIToolbarCreateItemWithIdentifier(HIToolbarRef inToolbar, CFStringRef inIdentifier, CFTypeRef inConfigData, HIToolbarItemRef *outItem);

/// Puts an item in a toolbar, at an index that counts from 0.
extern OSStatus HIToolbarInsertItemAtIndex(HIToolbarRef inToolbar, HIToolbarItemRef inItem, CFIndex inIndex);

/// Puts an item after a toolbar's others.
extern OSStatus HIToolbarAppendItem(HIToolbarRef inToolbar, HIToolbarItemRef inItem);

/// Takes the item at an index out of a toolbar.
extern OSStatus HIToolbarRemoveItemAtIndex(HIToolbarRef inToolbar, CFIndex inIndex);

/// Sets the object a toolbar asks for its items.
extern OSStatus HIToolbarSetDelegate(HIToolbarRef inToolbar, HIObjectRef inDelegate);

/// Answers the object a toolbar asks for its items.
extern HIObjectRef HIToolbarGetDelegate(HIToolbarRef inToolbar);

/// Makes a toolbar item, which is in no toolbar yet.
extern OSStatus HIToolbarItemCreate(CFStringRef inIdentifier, OptionBits inOptions, HIToolbarItemRef *outItem);

/// Gives an item's identifier, which the caller releases.
extern OSStatus HIToolbarItemCopyIdentifier(HIToolbarItemRef inItem, CFStringRef *outIdentifier);

/// Gives an item's attributes in the windows that have none of their own.
extern OSStatus HIToolbarItemGetAttributes(HIToolbarItemRef inItem, OptionBits *outAttributes);

/// Sets some of an item's attributes and clears others; not all can change.
extern OSStatus HIToolbarItemChangeAttributes(HIToolbarItemRef inItem, OptionBits inAttrsToSet, OptionBits inAttrsToClear);

/// Gives an item's attributes in a window, and which of them are the window's own.
extern OSStatus HIToolbarItemGetAttributesInWindow(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits *outOverriddenAttributes, OptionBits *outCombinedAttributes);

/// Changes an item's attributes in one window only, or stops them from being its own.
extern OSStatus HIToolbarItemChangeAttributesInWindow(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits inAttrsToSet, OptionBits inAttrsToClear, OptionBits inAttrsToNoLongerOverride);

/// Gives the item selected in a window, or NULL.
extern OSStatus HIToolbarGetSelectedItemInWindow(HIToolbarRef inToolbar, WindowRef inWindow, HIToolbarItemRef *outItem);

/// Sets the text shown with an item.
extern OSStatus HIToolbarItemSetLabel(HIToolbarItemRef inItem, CFStringRef inLabel);

/// Gives the text shown with an item, which the caller releases.
extern OSStatus HIToolbarItemCopyLabel(HIToolbarItemRef inItem, CFStringRef *outLabel);

/// Sets an item's help tag, and its longer one or NULL.
extern OSStatus HIToolbarItemSetHelpText(HIToolbarItemRef inItem, CFStringRef inShortText, CFStringRef inLongText);

/// Gives an item's help texts, which the caller releases. Either output can be NULL.
extern OSStatus HIToolbarItemCopyHelpText(HIToolbarItemRef inItem, CFStringRef *outShortText, CFStringRef *outLongText);

/// Sets the command an item sends when it is clicked.
extern OSStatus HIToolbarItemSetCommandID(HIToolbarItemRef inItem, MenuCommand inCommandID);

/// Gives the command an item sends when it is clicked.
extern OSStatus HIToolbarItemGetCommandID(HIToolbarItemRef inItem, MenuCommand *outCommandID);

/// Sets an item's icon.
extern OSStatus HIToolbarItemSetIconRef(HIToolbarItemRef inItem, IconRef inIcon);

/// Gives an item's icon.
extern OSStatus HIToolbarItemCopyIconRef(HIToolbarItemRef inItem, IconRef *outIcon);

/// Sets an item's image, which it retains.
extern OSStatus HIToolbarItemSetImage(HIToolbarItemRef inItem, CGImageRef inImage);

/// Gives an item's image, retained for the caller, or NULL.
extern OSStatus HIToolbarItemCopyImage(HIToolbarItemRef inItem, CGImageRef *outImage);

/// Sets an item's menu, which it retains, or removes it.
extern OSStatus HIToolbarItemSetMenu(HIToolbarItemRef inItem, MenuRef inMenu);

/// Gives an item's menu, retained for the caller, or NULL.
extern OSStatus HIToolbarItemCopyMenu(HIToolbarItemRef inItem, MenuRef *outMenu);

/// Answers the toolbar an item is in, or NULL.
extern HIToolbarRef HIToolbarItemGetToolbar(HIToolbarItemRef inItem);

/// Answers whether an item is enabled.
extern Boolean HIToolbarItemIsEnabled(HIToolbarItemRef inItem);

/// Enables or disables an item.
extern OSStatus HIToolbarItemSetEnabled(HIToolbarItemRef inItem, Boolean inEnabled);

/// Says that the data an item saves with its toolbar has changed.
extern OSStatus HIToolbarItemConfigDataChanged(HIToolbarItemRef inItem);

/// Gives a window a toolbar, which it retains, or takes away the one it has.
extern OSStatus SetWindowToolbar(WindowRef inWindow, HIToolbarRef inToolbar);

/// Gives a window's toolbar, which the caller doesn't own, or NULL.
extern OSStatus GetWindowToolbar(WindowRef inWindow, HIToolbarRef *outToolbar);

/// Shows or hides a window's toolbar.
extern OSStatus ShowHideWindowToolbar(WindowRef inWindow, Boolean inShow, Boolean inAnimate);

/// Answers whether a window has a toolbar that is shown.
extern Boolean IsWindowToolbarVisible(WindowRef inWindow);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HITOOLBAR__ */
