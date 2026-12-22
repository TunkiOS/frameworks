/// Rez definitions for Dialogs.h: its constants and resource templates.

#ifndef __DIALOGS_R__
#define __DIALOGS_R__

#ifndef __MACWINDOWS_R__
#include <HIToolbox/MacWindows.r>
#endif
#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Alert stop alert.
#define kAlertStopAlert 0
/// Alert note alert.
#define kAlertNoteAlert 1
/// Alert caution alert.
#define kAlertCautionAlert 2
/// Alert plain alert.
#define kAlertPlainAlert 3

/// Alert default OK text.
#define kAlertDefaultOKText (-1)
/// Alert default cancel text.
#define kAlertDefaultCancelText (-1)
/// Alert default other text.
#define kAlertDefaultOtherText (-1)

/// Alert std alert OK button.
#define kAlertStdAlertOKButton 1
/// Alert std alert cancel button.
#define kAlertStdAlertCancelButton 2
/// Alert std alert other button.
#define kAlertStdAlertOtherButton 3
/// Alert std alert help button.
#define kAlertStdAlertHelpButton 4

/// Dialog flags use theme background.
#define kDialogFlagsUseThemeBackground 0x01
/// Dialog flags use control hierarchy.
#define kDialogFlagsUseControlHierarchy 0x02
/// Dialog flags handle movable modal.
#define kDialogFlagsHandleMovableModal 0x04
/// Dialog flags use theme controls.
#define kDialogFlagsUseThemeControls 0x08
/// Dialog flags use compositing.
#define kDialogFlagsUseCompositing 0x0100

/// Alert flags use theme background.
#define kAlertFlagsUseThemeBackground 0x01
/// Alert flags use control hierarchy.
#define kAlertFlagsUseControlHierarchy 0x02
/// Alert flags alert is movable.
#define kAlertFlagsAlertIsMovable 0x04
/// Alert flags use theme controls.
#define kAlertFlagsUseThemeControls 0x08
/// Alert flags use compositing.
#define kAlertFlagsUseCompositing 0x0100

/// Dialog font no font style.
#define kDialogFontNoFontStyle 0
/// Dialog font use font mask.
#define kDialogFontUseFontMask 0x0001
/// Dialog font use face mask.
#define kDialogFontUseFaceMask 0x0002
/// Dialog font use size mask.
#define kDialogFontUseSizeMask 0x0004
/// Dialog font use fore color mask.
#define kDialogFontUseForeColorMask 0x0008
/// Dialog font use back color mask.
#define kDialogFontUseBackColorMask 0x0010
/// Dialog font use mode mask.
#define kDialogFontUseModeMask 0x0020
/// Dialog font use just mask.
#define kDialogFontUseJustMask 0x0040
/// Dialog font use all mask.
#define kDialogFontUseAllMask 0x00FF
/// Dialog font add font size mask.
#define kDialogFontAddFontSizeMask 0x0100
/// Dialog font use font name mask.
#define kDialogFontUseFontNameMask 0x0200
/// Dialog font add to meta font mask.
#define kDialogFontAddToMetaFontMask 0x0400

/// Dialog font use theme font ID mask.
#define kDialogFontUseThemeFontIDMask 0x0080
/// HI command other.
#define kHICommandOther 'othr'
/// Std CF string alert version one.
#define kStdCFStringAlertVersionOne 1
/// Std CF string alert version two.
#define kStdCFStringAlertVersionTwo 2

/// Std alert do not dispose sheet.
#define kStdAlertDoNotDisposeSheet 0x01
/// Std alert do not animate on default.
#define kStdAlertDoNotAnimateOnDefault 0x02
/// Std alert do not animate on cancel.
#define kStdAlertDoNotAnimateOnCancel 0x04
/// Std alert do not animate on other.
#define kStdAlertDoNotAnimateOnOther 0x08
/// Std alert do not close on help.
#define kStdAlertDoNotCloseOnHelp 0x10

/// The resource template of type 'actb'.
type 'actb' as 'wctb';

#ifndef ALRT_RezTemplateVersion
/// ALRT rez template version.
#define ALRT_RezTemplateVersion 1
#endif

/// The resource template of type 'ALRT'.
type 'ALRT' {
     rect;
     integer;

      wide array [4] {
               boolean OK, Cancel;
             boolean invisible, visible;
             unsigned bitstring[2] silent = 0
                             sound1, sound2, sound3;
     };

#if ALRT_RezTemplateVersion == 1

        unsigned integer noAutoCenter = 0x0000,
                                     centerMainScreen = 0x280a,
                                     alertPositionMainScreen = 0x300a,
                                      staggerMainScreen = 0x380a,
                                        centerParentWindow = 0xa80a,
                                       alertPositionParentWindow = 0xb00a,
                                        staggerParentWindow = 0xb80a,
                                      centerParentWindowScreen = 0x680a,
                                     alertPositionParentWindowScreen = 0x700a,
                                      staggerParentWindowScreen = 0x780a;
#endif
};

