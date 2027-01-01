/// The Menu Manager: menus, menu items, the menu bar and contextual menus.
#ifndef __MENUS__
#define __MENUS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEventsCore.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/HIObject.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Text menu proc.
    textMenuProc = 0,
    /// HI menu append item.
    kHIMenuAppendItem = 0x0000FFFF
};

/// Constants.
enum {
    /// No mark.
    noMark = 0
};

/// Menu std menu values.
enum {
    /// Menu std menu: proc.
    kMenuStdMenuProc = 63,
    /// Menu std menu: bar proc.
    kMenuStdMenuBarProc = 63
};

/// Menu values.
enum {
    /// Menu: no modifiers.
    kMenuNoModifiers = 0,
    /// Menu: shift modifier.
    kMenuShiftModifier = (1 << 0),
    /// Menu: option modifier.
    kMenuOptionModifier = (1 << 1),
    /// Menu: control modifier.
    kMenuControlModifier = (1 << 2),
    /// Menu: no command modifier.
    kMenuNoCommandModifier = (1 << 3)
};

/// Menu values.
enum {
    /// Menu: no icon.
    kMenuNoIcon = 0,
    /// Menu: icon type.
    kMenuIconType = 1,
    /// Menu: shrink icon type.
    kMenuShrinkIconType = 2,
    /// Menu: small icon type.
    kMenuSmallIconType = 3,
    /// Menu: color icon type.
    kMenuColorIconType = 4,
    /// Menu: icon suite type.
    kMenuIconSuiteType = 5,
    /// Menu: icon ref type.
    kMenuIconRefType = 6,
    /// Menu: CG image ref type.
    kMenuCGImageRefType = 7,
    /// Menu: system icon selector type.
    kMenuSystemIconSelectorType = 8,
    /// Menu: icon resource type.
    kMenuIconResourceType = 9
};

/// Menu values.
enum {
    /// Menu: null glyph.
    kMenuNullGlyph = 0x00,
    /// Menu: tab right glyph.
    kMenuTabRightGlyph = 0x02,
    /// Menu: tab left glyph.
    kMenuTabLeftGlyph = 0x03,
    /// Menu: enter glyph.
    kMenuEnterGlyph = 0x04,
    /// Menu: shift glyph.
    kMenuShiftGlyph = 0x05,
    /// Menu: control glyph.
    kMenuControlGlyph = 0x06,
    /// Menu: option glyph.
    kMenuOptionGlyph = 0x07,
    /// Menu: space glyph.
    kMenuSpaceGlyph = 0x09,
    /// Menu: delete right glyph.
    kMenuDeleteRightGlyph = 0x0A,
    /// Menu: return glyph.
    kMenuReturnGlyph = 0x0B,
    /// Menu: return r 2 l glyph.
    kMenuReturnR2LGlyph = 0x0C,
    /// Menu: nonmarking return glyph.
    kMenuNonmarkingReturnGlyph = 0x0D,
    /// Menu: pencil glyph.
    kMenuPencilGlyph = 0x0F,
    /// Menu: downward arrow dashed glyph.
    kMenuDownwardArrowDashedGlyph = 0x10,
    /// Menu: command glyph.
    kMenuCommandGlyph = 0x11,
    /// Menu: checkmark glyph.
    kMenuCheckmarkGlyph = 0x12,
    /// Menu: diamond glyph.
    kMenuDiamondGlyph = 0x13,
    /// Menu: apple logo filled glyph.
    kMenuAppleLogoFilledGlyph = 0x14,
    /// Menu: paragraph korean glyph.
    kMenuParagraphKoreanGlyph = 0x15,
    /// Menu: delete left glyph.
    kMenuDeleteLeftGlyph = 0x17,
    /// Menu: left arrow dashed glyph.
    kMenuLeftArrowDashedGlyph = 0x18,
    /// Menu: up arrow dashed glyph.
    kMenuUpArrowDashedGlyph = 0x19,
    /// Menu: right arrow dashed glyph.
    kMenuRightArrowDashedGlyph = 0x1A,
    /// Menu: escape glyph.
    kMenuEscapeGlyph = 0x1B,
    /// Menu: clear glyph.
    kMenuClearGlyph = 0x1C,
    /// Menu: left double quotes japanese glyph.
    kMenuLeftDoubleQuotesJapaneseGlyph = 0x1D,
    /// Menu: right double quotes japanese glyph.
    kMenuRightDoubleQuotesJapaneseGlyph = 0x1E,
    /// Menu: trademark japanese glyph.
    kMenuTrademarkJapaneseGlyph = 0x1F,
    /// Menu: blank glyph.
    kMenuBlankGlyph = 0x61,
    /// Menu: page up glyph.
    kMenuPageUpGlyph = 0x62,
    /// Menu: caps lock glyph.
    kMenuCapsLockGlyph = 0x63,
    /// Menu: left arrow glyph.
    kMenuLeftArrowGlyph = 0x64,
    /// Menu: right arrow glyph.
    kMenuRightArrowGlyph = 0x65,
    /// Menu: northwest arrow glyph.
    kMenuNorthwestArrowGlyph = 0x66,
    /// Menu: help glyph.
    kMenuHelpGlyph = 0x67,
    /// Menu: up arrow glyph.
    kMenuUpArrowGlyph = 0x68,
    /// Menu: southeast arrow glyph.
    kMenuSoutheastArrowGlyph = 0x69,
    /// Menu: down arrow glyph.
    kMenuDownArrowGlyph = 0x6A,
    /// Menu: page down glyph.
    kMenuPageDownGlyph = 0x6B,
    /// Menu: apple logo outline glyph.
    kMenuAppleLogoOutlineGlyph = 0x6C,
    /// Menu: contextual menu glyph.
    kMenuContextualMenuGlyph = 0x6D,
    /// Menu: power glyph.
    kMenuPowerGlyph = 0x6E,
    /// Menu: f 1 glyph.
    kMenuF1Glyph = 0x6F,
    /// Menu: f 2 glyph.
    kMenuF2Glyph = 0x70,
    /// Menu: f 3 glyph.
    kMenuF3Glyph = 0x71,
    /// Menu: f 4 glyph.
    kMenuF4Glyph = 0x72,
    /// Menu: f 5 glyph.
    kMenuF5Glyph = 0x73,
    /// Menu: f 6 glyph.
    kMenuF6Glyph = 0x74,
    /// Menu: f 7 glyph.
    kMenuF7Glyph = 0x75,
    /// Menu: f 8 glyph.
    kMenuF8Glyph = 0x76,
    /// Menu: f 9 glyph.
    kMenuF9Glyph = 0x77,
    /// Menu: f 10 glyph.
    kMenuF10Glyph = 0x78,
    /// Menu: f 11 glyph.
    kMenuF11Glyph = 0x79,
    /// Menu: f 12 glyph.
    kMenuF12Glyph = 0x7A,
    /// Menu: f 13 glyph.
    kMenuF13Glyph = 0x87,
    /// Menu: f 14 glyph.
    kMenuF14Glyph = 0x88,
    /// Menu: f 15 glyph.
    kMenuF15Glyph = 0x89,
    /// Menu: control ISO glyph.
    kMenuControlISOGlyph = 0x8A,
    /// Menu: eject glyph.
    kMenuEjectGlyph = 0x8C,
    /// Menu: eisu glyph.
    kMenuEisuGlyph = 0x8D,
    /// Menu: kana glyph.
    kMenuKanaGlyph = 0x8E,
    /// Menu: f 16 glyph.
    kMenuF16Glyph = 0x8F,
    /// Menu: f 17 glyph.
    kMenuF17Glyph = 0x90,
    /// Menu: f 18 glyph.
    kMenuF18Glyph = 0x91,
    /// Menu: f 19 glyph.
    kMenuF19Glyph = 0x92
};

