/// Rez definitions for Menus.h: its constants and resource templates.

#ifndef __MENUS_R__
#define __MENUS_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Menu std menu proc.
#define kMenuStdMenuProc 63
/// Menu std menu bar proc.
#define kMenuStdMenuBarProc 63

/// Menu no modifiers.
#define kMenuNoModifiers 0
/// Menu shift modifier.
#define kMenuShiftModifier 0x01
/// Menu option modifier.
#define kMenuOptionModifier 0x02
/// Menu control modifier.
#define kMenuControlModifier 0x04
/// Menu no command modifier.
#define kMenuNoCommandModifier 0x08

/// Menu no icon.
#define kMenuNoIcon 0
/// Menu icon type.
#define kMenuIconType 1
/// Menu shrink icon type.
#define kMenuShrinkIconType 2
/// Menu small icon type.
#define kMenuSmallIconType 3
/// Menu color icon type.
#define kMenuColorIconType 4
/// Menu icon suite type.
#define kMenuIconSuiteType 5
/// Menu icon ref type.
#define kMenuIconRefType 6
/// Menu CG image ref type.
#define kMenuCGImageRefType 7
/// Menu system icon selector type.
#define kMenuSystemIconSelectorType 8
/// Menu icon resource type.
#define kMenuIconResourceType 9

/// Menu null glyph.
#define kMenuNullGlyph 0x00
/// Menu tab right glyph.
#define kMenuTabRightGlyph 0x02
/// Menu tab left glyph.
#define kMenuTabLeftGlyph 0x03
/// Menu enter glyph.
#define kMenuEnterGlyph 0x04
/// Menu shift glyph.
#define kMenuShiftGlyph 0x05
/// Menu control glyph.
#define kMenuControlGlyph 0x06
/// Menu option glyph.
#define kMenuOptionGlyph 0x07
/// Menu space glyph.
#define kMenuSpaceGlyph 0x09
/// Menu delete right glyph.
#define kMenuDeleteRightGlyph 0x0A
/// Menu return glyph.
#define kMenuReturnGlyph 0x0B
/// Menu return r 2 l glyph.
#define kMenuReturnR2LGlyph 0x0C
/// Menu nonmarking return glyph.
#define kMenuNonmarkingReturnGlyph 0x0D
/// Menu pencil glyph.
#define kMenuPencilGlyph 0x0F
/// Menu downward arrow dashed glyph.
#define kMenuDownwardArrowDashedGlyph 0x10
/// Menu command glyph.
#define kMenuCommandGlyph 0x11
/// Menu checkmark glyph.
#define kMenuCheckmarkGlyph 0x12
/// Menu diamond glyph.
#define kMenuDiamondGlyph 0x13
/// Menu apple logo filled glyph.
#define kMenuAppleLogoFilledGlyph 0x14
/// Menu paragraph korean glyph.
#define kMenuParagraphKoreanGlyph 0x15
/// Menu delete left glyph.
#define kMenuDeleteLeftGlyph 0x17
/// Menu left arrow dashed glyph.
#define kMenuLeftArrowDashedGlyph 0x18
/// Menu up arrow dashed glyph.
#define kMenuUpArrowDashedGlyph 0x19
/// Menu right arrow dashed glyph.
#define kMenuRightArrowDashedGlyph 0x1A
/// Menu escape glyph.
#define kMenuEscapeGlyph 0x1B
/// Menu clear glyph.
#define kMenuClearGlyph 0x1C
/// Menu left double quotes japanese glyph.
#define kMenuLeftDoubleQuotesJapaneseGlyph 0x1D
/// Menu right double quotes japanese glyph.
#define kMenuRightDoubleQuotesJapaneseGlyph 0x1E
/// Menu trademark japanese glyph.
#define kMenuTrademarkJapaneseGlyph 0x1F
/// Menu blank glyph.
#define kMenuBlankGlyph 0x61
/// Menu page up glyph.
#define kMenuPageUpGlyph 0x62
/// Menu caps lock glyph.
#define kMenuCapsLockGlyph 0x63
/// Menu left arrow glyph.
#define kMenuLeftArrowGlyph 0x64
/// Menu right arrow glyph.
#define kMenuRightArrowGlyph 0x65
/// Menu northwest arrow glyph.
#define kMenuNorthwestArrowGlyph 0x66
/// Menu help glyph.
#define kMenuHelpGlyph 0x67
/// Menu up arrow glyph.
#define kMenuUpArrowGlyph 0x68
/// Menu southeast arrow glyph.
#define kMenuSoutheastArrowGlyph 0x69
/// Menu down arrow glyph.
#define kMenuDownArrowGlyph 0x6A
/// Menu page down glyph.
#define kMenuPageDownGlyph 0x6B
/// Menu apple logo outline glyph.
#define kMenuAppleLogoOutlineGlyph 0x6C
/// Menu contextual menu glyph.
#define kMenuContextualMenuGlyph 0x6D
/// Menu power glyph.
#define kMenuPowerGlyph 0x6E
/// Menu f 1 glyph.
#define kMenuF1Glyph 0x6F
/// Menu f 2 glyph.
#define kMenuF2Glyph 0x70
/// Menu f 3 glyph.
#define kMenuF3Glyph 0x71
/// Menu f 4 glyph.
#define kMenuF4Glyph 0x72
/// Menu f 5 glyph.
#define kMenuF5Glyph 0x73
/// Menu f 6 glyph.
#define kMenuF6Glyph 0x74
/// Menu f 7 glyph.
#define kMenuF7Glyph 0x75
/// Menu f 8 glyph.
#define kMenuF8Glyph 0x76
/// Menu f 9 glyph.
#define kMenuF9Glyph 0x77
/// Menu f 10 glyph.
#define kMenuF10Glyph 0x78
/// Menu f 11 glyph.
#define kMenuF11Glyph 0x79
/// Menu f 12 glyph.
#define kMenuF12Glyph 0x7A
/// Menu f 13 glyph.
#define kMenuF13Glyph 0x87
/// Menu f 14 glyph.
#define kMenuF14Glyph 0x88
/// Menu f 15 glyph.
#define kMenuF15Glyph 0x89
/// Menu control ISO glyph.
#define kMenuControlISOGlyph 0x8A
/// Menu eject glyph.
#define kMenuEjectGlyph 0x8C
/// Menu eisu glyph.
#define kMenuEisuGlyph 0x8D
/// Menu kana glyph.
#define kMenuKanaGlyph 0x8E
/// Menu f 16 glyph.
#define kMenuF16Glyph 0x8F
/// Menu f 17 glyph.
#define kMenuF17Glyph 0x90
/// Menu f 18 glyph.
#define kMenuF18Glyph 0x91
/// Menu f 19 glyph.
#define kMenuF19Glyph 0x92