/// Silent stage.
#define silentStage OK, visible, silent
/// Silent stages.
#define silentStages { silentStage; silentStage; silentStage; silentStage; }

/// Beep stage.
#define beepStage OK, visible, sound1
/// Beep stages.
#define beepStages { beepStage; beepStage; beepStage; beepStage; }

/// The resource template of type 'dctb'.
type 'dctb' as 'wctb';

/// The resource template of type 'DITL'.
type 'DITL' {
      integer = $$CountOf(DITLarray) - 1;
     wide array DITLarray {
             fill long;
             rect;
             switch {
              case HelpItem:
                       boolean enabled,disabled;
                     key bitstring[7] = 1;

                      switch {
                           case HMScanhdlg:
                               byte = 4;
                             key int = 1;
                             integer;

                            case HMScanhrct:
                               byte = 4;
                             key int = 2;
                             integer;

                            case HMScanAppendhdlg:
                             byte = 6;
                             key int = 8;
                             integer;
                             integer;
                     };

               case Button:
                       boolean enabled,disabled;
                     key bitstring[7] = 4;
                      pstring;

                case CheckBox:
                     boolean enabled,disabled;
                     key bitstring[7] = 5;
                      pstring;

                case RadioButton:
                      boolean enabled,disabled;
                     key bitstring[7] = 6;
                      pstring;

                case Control:
                      boolean enabled,disabled;
                     key bitstring[7] = 7;
                      byte = 2;
                      integer;

                case StaticText:
                       boolean enabled,disabled;
                     key bitstring[7] = 8;
                      pstring;

               case EditText:
                     boolean enabled,disabled;
                     key bitstring[7] = 16;
                     pstring;
             case Icon:
                     boolean enabled,disabled;
                     key bitstring[7] = 32;
                     byte = 2;
                      integer;

                case Picture:
                      boolean enabled,disabled;
                     key bitstring[7] = 64;
                     byte = 2;
                      integer;

                case UserItem:
                     boolean enabled,disabled;
                     key bitstring[7] = 0;
                      byte = 0;
              };
             align word;
        };
};

#ifndef DLOG_RezTemplateVersion
/// DLOG rez template version.
#define DLOG_RezTemplateVersion 1
#endif

/// The resource template of type 'DLOG'.
type 'DLOG' {
     rect;
     integer documentProc,
                     dBoxProc,
                      plainDBox,
                     altDBoxProc,
                       noGrowDocProc,
                     movableDBoxProc,
                       zoomDocProc = 8,
                       zoomNoGrow = 12;
       byte invisible, visible;
     fill byte;
     byte noGoAway, goAway;
     fill byte;
     unsigned hex longint;
     integer;
     pstring;
#if DLOG_RezTemplateVersion == 1

       align word;
        unsigned integer noAutoCenter = 0x0000,
                                     centerMainScreen = 0x280a,
                                     alertPositionMainScreen = 0x300a,
                                      staggerMainScreen = 0x380a,
                                        centerParentWindow = 0xa80a,
                                       alertPositionParentWindow = 0xb00a,
                                        staggerParentWindow = 0xb80a,
                                      centerParentWindowScreen = 0x680a,
                                     alertPositionParentWindowScreen = 0x700a,
                                      staggerParentWindowScreen = 0x780a;
#endif
};

/// The resource template of type 'alrx'.
type 'alrx'
{
  switch
 {
      case versionZero:
          key integer=0;

            unsigned longint;
            longint;
           byte kUseClassicWindow,
                     kUseThemeWindow;
          fill byte;
           fill long;
           fill long;
           fill long;
           fill long;
           pstring;

       case versionOne:
           key integer=1;

            unsigned longint;
            longint;
           byte kUseClassicWindow,
                     kUseThemeWindow;
          fill byte;
           pstring;
 };
};

/// The resource template of type 'dlgx'.
type 'dlgx'
{
  switch
 {
      case versionZero:
          key integer=0;

            unsigned longint;
    };
};

/// The resource template of type 'dftb'.
type 'dftb'
{
 switch
 {
      case versionZero:
          key integer = 0;

         integer = $$Countof(FontStyle);
            array FontStyle
            {
              switch
             {
                  case skipItem:
                     key integer=0;

                   case dataItem:
                     key integer=1;integer;
                     integer;
                     integer;
                     integer;
                     integer;
                     integer;

                       unsigned integer;
                     unsigned integer;
                     unsigned integer;

                        unsigned integer;
                     unsigned integer;
                     unsigned integer;

                        pstring;
                };
         };
 };
};

#endif