/// The menu attributes type.
typedef UInt32 MenuAttributes;

/// Menu attr values.
enum {
    /// Menu attr: excludes mark column.
    kMenuAttrExcludesMarkColumn = (1 << 0),
    /// Menu attr: auto disable.
    kMenuAttrAutoDisable = (1 << 2),
    /// Menu attr: use pencil glyph.
    kMenuAttrUsePencilGlyph = (1 << 3),
    /// Menu attr: hidden.
    kMenuAttrHidden = (1 << 4),
    /// Menu attr: condense separators.
    kMenuAttrCondenseSeparators = (1 << 5),
    /// Menu attr: do not cache image.
    kMenuAttrDoNotCacheImage = (1 << 6),
    /// Menu attr: do not use user command keys.
    kMenuAttrDoNotUseUserCommandKeys = (1 << 7)
};

/// The menu item attributes type.
typedef UInt32 MenuItemAttributes;

/// Menu item attr values.
enum {
    /// Menu item attr: disabled.
    kMenuItemAttrDisabled = (1 << 0),
    /// Menu item attr: icon disabled.
    kMenuItemAttrIconDisabled = (1 << 1),
    /// Menu item attr: submenu parent choosable.
    kMenuItemAttrSubmenuParentChoosable = (1 << 2),
    /// Menu item attr: dynamic.
    kMenuItemAttrDynamic = (1 << 3),
    /// Menu item attr: not previous alternate.
    kMenuItemAttrNotPreviousAlternate = (1 << 4),
    /// Menu item attr: hidden.
    kMenuItemAttrHidden = (1 << 5),
    /// Menu item attr: separator.
    kMenuItemAttrSeparator = (1 << 6),
    /// Menu item attr: section header.
    kMenuItemAttrSectionHeader = (1 << 7),
    /// Menu item attr: ignore meta.
    kMenuItemAttrIgnoreMeta = (1 << 8),
    /// Menu item attr: auto repeat.
    kMenuItemAttrAutoRepeat = (1 << 9),
    /// Menu item attr: use virtual key.
    kMenuItemAttrUseVirtualKey = (1 << 10),
    /// Menu item attr: custom draw.
    kMenuItemAttrCustomDraw = (1 << 11),
    /// Menu item attr: include in cmd key matching.
    kMenuItemAttrIncludeInCmdKeyMatching = (1 << 12),
    /// Menu item attr: auto disable.
    kMenuItemAttrAutoDisable = (1 << 13),
    /// Menu item attr: update single item.
    kMenuItemAttrUpdateSingleItem = (1 << 14)
};

/// The menu tracking mode type.
typedef UInt32 MenuTrackingMode;

/// Menu tracking mode values.
enum {
    /// Menu tracking mode: mouse.
    kMenuTrackingModeMouse = 1,
    /// Menu tracking mode: keyboard.
    kMenuTrackingModeKeyboard = 2
};

/// The menu event options type.
typedef UInt32 MenuEventOptions;

/// Menu event values.
enum {
    /// Menu event: include disabled items.
    kMenuEventIncludeDisabledItems = 0x0001,
    /// Menu event: query only.
    kMenuEventQueryOnly = 0x0002,
    /// Menu event: dont check submenus.
    kMenuEventDontCheckSubmenus = 0x0004
};

/// The menu ID type.
typedef SInt16 MenuID;

/// The menu item index type.
typedef UInt16 MenuItemIndex;

/// The menu command type.
typedef OSType MenuCommand;

/// The opaque struct behind a menu ref reference.
struct OpaqueMenuRef;

/// An opaque reference to a menu.
typedef struct OpaqueMenuRef *MenuRef;

/// The menu handle type.
typedef MenuRef MenuHandle;

/// The menu bar handle type.
typedef Handle MenuBarHandle;

/// The layout of a menu bar header.
struct MenuBarHeader {
    /// Last menu.
    UInt16 lastMenu;
    /// Last right.
    SInt16 lastRight;
    /// Mb res ID.
    SInt16 mbResID;
};

/// The menu bar header record.
typedef struct MenuBarHeader MenuBarHeader;

/// The layout of a h menu bar header.
struct HMenuBarHeader {
    /// Last h menu.
    UInt16 lastHMenu;
    /// Menu title bits.
    PixMapHandle menuTitleBits;
};

/// The h menu bar header record.
typedef struct HMenuBarHeader HMenuBarHeader;

/// The layout of a menu bar menu.
struct MenuBarMenu {
    /// Menu.
    MenuRef menu;
    /// Menu left.
    SInt16 menuLeft;
};

/// The menu bar menu record.
typedef struct MenuBarMenu MenuBarMenu;

/// The layout of a h menu bar menu.
struct HMenuBarMenu {
    /// Menu.
    MenuRef menu;
    /// Reserved.
    SInt16 reserved;
};

/// The h menu bar menu record.
typedef struct HMenuBarMenu HMenuBarMenu;

/// The layout of a menu tracking data.
struct MenuTrackingData {
    /// Menu.
    MenuRef menu;
    /// Item selected.
    MenuItemIndex itemSelected;
    /// Item under mouse.
    MenuItemIndex itemUnderMouse;
    /// Item rect.
    Rect itemRect;
    /// Virtual menu top.
    SInt32 virtualMenuTop;
    /// Virtual menu bottom.
    SInt32 virtualMenuBottom;
};

/// The menu tracking data record.
typedef struct MenuTrackingData MenuTrackingData;

/// A pointer to a menu tracking data.
typedef MenuTrackingData *MenuTrackingDataPtr;