/// Menu attr excludes mark column.
#define kMenuAttrExcludesMarkColumn 0x01
/// Menu attr auto disable.
#define kMenuAttrAutoDisable 0x04
/// Menu attr use pencil glyph.
#define kMenuAttrUsePencilGlyph 0x08
/// Menu attr hidden.
#define kMenuAttrHidden 0x10
/// Menu attr condense separators.
#define kMenuAttrCondenseSeparators 0x20
/// Menu attr do not cache image.
#define kMenuAttrDoNotCacheImage 0x40
/// Menu attr do not use user command keys.
#define kMenuAttrDoNotUseUserCommandKeys 0x80

/// Menu item attr disabled.
#define kMenuItemAttrDisabled 0x01
/// Menu item attr icon disabled.
#define kMenuItemAttrIconDisabled 0x02
/// Menu item attr submenu parent choosable.
#define kMenuItemAttrSubmenuParentChoosable 0x04
/// Menu item attr dynamic.
#define kMenuItemAttrDynamic 0x08
/// Menu item attr not previous alternate.
#define kMenuItemAttrNotPreviousAlternate 0x10
/// Menu item attr hidden.
#define kMenuItemAttrHidden 0x20
/// Menu item attr separator.
#define kMenuItemAttrSeparator 0x40
/// Menu item attr section header.
#define kMenuItemAttrSectionHeader 0x80
/// Menu item attr ignore meta.
#define kMenuItemAttrIgnoreMeta 0x0100
/// Menu item attr auto repeat.
#define kMenuItemAttrAutoRepeat 0x0200
/// Menu item attr use virtual key.
#define kMenuItemAttrUseVirtualKey 0x0400
/// Menu item attr custom draw.
#define kMenuItemAttrCustomDraw 0x0800
/// Menu item attr include in cmd key matching.
#define kMenuItemAttrIncludeInCmdKeyMatching 0x1000
/// Menu item attr auto disable.
#define kMenuItemAttrAutoDisable 0x2000
/// Menu item attr update single item.
#define kMenuItemAttrUpdateSingleItem 0x4000

