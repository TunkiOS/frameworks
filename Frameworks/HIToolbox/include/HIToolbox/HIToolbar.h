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

#ifdef __cplusplus
}
#endif

#endif /* __HITOOLBAR__ */