/// Menu item data values.
enum {
    /// Menu item data: text.
    kMenuItemDataText = (1 << 0),
    /// Menu item data: mark.
    kMenuItemDataMark = (1 << 1),
    /// Menu item data: cmd key.
    kMenuItemDataCmdKey = (1 << 2),
    /// Menu item data: cmd key glyph.
    kMenuItemDataCmdKeyGlyph = (1 << 3),
    /// Menu item data: cmd key modifiers.
    kMenuItemDataCmdKeyModifiers = (1 << 4),
    /// Menu item data: style.
    kMenuItemDataStyle = (1 << 5),
    /// Menu item data: enabled.
    kMenuItemDataEnabled = (1 << 6),
    /// Menu item data: icon enabled.
    kMenuItemDataIconEnabled = (1 << 7),
    /// Menu item data: icon ID.
    kMenuItemDataIconID = (1 << 8),
    /// Menu item data: icon handle.
    kMenuItemDataIconHandle = (1 << 9),
    /// Menu item data: command ID.
    kMenuItemDataCommandID = (1 << 10),
    /// Menu item data: text encoding.
    kMenuItemDataTextEncoding = (1 << 11),
    /// Menu item data: submenu ID.
    kMenuItemDataSubmenuID = (1 << 12),
    /// Menu item data: submenu handle.
    kMenuItemDataSubmenuHandle = (1 << 13),
    /// Menu item data: font ID.
    kMenuItemDataFontID = (1 << 14),
    /// Menu item data: refcon.
    kMenuItemDataRefcon = (1 << 15),
    /// Menu item data: attributes.
    kMenuItemDataAttributes = (1 << 16),
    /// Menu item data: CF string.
    kMenuItemDataCFString = (1 << 17),
    /// Menu item data: properties.
    kMenuItemDataProperties = (1 << 18),
    /// Menu item data: indent.
    kMenuItemDataIndent = (1 << 19),
    /// Menu item data: cmd virtual key.
    kMenuItemDataCmdVirtualKey = (1 << 20),
    /// Menu item data: attributed text.
    kMenuItemDataAttributedText = (1 << 21),
    /// Menu item data: font.
    kMenuItemDataFont = (1 << 22),
    /// Menu item data: all data version one.
    kMenuItemDataAllDataVersionOne = 0x000FFFFF,
    /// Menu item data: all data version two.
    kMenuItemDataAllDataVersionTwo = kMenuItemDataAllDataVersionOne | kMenuItemDataCmdVirtualKey,
    /// Menu item data: all data version three.
    kMenuItemDataAllDataVersionThree = kMenuItemDataAllDataVersionTwo | kMenuItemDataAttributedText | kMenuItemDataFont
};

/// The menu item data flags type.
typedef UInt64 MenuItemDataFlags;

/// The layout of a menu item data rec.
struct MenuItemDataRec {
    /// Which data.
    MenuItemDataFlags whichData;
    /// Text.
    StringPtr text;
    /// Mark.
    UniChar mark;
    /// Cmd key.
    UniChar cmdKey;
    /// Cmd key glyph.
    UInt32 cmdKeyGlyph;
    /// Cmd key modifiers.
    UInt32 cmdKeyModifiers;
    /// Style.
    Style style;
    /// Enabled.
    Boolean enabled;
    /// Icon enabled.
    Boolean iconEnabled;
    /// Filler 1.
    UInt8 filler1;
    /// Icon ID.
    SInt32 iconID;
    /// Icon type.
    UInt32 iconType;
    /// Icon handle.
    Handle iconHandle;
    /// Cmd ID.
    MenuCommand cmdID;
    /// Encoding.
    TextEncoding encoding;
    /// Submenu ID.
    MenuID submenuID;
    /// Submenu handle.
    MenuRef submenuHandle;
    /// Font ID.
    SInt32 fontID;
    /// Refcon.
    URefCon refcon;
    /// Attr.
    OptionBits attr;
    /// Cf text.
    CFStringRef cfText;
    /// Properties.
    Collection properties;
    /// Indent.
    UInt32 indent;
    /// Cmd virtual key.
    UInt16 cmdVirtualKey;
    /// Attributed text.
    CFAttributedStringRef attributedText;
    /// Font.
    CTFontRef font;
};

/// The menu item data rec record.
typedef struct MenuItemDataRec MenuItemDataRec;

/// A pointer to a menu item data.
typedef MenuItemDataRec *MenuItemDataPtr;

/// The menu item ID type.
typedef UInt32 MenuItemID;

/// Menu def values.
enum {
    /// Menu def: proc ptr.
    kMenuDefProcPtr = 0,
    /// Menu def: class ID.
    kMenuDefClassID = 1
};

/// The menu def type type.
typedef UInt32 MenuDefType;

/// A universal procedure pointer to a menu def callback.
typedef void *MenuDefUPP;

/// The layout of a menu def spec.
struct MenuDefSpec {
    /// Def type.
    MenuDefType defType;
    union {
        /// Def proc.
        MenuDefUPP defProc;
        struct {
            /// Class ID.
            CFStringRef classID;
            /// Init event.
            EventRef initEvent;
        /// View.
        } view;
    /// U.
    } u;
};

/// The menu def spec record.
typedef struct MenuDefSpec MenuDefSpec;

/// A pointer to a menu def spec.
typedef MenuDefSpec *MenuDefSpecPtr;

/// HI menu dismissed by values.
enum {
    /// HI menu dismissed by: selection.
    kHIMenuDismissedBySelection = 1,
    /// HI menu dismissed by: user cancel.
    kHIMenuDismissedByUserCancel = 2,
    /// HI menu dismissed by: mouse down.
    kHIMenuDismissedByMouseDown = 3,
    /// HI menu dismissed by: mouse up.
    kHIMenuDismissedByMouseUp = 4,
    /// HI menu dismissed by: key event.
    kHIMenuDismissedByKeyEvent = 5,
    /// HI menu dismissed by: app switch.
    kHIMenuDismissedByAppSwitch = 6,
    /// HI menu dismissed by: timeout.
    kHIMenuDismissedByTimeout = 7,
    /// HI menu dismissed by: cancel menu tracking.
    kHIMenuDismissedByCancelMenuTracking = 8,
    /// HI menu dismissed by: activation change.
    kHIMenuDismissedByActivationChange = 9,
    /// HI menu dismissed by: focus change.
    kHIMenuDismissedByFocusChange = 10
};

/// Constants.
enum {
    /// Menu property persistent.
    kMenuPropertyPersistent = 0x00000001
};

/// Gets menu tracking data.
extern OSStatus GetMenuTrackingData(MenuRef theMenu, MenuTrackingData *outData) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Constants.
enum {
    /// Hierarchical font menu option.
    kHierarchicalFontMenuOption = 0x00000001
};

/// Gestalt contextual menu values.
enum {
    /// Gestalt contextual menu: attr.
    gestaltContextualMenuAttr = 'cmnu',
    /// Gestalt contextual menu: unused bit.
    gestaltContextualMenuUnusedBit = 0,
    /// Gestalt contextual menu: trap available.
    gestaltContextualMenuTrapAvailable = 1,
    /// Gestalt contextual menu: has attribute and modifier keys.
    gestaltContextualMenuHasAttributeAndModifierKeys = 2,
    /// Gestalt contextual menu: has unicode support.
    gestaltContextualMenuHasUnicodeSupport = 3
};

/// CM help item values.
enum {
    /// CM help item: no help.
    kCMHelpItemNoHelp = 0,
    /// CM help item: apple guide.
    kCMHelpItemAppleGuide = 1,
    /// CM help item: other help.
    kCMHelpItemOtherHelp = 2,
    /// CM help item: remove help.
    kCMHelpItemRemoveHelp = 3
};