/// Gestalt contextual menu attr.
#define gestaltContextualMenuAttr 'cmnu'
/// Gestalt contextual menu unused bit.
#define gestaltContextualMenuUnusedBit 0
/// Gestalt contextual menu trap available.
#define gestaltContextualMenuTrapAvailable 1
/// Gestalt contextual menu has attribute and modifier keys.
#define gestaltContextualMenuHasAttributeAndModifierKeys 2
/// Gestalt contextual menu has unicode support.
#define gestaltContextualMenuHasUnicodeSupport 3

/// CM help item no help.
#define kCMHelpItemNoHelp 0
/// CM help item apple guide.
#define kCMHelpItemAppleGuide 1
/// CM help item other help.
#define kCMHelpItemOtherHelp 2
/// CM help item remove help.
#define kCMHelpItemRemoveHelp 3

/// CM nothing selected.
#define kCMNothingSelected 0
/// CM menu item selected.
#define kCMMenuItemSelected 1
/// CM show help selected.
#define kCMShowHelpSelected 3

/// The resource template of type 'MENU'.
type 'MENU' {
      integer;
     fill word[2];
      integer textMenuProc = 0;
     fill word;
     unsigned hex bitstring[31]
                     allEnabled = 0x7FFFFFFF;
     boolean disabled, enabled;
     pstring apple = "\0x14";
     wide array {
               pstring;
             byte noIcon;
             char noKey = "\0x00",
                             hierarchicalMenu = "\0x1B";
             char noMark = "\0x00",
                             check = "\0x12";
             fill bit;
              unsigned bitstring[7]
                              plain;
     };
     byte = 0;
};

/// The resource template of type 'MBAR'.
type 'MBAR' {
      integer = $$CountOf(MenuArray);
     wide array MenuArray{
              integer;
     };
};

/// The resource template of type 'mctb'.
type 'mctb' {
      integer = $$CountOf(MCTBArray);
     wide array MCTBArray {
         integer mctbLast = -99;
         integer;
         wide array [4] {
                   unsigned integer;
                 unsigned integer;
                 unsigned integer;
         };
         fill word;
     };
};

/// The resource template of type 'xmnu'.
type 'xmnu'
{
 switch
 {
      case versionZero:
          key integer = 0;

         integer = $$Countof(ItemExtensions);
           array ItemExtensions
           {
              switch
             {
                  case skipItem:
                     key integer=0;

                   case dataItem:
                     key integer=1;
                     unsigned longint;
                       unsigned hex byte;
                        fill byte;
                        fill long;
                      unsigned longint sysScript=-1,
                                         currScript=-2;
                     unsigned longint;
                       unsigned longint;
                      unsigned integer noHierID=0;
                     unsigned integer sysFont=0;
                      integer naturalGlyph=0;
               };
         };

        case versionOne:
           key integer = 1;

         integer = $$Countof(ItemExtensions);
           array ItemExtensions
           {
              switch
             {
                  case skipItem:
                     key integer=0;

                   case dataItem:
                     key integer=1;
                     unsigned longint;
                       unsigned hex byte;
                        unsigned hex byte noVKey=0;
                      unsigned hex longint noAttributes=0;
                       unsigned longint sysScript=-1,
                                         currScript=-2;
                     unsigned longint;
                       unsigned longint noIndent=0;
                       unsigned integer noHierID=0;
                     unsigned integer sysFont=0;
                      integer naturalGlyph=0;
               };
         };
 };
};

#if TARGET_OS_WIN32

/// The resource template of type 'MENA'.
type 'MENA' {
      integer = $$CountOf(MenuArray);
     longint;
     wide array MenuArray{
              char;
     };
};

#endif

#endif