/// CM values.
enum {
    /// CM: nothing selected.
    kCMNothingSelected = 0,
    /// CM: menu item selected.
    kCMMenuItemSelected = 1,
    /// CM: show help selected.
    kCMShowHelpSelected = 3
};

/// Key contextual menu values.
enum {
    /// Key contextual menu: name.
    keyContextualMenuName = 'pnam',
    /// Key contextual menu: command ID.
    keyContextualMenuCommandID = 'cmcd',
    /// Key contextual menu: submenu.
    keyContextualMenuSubmenu = 'cmsb',
    /// Key contextual menu: attributes.
    keyContextualMenuAttributes = 'cmat',
    /// Key contextual menu: modifiers.
    keyContextualMenuModifiers = 'cmmd'
};

/// Contextual menu type ID.
#define kContextualMenuTypeID (CFUUIDGetConstantUUIDWithBytes (NULL, 0x2F, 0x65, 0x22, 0xE9, 0x3E, 0x66, 0x11, 0xD5, 0x80, 0xA7, 0x00, 0x30, 0x65, 0xB3, 0x00, 0xBC))

/// Contextual menu interface ID.
#define kContextualMenuInterfaceID (CFUUIDGetConstantUUIDWithBytes (NULL, 0x32, 0x99, 0x7B, 0x62, 0x3E, 0x66, 0x11, 0xD5, 0xBE, 0xAB, 0x00, 0x30, 0x65, 0xB3, 0x00, 0xBC))

/// CM IUNKNOWN c GUTS.
#define CM_IUNKNOWN_C_GUTS void * _reserved; SInt32 (* QueryInterface) (void * thisPointer, CFUUIDBytes iid, void * * ppv); UInt32 (* AddRef) (void * thisPointer); UInt32 (* Release) (void * thisPointer)

/// The layout of a contextual menu interface struct.
struct ContextualMenuInterfaceStruct {
    /// Reserved.
    void *_reserved;
    SInt32 (*QueryInterface)(void *, CFUUIDBytes, void **);
    UInt32 (*AddRef)(void *);
    UInt32 (*Release)(void *);
    OSStatus (*ExamineContext)(void *, const AEDesc *, AEDescList *);
    OSStatus (*HandleSelection)(void *, AEDesc *, SInt32);
    void (*PostMenuCleanup)(void *);
};

/// The contextual menu interface struct record.
typedef struct ContextualMenuInterfaceStruct ContextualMenuInterfaceStruct;

/// Performs the CM plugin examine context operation.
extern OSStatus CMPluginExamineContext(void *thisInstance, const AEDesc *inContext, AEDescList *outCommandPairs);

/// Handles selection (CM plugin).
extern OSStatus CMPluginHandleSelection(void *thisInstance, AEDesc *inContext, SInt32 inCommandID);

/// Posts menu cleanup (CM plugin).
extern void CMPluginPostMenuCleanup(void *thisInstance);

/// Constants.
enum {
    /// Menu draw msg.
    kMenuDrawMsg = 0,
    /// Menu size msg.
    kMenuSizeMsg = 2,
    /// Menu pop up msg.
    kMenuPopUpMsg = 3,
    /// Menu calc item msg.
    kMenuCalcItemMsg = 5,
    /// Menu theme savvy msg.
    kMenuThemeSavvyMsg = 7,
    /// Menu init msg.
    kMenuInitMsg = 8,
    /// Menu dispose msg.
    kMenuDisposeMsg = 9,
    /// Menu find item msg.
    kMenuFindItemMsg = 10,
    /// Menu hilite item msg.
    kMenuHiliteItemMsg = 11,
    /// Menu draw items msg.
    kMenuDrawItemsMsg = 12,
    /// M draw msg.
    mDrawMsg = kMenuDrawMsg,
    /// M size msg.
    mSizeMsg = kMenuSizeMsg,
    /// M pop up msg.
    mPopUpMsg = kMenuPopUpMsg,
    /// M calc item msg.
    mCalcItemMsg = kMenuCalcItemMsg
};

/// Constants.
enum {
    /// Theme savvy menu response.
    kThemeSavvyMenuResponse = 0x7473
};

/// The layout of a MDEF hilite item data.
struct MDEFHiliteItemData {
    /// Previous item.
    MenuItemIndex previousItem;
    /// New item.
    MenuItemIndex newItem;
    /// Context.
    void *context;
};

/// The MDEF hilite item data record.
typedef struct MDEFHiliteItemData MDEFHiliteItemData;

/// A pointer to a MDEF hilite item data.
typedef MDEFHiliteItemData *MDEFHiliteItemDataPtr;

/// The hilite menu item data type.
typedef MDEFHiliteItemData HiliteMenuItemData;

/// The hilite menu item data ptr type.
typedef MDEFHiliteItemDataPtr HiliteMenuItemDataPtr;

/// The layout of a MDEF draw data.
struct MDEFDrawData {
    /// Tracking data.
    MenuTrackingData trackingData;
    /// Context.
    void *context;
};

/// The MDEF draw data record.
typedef struct MDEFDrawData MDEFDrawData;

/// A pointer to a MDEF draw data.
typedef MDEFDrawData *MDEFDrawDataPtr;

/// The layout of a MDEF find item data.
struct MDEFFindItemData {
    /// Tracking data.
    MenuTrackingData trackingData;
    /// Context.
    void *context;
};

/// The MDEF find item data record.
typedef struct MDEFFindItemData MDEFFindItemData;

/// A pointer to a MDEF find item data.
typedef MDEFFindItemData *MDEFFindItemDataPtr;

/// The layout of a MDEF draw items data.
struct MDEFDrawItemsData {
    /// First item.
    MenuItemIndex firstItem;
    /// Last item.
    MenuItemIndex lastItem;
    /// Tracking data.
    MenuTrackingData *trackingData;
    /// Context.
    void *context;
};

/// The MDEF draw items data record.
typedef struct MDEFDrawItemsData MDEFDrawItemsData;

/// A pointer to a MDEF draw items data.
typedef MDEFDrawItemsData *MDEFDrawItemsDataPtr;

/// Mct values.
enum {
    /// Mct: all items.
    mctAllItems = -98,
    /// Mct: last ID indic.
    mctLastIDIndic = -99
};

/// The layout of a MC entry.
struct MCEntry {
    /// Mct ID.
    MenuID mctID;
    /// Mct item.
    short mctItem;
    /// Mct RGB 1.
    RGBColor mctRGB1;
    /// Mct RGB 2.
    RGBColor mctRGB2;
    /// Mct RGB 3.
    RGBColor mctRGB3;
    /// Mct RGB 4.
    RGBColor mctRGB4;
    /// Mct reserved.
    short mctReserved;
};

/// The MC entry record.
typedef struct MCEntry MCEntry;

/// A pointer to a MC entry.
typedef MCEntry *MCEntryPtr;

/// The MC table type.
typedef MCEntry MCTable[1];

/// A pointer to a MC table.
typedef MCEntry *MCTablePtr;

/// The MC table handle type.
typedef MCTablePtr *MCTableHandle;

/// The layout of a menu c rsrc.
struct MenuCRsrc {
    /// Num entries.
    short numEntries;
    /// Mc entry recs.
    MCTable mcEntryRecs;
};

/// The menu c rsrc record.
typedef struct MenuCRsrc MenuCRsrc;

/// A pointer to a menu c rsrc.
typedef MenuCRsrc *MenuCRsrcPtr;

/// The menu c rsrc handle type.
typedef MenuCRsrcPtr *MenuCRsrcHandle;

/// Constants.
enum {
    /// H menu cmd.
    hMenuCmd = 27,
    /// Insert hierarchical menu.
    kInsertHierarchicalMenu = -1,
    /// Hier menu.
    hierMenu = -1
};

/// The callback signature for menu bar def.
typedef long (*MenuBarDefProcPtr)(short selector, short message, short parameter1, long parameter2);

/// The callback signature for menu hook.
typedef void (*MenuHookProcPtr)(void);

/// The callback signature for m bar hook.
typedef short (*MBarHookProcPtr)(Rect *menuRect);

/// A universal procedure pointer to a menu bar def callback.
typedef MenuBarDefProcPtr MenuBarDefUPP;

/// A universal procedure pointer to a menu hook callback.
typedef MenuHookProcPtr MenuHookUPP;

/// A universal procedure pointer to a m bar hook callback.
typedef MBarHookProcPtr MBarHookUPP;

#if !__LP64__

// The Menu Manager of the 32-bit Toolbox.

/// Answers the root menu, retained for the caller, or NULL while the menu bar is the root.
extern MenuRef AcquireRootMenu(void);

/// Adds items described in the classic item syntax (items split by semicolons or returns, with metacharacters) to the end of a menu.
extern void AppendMenu(MenuRef menu, ConstStr255Param data);

/// Adds one item with the given text to the end of a menu, taking no metacharacters from it.
extern OSStatus AppendMenuItemText(MenuRef menu, ConstStr255Param inString);

/// Adds one item with a Unicode text, attributes and command to the end of a menu, and answers its number.
extern OSStatus AppendMenuItemTextWithCFString(MenuRef inMenu, CFStringRef inString, MenuItemAttributes inAttributes, MenuCommand inCommandID, MenuItemIndex *outNewItem);

/// Adds the names of the resources of a type to a menu.
extern void AppendResMenu(MenuRef theMenu, ResType theType);

/// Measures a menu again from its items, setting its width and height.
extern void CalcMenuSize(MenuRef theMenu);

/// Ends the menu tracking that a root menu is in.
extern OSStatus CancelMenuTracking(MenuRef inRootMenu, Boolean inImmediate, UInt32 inDismissalReason);

/// Sets some attributes of a menu and clears others.
extern OSStatus ChangeMenuAttributes(MenuRef menu, MenuAttributes setTheseAttributes, MenuAttributes clearTheseAttributes);

/// Sets some attributes of an item and clears others.
extern OSStatus ChangeMenuItemAttributes(MenuRef menu, MenuItemIndex item, MenuItemAttributes setTheseAttributes, MenuItemAttributes clearTheseAttributes);

/// Sets some attributes of an item property and clears others.
extern OSStatus ChangeMenuItemPropertyAttributes(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear);

/// Gives an item a check mark, or takes its mark away.
extern void CheckMenuItem(MenuRef theMenu, MenuItemIndex item, Boolean checked);

/// Takes every menu out of the menu list.
extern void ClearMenuBar(void);

/// Shows a contextual menu at a point and answers what the user chose.
extern OSStatus ContextualMenuSelect(MenuRef inMenu, Point inGlobalLocation, Boolean inReserved, UInt32 inHelpType, ConstStr255Param inHelpItemString, const AEDesc *inSelection, UInt32 *outUserSelectionType, MenuID *outMenuID, MenuItemIndex *outMenuItem);

/// Answers a new string holding an item's text.
extern OSStatus CopyMenuItemTextAsCFString(MenuRef inMenu, MenuItemIndex inItem, CFStringRef *outString);

/// Copies a run of items from one menu into another after an item.
extern OSStatus CopyMenuItems(MenuRef inSourceMenu, MenuItemIndex inFirstItem, ItemCount inNumItems, MenuRef inDestMenu, MenuItemIndex inInsertAfter);

/// Answers a new string holding a menu's title.
extern OSStatus CopyMenuTitleAsCFString(MenuRef inMenu, CFStringRef *outString);

/// Answers the number of items in a menu.
extern UInt16 CountMenuItems(MenuRef theMenu);

/// Answers how many items have a command, in a menu and its submenus, or from the root menu when the menu is NULL.
extern ItemCount CountMenuItemsWithCommandID(MenuRef inMenu, MenuCommand inCommandID);

/// Makes an empty menu drawn by the given menu definition.
extern OSStatus CreateCustomMenu(const MenuDefSpec *inDefSpec, MenuID inMenuID, MenuAttributes inMenuAttributes, MenuRef *outMenuRef);

/// Makes an empty menu with an ID and attributes.
extern OSStatus CreateNewMenu(MenuID inMenuID, MenuAttributes inMenuAttributes, MenuRef *outMenuRef);

/// Writes a description of a menu and its items to the standard error.
extern void DebugPrintMenu(MenuRef inMenu);

/// Writes a description of one item to the standard error.
extern void DebugPrintMenuItem(MenuRef inMenu, MenuItemIndex inItem);

/// Writes a description of every menu in the menu list to the standard error.
extern void DebugPrintMenuList(void);

/// Takes the menu with an ID out of the menu list.
extern void DeleteMenu(MenuID menuID);

/// Removes one item from a menu.
extern void DeleteMenuItem(MenuRef theMenu, MenuItemIndex item);

/// Removes a run of items from a menu.
extern OSStatus DeleteMenuItems(MenuRef inMenu, MenuItemIndex inFirstItem, ItemCount inNumItems);

/// Disables every item of a menu, leaving the menu itself enabled.
extern void DisableAllMenuItems(MenuRef theMenu);

/// Disables the first item with a command.
extern void DisableMenuCommand(MenuRef inMenu, MenuCommand inCommandID);

/// Disables an item, or the whole menu for item 0.
extern void DisableMenuItem(MenuRef theMenu, MenuItemIndex item);

/// Draws an item's icon as disabled.
extern void DisableMenuItemIcon(MenuRef theMenu, MenuItemIndex item);

/// Gives up the caller's reference to a menu.
extern void DisposeMenu(MenuRef theMenu);

/// Frees a menu bar handle and the references it holds.
extern OSStatus DisposeMenuBar(MenuBarHandle inMbar);

/// Draws the menu bar again from the menu list.
extern void DrawMenuBar(void);

/// Makes a new menu with the title, items and definition of another.
extern OSStatus DuplicateMenu(MenuRef inSourceMenu, MenuRef *outMenu);

/// Makes a copy of a menu bar handle.
extern OSStatus DuplicateMenuBar(MenuBarHandle inMbar, MenuBarHandle *outMbar);

/// Enables every item of a menu, and the menu itself.
extern void EnableAllMenuItems(MenuRef theMenu);

/// Enables the first item with a command.
extern void EnableMenuCommand(MenuRef inMenu, MenuCommand inCommandID);

/// Enables an item, or the whole menu for item 0.
extern void EnableMenuItem(MenuRef theMenu, MenuItemIndex item);

/// Draws an item's icon as enabled.
extern void EnableMenuItemIcon(MenuRef theMenu, MenuItemIndex item);

/// Flashes a menu's title in the menu bar, or the whole bar for 0.
extern void FlashMenuBar(MenuID menuID);

/// Finds the given occurrence of an item with a command, in a menu and its submenus or from the root menu.
extern OSStatus GetIndMenuItemWithCommandID(MenuRef inMenu, MenuCommand inCommandID, UInt32 inItemIndex, MenuRef *outMenu, MenuItemIndex *outIndex);

/// Answers an item's command key, or hMenuCmd when it has a submenu.
extern void GetItemCmd(MenuRef theMenu, MenuItemIndex item, CharParameter *cmdChar);

/// Answers an item's icon number.
extern void GetItemIcon(MenuRef theMenu, MenuItemIndex item, short *iconIndex);

/// Answers an item's mark character.
extern void GetItemMark(MenuRef theMenu, MenuItemIndex item, CharParameter *markChar);

/// Answers an item's text style.
extern void GetItemStyle(MenuRef theMenu, MenuItemIndex item, Style *chStyle);

/// Answers the menu bar's height, 0 while it is hidden.
extern short GetMBarHeight(void);

/// Answers a menu's or item's menu color table entry.
extern MCEntryPtr GetMCEntry(MenuID menuID, short menuItem);

/// Reads a menu from a 'MENU' resource.
extern MenuRef GetMenu(short resourceID);

/// Answers a menu's attributes.
extern OSStatus GetMenuAttributes(MenuRef menu, MenuAttributes *outAttributes);

/// Answers a new handle naming the menus now in the menu list.
extern MenuBarHandle GetMenuBar(void);

/// Answers the mark of the first item with a command.
extern OSStatus GetMenuCommandMark(MenuRef inMenu, MenuCommand inCommandID, UniChar *outMark);

/// Copies a property of the first item with a command.
extern OSStatus GetMenuCommandProperty(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount inBufferSize, ByteCount *outActualSize, void *inPropertyBuffer);

/// Answers the size of a property of the first item with a command.
extern OSStatus GetMenuCommandPropertySize(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount *outSize);

/// Answers the menu definition that draws a menu.
extern OSStatus GetMenuDefinition(MenuRef menu, MenuDefSpecPtr outDefSpec);

/// Answers the event target of a menu.
extern EventTargetRef GetMenuEventTarget(MenuRef inMenu);

/// Answers whether a menu leaves out the column for marks.
extern Boolean GetMenuExcludesMarkColumn(MenuRef menu);

/// Answers a menu's font and size.
extern OSStatus GetMenuFont(MenuRef menu, SInt16 *outFontID, UInt16 *outFontSize);

/// Answers the menu with an ID in the menu list.
extern MenuRef GetMenuHandle(MenuID menuID);

/// Answers a menu's height.
extern SInt16 GetMenuHeight(MenuRef menu);

/// Answers a menu's ID.
extern MenuID GetMenuID(MenuRef menu);

/// Answers an item's attributes.
extern OSStatus GetMenuItemAttributes(MenuRef menu, MenuItemIndex item, MenuItemAttributes *outAttributes);

/// Answers an item's command.
extern OSErr GetMenuItemCommandID(MenuRef inMenu, MenuItemIndex inItem, MenuCommand *outCommandID);

/// Answers an item's command key as a character or as a virtual key code.
extern OSStatus GetMenuItemCommandKey(MenuRef inMenu, MenuItemIndex inItem, Boolean inGetVirtualKey, UInt16 *outKey);

/// Answers the font an item's text is drawn in.
extern OSErr GetMenuItemFontID(MenuRef inMenu, MenuItemIndex inItem, SInt16 *outFontID);

/// Answers the ID of an item's submenu.
extern OSErr GetMenuItemHierarchicalID(MenuRef inMenu, MenuItemIndex inItem, MenuID *outHierID);

/// Answers an item's submenu.
extern OSStatus GetMenuItemHierarchicalMenu(MenuRef inMenu, MenuItemIndex inItem, MenuRef *outHierMenu);

/// Answers the kind and handle of an item's icon.
extern OSErr GetMenuItemIconHandle(MenuRef inMenu, MenuItemIndex inItem, UInt8 *outIconType, Handle *outIconHandle);

/// Answers how many levels an item is indented.
extern OSStatus GetMenuItemIndent(MenuRef inMenu, MenuItemIndex inItem, UInt32 *outIndent);

/// Answers the glyph drawn for an item's command key.
extern OSErr GetMenuItemKeyGlyph(MenuRef inMenu, MenuItemIndex inItem, SInt16 *outGlyph);

/// Answers the modifier keys an item's command key takes.
extern OSErr GetMenuItemModifiers(MenuRef inMenu, MenuItemIndex inItem, UInt8 *outModifiers);

/// Copies a property of an item.
extern OSStatus GetMenuItemProperty(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer);

/// Answers the attributes of an item property.
extern OSStatus GetMenuItemPropertyAttributes(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, OptionBits *attributes);

/// Answers the size of an item property.
extern OSStatus GetMenuItemPropertySize(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount *size);

/// Answers an item's reference value.
extern OSErr GetMenuItemRefCon(MenuRef inMenu, MenuItemIndex inItem, URefCon *outRefCon);

/// Copies an item's text into a Pascal string.
extern void GetMenuItemText(MenuRef theMenu, MenuItemIndex item, Str255 itemString);

/// Answers the text encoding of an item's text.
extern OSErr GetMenuItemTextEncoding(MenuRef inMenu, MenuItemIndex inItem, TextEncoding *outScriptID);

/// Answers a menu's retain count.
extern ItemCount GetMenuRetainCount(MenuRef inMenu);

/// Copies a menu's title into a Pascal string, and answers it.
extern StringPtr GetMenuTitle(MenuRef menu, Str255 title);

/// Answers the kind and icon drawn as a menu's title.
extern OSStatus GetMenuTitleIcon(MenuRef inMenu, UInt32 *outType, void **outIcon);

/// Answers whether a menu is a pull-down, hierarchical or pop-up menu.
extern OSStatus GetMenuType(MenuRef theMenu, UInt16 *outType);

/// Answers a menu's width.
extern SInt16 GetMenuWidth(MenuRef menu);

/// Reads a menu bar from an 'MBAR' resource.
extern MenuBarHandle GetNewMBar(short menuBarID);

/// Answers the menu bar's height in the current theme.
extern OSStatus GetThemeMenuBarHeight(SInt16 *outHeight);

/// Hides the menu bar.
extern void HideMenuBar(void);

/// Highlights a menu's title in the menu bar, or none for 0.
extern void HiliteMenu(MenuID menuID);

/// Gets the application ready for contextual menus.
extern OSStatus InitContextualMenus(void);

/// Adds the names of the installed fonts to a menu after an item.
extern void InsertFontResMenu(MenuRef theMenu, MenuItemIndex afterItem, short scriptFilter);

/// Adds the names of the resources of a type, for a script, to a menu after an item.
extern void InsertIntlResMenu(MenuRef theMenu, ResType theType, MenuItemIndex afterItem, short scriptFilter);

/// Puts a menu in the menu list before the menu with an ID, at the end, or among the submenus for hierMenu.
extern void InsertMenu(MenuRef theMenu, MenuID beforeID);

/// Adds items described in the classic item syntax to a menu after an item.
extern void InsertMenuItem(MenuRef theMenu, ConstStr255Param itemString, MenuItemIndex afterItem);

/// Adds one item with the given text to a menu after an item, taking no metacharacters from it.
extern OSStatus InsertMenuItemText(MenuRef menu, ConstStr255Param inString, MenuItemIndex afterItem);

/// Adds one item with a Unicode text, attributes and command to a menu after an item.
extern OSStatus InsertMenuItemTextWithCFString(MenuRef inMenu, CFStringRef inString, MenuItemIndex inAfterItem, MenuItemAttributes inAttributes, MenuCommand inCommandID);

/// Adds the names of the resources of a type to a menu after an item.
extern void InsertResMenu(MenuRef theMenu, ResType theType, MenuItemIndex afterItem);

/// Marks the menu bar as needing to be drawn again.
extern void InvalMenuBar(void);

/// Asks for the enabling of a menu's items to be worked out again.
extern OSStatus InvalidateMenuEnabling(MenuRef inMenu);

/// Marks a run of items as needing to be drawn again.
extern OSStatus InvalidateMenuItems(MenuRef inMenu, MenuItemIndex inFirstItem, ItemCount inNumItems);

/// Marks a menu as needing to be measured again.
extern OSStatus InvalidateMenuSize(MenuRef inMenu);

/// Answers whether the menu bar needs to be drawn again.
extern Boolean IsMenuBarInvalid(MenuRef rootMenu);

/// Answers whether the menu bar is shown.
extern Boolean IsMenuBarVisible(void);

/// Answers whether the first item with a command is enabled.
extern Boolean IsMenuCommandEnabled(MenuRef inMenu, MenuCommand inCommandID);

/// Answers whether an item, or the menu for item 0, is enabled.
extern Boolean IsMenuItemEnabled(MenuRef menu, MenuItemIndex item);

/// Answers whether an item's icon is drawn as enabled.
extern Boolean IsMenuItemIconEnabled(MenuRef menu, MenuItemIndex item);

/// Answers whether an item needs to be drawn again.
extern Boolean IsMenuItemInvalid(MenuRef inMenu, MenuItemIndex inItem);

/// Answers whether a keyboard event is the command key of an item, and which.
extern Boolean IsMenuKeyEvent(MenuRef inStartMenu, EventRef inEvent, MenuEventOptions inOptions, MenuRef *outMenu, MenuItemIndex *outMenuItem);

/// Answers whether a menu needs to be measured again.
extern Boolean IsMenuSizeInvalid(MenuRef inMenu);

/// Answers whether a classic mouse-down event asks for a contextual menu.
extern Boolean IsShowContextualMenuClick(const EventRecord *inEvent);

/// Answers whether a mouse event asks for a contextual menu.
extern Boolean IsShowContextualMenuEvent(EventRef inEvent);

/// Answers whether a reference is a menu.
extern Boolean IsValidMenu(MenuRef inMenu);

/// Answers the ID of the highlighted menu.
extern MenuID LMGetTheMenu(void);

/// Answers the menu and item last chosen, packed as MenuSelect packs them.
extern SInt32 MenuChoice(void);

/// Answers the item whose command key a classic key-down event is, packed as menu ID and item.
extern UInt32 MenuEvent(const EventRecord *inEvent);

/// Answers whether any item of a menu is enabled.
extern Boolean MenuHasEnabledItems(MenuRef theMenu);

/// Answers the item whose command key a character is, packed as menu ID and item, and highlights its menu.
extern SInt32 MenuKey(CharParameter ch);

/// Tracks the mouse in the menu bar and answers the item chosen, packed as menu ID and item.
extern SInt32 MenuSelect(Point startPt);

/// Makes an empty menu with an ID and a title.
extern MenuRef NewMenu(MenuID menuID, ConstStr255Param menuTitle);

/// Shows a pop-up menu at a point and answers the item chosen, packed as menu ID and item.
extern SInt32 PopUpMenuSelect(MenuRef menu, short top, short left, MenuItemIndex popUpItem);

/// Answers whether a process uses contextual menus.
extern Boolean ProcessIsContextualMenuClient(ProcessSerialNumber *inPSN);

/// Names the menu definition used for menus read with an MDEF resource ID.
extern OSStatus RegisterMenuDefinition(SInt16 inResID, MenuDefSpecPtr inDefSpec);

/// Releases a menu: it goes when its last reference does.
extern OSStatus ReleaseMenu(MenuRef inMenu);

/// Removes a property of the first item with a command.
extern OSStatus RemoveMenuCommandProperty(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag);

/// Removes a property of an item.
extern OSStatus RemoveMenuItemProperty(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag);

/// Adds a reference to a menu.
extern OSStatus RetainMenu(MenuRef inMenu);

/// Sets an item's command key; hMenuCmd makes the item's mark the ID of its submenu.
extern void SetItemCmd(MenuRef theMenu, MenuItemIndex item, CharParameter cmdChar);

/// Sets an item's icon number.
extern void SetItemIcon(MenuRef theMenu, MenuItemIndex item, short iconIndex);

/// Sets an item's mark character.
extern void SetItemMark(MenuRef theMenu, MenuItemIndex item, CharParameter markChar);

/// Sets an item's text style.
extern void SetItemStyle(MenuRef theMenu, MenuItemIndex item, StyleParameter chStyle);

/// Makes the menu list the one a menu bar handle names.
extern void SetMenuBar(MenuBarHandle mbar);

/// Sets the mark of the first item with a command.
extern OSStatus SetMenuCommandMark(MenuRef inMenu, MenuCommand inCommandID, UniChar inMark);

/// Sets a property of the first item with a command.
extern OSStatus SetMenuCommandProperty(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount inPropertySize, const void *inPropertyData);

/// Sets the menu definition that draws a menu.
extern OSStatus SetMenuDefinition(MenuRef menu, const MenuDefSpec *defSpec);

/// Sets whether a menu leaves out the column for marks.
extern OSStatus SetMenuExcludesMarkColumn(MenuRef menu, Boolean excludesMark);

/// Sets how many times a chosen item flashes.
extern void SetMenuFlashCount(short count);

/// Sets a menu's font and size.
extern OSStatus SetMenuFont(MenuRef menu, SInt16 inFontID, UInt16 inFontSize);

/// Sets a menu's height.
extern void SetMenuHeight(MenuRef menu, SInt16 height);

/// Sets a menu's ID.
extern void SetMenuID(MenuRef menu, MenuID menuID);

/// Sets an item's command.
extern OSErr SetMenuItemCommandID(MenuRef inMenu, MenuItemIndex inItem, MenuCommand inCommandID);

/// Sets an item's command key as a character or as a virtual key code.
extern OSStatus SetMenuItemCommandKey(MenuRef inMenu, MenuItemIndex inItem, Boolean inSetVirtualKey, UInt16 inKey);

/// Sets the font an item's text is drawn in.
extern OSErr SetMenuItemFontID(MenuRef inMenu, MenuItemIndex inItem, SInt16 inFontID);

/// Gives an item the submenu with an ID, or none for 0.
extern OSErr SetMenuItemHierarchicalID(MenuRef inMenu, MenuItemIndex inItem, MenuID inHierID);

/// Gives an item a submenu, which it retains, or none for NULL.
extern OSStatus SetMenuItemHierarchicalMenu(MenuRef inMenu, MenuItemIndex inItem, MenuRef inHierMenu);

/// Sets the kind and handle of an item's icon.
extern OSErr SetMenuItemIconHandle(MenuRef inMenu, MenuItemIndex inItem, UInt8 inIconType, Handle inIconHandle);

/// Sets how many levels an item is indented.
extern OSStatus SetMenuItemIndent(MenuRef inMenu, MenuItemIndex inItem, UInt32 inIndent);

/// Sets the glyph drawn for an item's command key.
extern OSErr SetMenuItemKeyGlyph(MenuRef inMenu, MenuItemIndex inItem, SInt16 inGlyph);

/// Sets the modifier keys an item's command key takes.
extern OSErr SetMenuItemModifiers(MenuRef inMenu, MenuItemIndex inItem, UInt8 inModifiers);

/// Sets a property of an item.
extern OSStatus SetMenuItemProperty(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount propertySize, const void *propertyData);

/// Sets an item's reference value.
extern OSErr SetMenuItemRefCon(MenuRef inMenu, MenuItemIndex inItem, URefCon inRefCon);

/// Sets an item's text from a Pascal string.
extern void SetMenuItemText(MenuRef theMenu, MenuItemIndex item, ConstStr255Param itemString);

/// Sets the text encoding of an item's text.
extern OSErr SetMenuItemTextEncoding(MenuRef inMenu, MenuItemIndex inItem, TextEncoding inScriptID);

/// Sets an item's text from a string.
extern OSStatus SetMenuItemTextWithCFString(MenuRef inMenu, MenuItemIndex inItem, CFStringRef inString);

/// Sets a menu's title from a Pascal string.
extern OSStatus SetMenuTitle(MenuRef menu, ConstStr255Param title);

/// Sets an icon to draw as a menu's title, retaining it when it is a Core Foundation object.
extern OSStatus SetMenuTitleIcon(MenuRef inMenu, UInt32 inType, void *inIcon);

/// Sets a menu's title from a string.
extern OSStatus SetMenuTitleWithCFString(MenuRef inMenu, CFStringRef inString);

/// Sets a menu's width.
extern void SetMenuWidth(MenuRef menu, SInt16 width);

/// Makes a menu, retained, the root of the menu bar, or the menu list again for NULL.
extern OSStatus SetRootMenu(MenuRef inMenu);

/// Shows the menu bar.
extern void ShowMenuBar(void);

/// Draws again the items marked as needing it.
extern OSStatus UpdateInvalidMenuItems(MenuRef inMenu);

/// Gets the data of an item that a record's flags ask for. The item is a
/// number, 0 for the menu itself, or a command ID.
extern OSStatus CopyMenuItemData(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, MenuItemDataPtr ioData);

/// Sets the data of an item that a record's flags name.
extern OSStatus SetMenuItemData(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, const MenuItemDataRec *inData);

/// Does nothing: menus have no color tables.
extern void DeleteMCEntries(MenuID menuID, short menuItem);

/// Answers NULL: menus have no color tables.
extern MCTableHandle GetMCInfo(void);

/// Does nothing: menus have no color tables.
extern void SetMCInfo(MCTableHandle menuCTbl);

/// Does nothing: menus have no color tables.
extern void DisposeMCInfo(MCTableHandle menuCTbl);

/// Does nothing: menus have no color tables.
extern void SetMCEntries(short numEntries, MCTablePtr menuCEntries);

/// Copies an array of the menus a menu is a submenu of, or NULL for none.
extern OSStatus HIMenuCopyParents(MenuRef inMenu, CFArrayRef *outParents);

/// Puts an item for each font family after an item. With kHierarchicalFontMenuOption, families of several styles get submenus, whose IDs start at the one given.
extern OSStatus CreateStandardFontMenu(MenuRef menu, MenuItemIndex afterItem, MenuID firstHierMenuID, OptionBits options, ItemCount *outHierMenuCount);

/// Lists the fonts again in a menu CreateStandardFontMenu put them in, if they changed.
extern OSStatus UpdateStandardFontMenu(MenuRef menu, ItemCount *outHierMenuCount);

/// Gets the font family, and the style, that an item of a font menu or of one of its submenus stands for.
extern OSStatus GetFontFamilyFromMenuSelection(MenuRef menu, MenuItemIndex item, FMFontFamily *outFontFamily, FMFontStyle *outStyle);

#endif /* !__LP64__ */

#pragma pack(pop)

#if !__LP64__
/// Sets the font of an item, or with item 0 of the whole menu; NULL for the usual one. The menu retains it.
extern OSStatus HIMenuSetFont(MenuRef inMenu, MenuItemIndex inItem, CTFontRef inFont);

/// Gives the font set for an item, or with item 0 for the menu, which the caller releases, or NULL.
extern OSStatus HIMenuCopyFont(MenuRef inMenu, MenuItemIndex inItem, CTFontRef *outFont);

/// Sets an item's attributed text, kept beside its plain text; NULL for none.
extern OSStatus HIMenuSetAttributedItemText(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef inText);

/// Gives an item's attributed text, which the caller releases, or NULL.
extern OSStatus HIMenuCopyAttributedItemText(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef *outText);

/// Erases an area of a menu's image in the current port, when the context is NULL.
extern OSStatus EraseMenuBackground(MenuRef inMenu, const Rect *inEraseRect, CGContextRef inContext);

/// Scrolls an area of a menu's image in the current port, when the context is NULL.
extern OSStatus ScrollMenuImage(MenuRef inMenu, const Rect *inScrollRect, int inHScroll, int inVScroll, CGContextRef inContext);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __MENUS__ */
