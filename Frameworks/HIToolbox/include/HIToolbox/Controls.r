/// Rez definitions for Controls.h: its constants and resource templates.

#ifndef __CONTROLS_R__
#define __CONTROLS_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control no variant.
#define kControlNoVariant 0
/// Control uses owning windows font variant.
#define kControlUsesOwningWindowsFontVariant 0x08

/// Control no part.
#define kControlNoPart 0
/// Control indicator part.
#define kControlIndicatorPart 129
/// Control disabled part.
#define kControlDisabledPart 254
/// Control inactive part.
#define kControlInactivePart 255

/// Control entire control.
#define kControlEntireControl 0
/// Control structure meta part.
#define kControlStructureMetaPart (-1)
/// Control content meta part.
#define kControlContentMetaPart (-2)
/// Control opaque meta part.
#define kControlOpaqueMetaPart (-3)
/// Control clickable meta part.
#define kControlClickableMetaPart (-4)

/// Control focus no part.
#define kControlFocusNoPart 0
/// Control focus next part.
#define kControlFocusNextPart (-1)
/// Control focus prev part.
#define kControlFocusPrevPart (-2)

/// Control collection tag bounds.
#define kControlCollectionTagBounds 'boun'
/// Control collection tag value.
#define kControlCollectionTagValue 'valu'
/// Control collection tag minimum.
#define kControlCollectionTagMinimum 'min '
/// Control collection tag maximum.
#define kControlCollectionTagMaximum 'max '
/// Control collection tag view size.
#define kControlCollectionTagViewSize 'view'
/// Control collection tag visibility.
#define kControlCollectionTagVisibility 'visi'
/// Control collection tag ref con.
#define kControlCollectionTagRefCon 'refc'
/// Control collection tag title.
#define kControlCollectionTagTitle 'titl'
/// Control collection tag unicode title.
#define kControlCollectionTagUnicodeTitle 'uttl'
/// Control collection tag ID signature.
#define kControlCollectionTagIDSignature 'idsi'
/// Control collection tag IDID.
#define kControlCollectionTagIDID 'idid'
/// Control collection tag command.
#define kControlCollectionTagCommand 'cmd '
/// Control collection tag var code.
#define kControlCollectionTagVarCode 'varc'

/// Control content text only.
#define kControlContentTextOnly 0
/// Control no content.
#define kControlNoContent 0
/// Control content icon suite res.
#define kControlContentIconSuiteRes 1
/// Control content c icon res.
#define kControlContentCIconRes 2
/// Control content pict res.
#define kControlContentPictRes 3
/// Control content ICON res.
#define kControlContentICONRes 4
/// Control content alert icon res.
#define kControlContentAlertIconRes 5
/// Control content icon suite handle.
#define kControlContentIconSuiteHandle 129
/// Control content c icon handle.
#define kControlContentCIconHandle 130
/// Control content pict handle.
#define kControlContentPictHandle 131
/// Control content icon ref.
#define kControlContentIconRef 132
/// Control content ICON.
#define kControlContentICON 133
/// Control content CG image ref.
#define kControlContentCGImageRef 134

/// Control key script behavior allow any script.
#define kControlKeyScriptBehaviorAllowAnyScript 'any '
/// Control key script behavior prefers roman.
#define kControlKeyScriptBehaviorPrefersRoman 'prmn'
/// Control key script behavior requires roman.
#define kControlKeyScriptBehaviorRequiresRoman 'rrmn'

/// Control font big system font.
#define kControlFontBigSystemFont (-1)
/// Control font small system font.
#define kControlFontSmallSystemFont (-2)
/// Control font small bold system font.
#define kControlFontSmallBoldSystemFont (-3)
/// Control font view system font.
#define kControlFontViewSystemFont (-4)
/// Control font mini system font.
#define kControlFontMiniSystemFont (-5)

/// Control use font mask.
#define kControlUseFontMask 0x0001
/// Control use face mask.
#define kControlUseFaceMask 0x0002
/// Control use size mask.
#define kControlUseSizeMask 0x0004
/// Control use fore color mask.
#define kControlUseForeColorMask 0x0008
/// Control use back color mask.
#define kControlUseBackColorMask 0x0010
/// Control use mode mask.
#define kControlUseModeMask 0x0020
/// Control use just mask.
#define kControlUseJustMask 0x0040
/// Control use all mask.
#define kControlUseAllMask 0x00FF
/// Control add font size mask.
#define kControlAddFontSizeMask 0x0100

/// Control add to meta font mask.
#define kControlAddToMetaFontMask 0x0200
/// Control use theme font ID mask.
#define kControlUseThemeFontIDMask 0x0080
/// Do not activate and ignore click.
#define kDoNotActivateAndIgnoreClick 0
/// Do not activate and handle click.
#define kDoNotActivateAndHandleClick 1
/// Activate and ignore click.
#define kActivateAndIgnoreClick 2
/// Activate and handle click.
#define kActivateAndHandleClick 3

/// Control font style tag.
#define kControlFontStyleTag 'font'
/// Control key filter tag.
#define kControlKeyFilterTag 'fltr'
/// Control kind tag.
#define kControlKindTag 'kind'
/// Control size tag.
#define kControlSizeTag 'size'
/// Control content tag.
#define kControlContentTag 'cont'
/// Control theme text font tag.
#define kControlThemeTextFontTag 'thft'
/// Control theme text horizontal flush tag.
#define kControlThemeTextHorizontalFlushTag 'thhf'
/// Control theme text vertical flush tag.
#define kControlThemeTextVerticalFlushTag 'thvf'
/// Control theme text truncation tag.
#define kControlThemeTextTruncationTag 'thtt'
/// Control theme text info tag.
#define kControlThemeTextInfoTag 'thti'

/// Control supports ghosting.
#define kControlSupportsGhosting 0x01
/// Control supports embedding.
#define kControlSupportsEmbedding 0x02
/// Control supports focus.
#define kControlSupportsFocus 0x04
/// Control wants idle.
#define kControlWantsIdle 0x08
/// Control wants activate.
#define kControlWantsActivate 0x10
/// Control handles tracking.
#define kControlHandlesTracking 0x20
/// Control supports data access.
#define kControlSupportsDataAccess 0x40
/// Control has special background.
#define kControlHasSpecialBackground 0x80
/// Control gets focus on click.
#define kControlGetsFocusOnClick 0x0100
/// Control supports calc best rect.
#define kControlSupportsCalcBestRect 0x0200
/// Control supports live feedback.
#define kControlSupportsLiveFeedback 0x0400
/// Control has radio behavior.
#define kControlHasRadioBehavior 0x0800
/// Control supports drag and drop.
#define kControlSupportsDragAndDrop 0x1000
/// Control auto toggles.
#define kControlAutoToggles 0x4000
/// Control supports get region.
#define kControlSupportsGetRegion 0x00020000
/// Control supports flattening.
#define kControlSupportsFlattening 0x00080000
/// Control supports set cursor.
#define kControlSupportsSetCursor 0x00100000
/// Control supports contextual menus.
#define kControlSupportsContextualMenus 0x00200000
/// Control supports click activation.
#define kControlSupportsClickActivation 0x00400000
/// Control idles with timer.
#define kControlIdlesWithTimer 0x00800000
/// Control inverts up down value meaning.
#define kControlInvertsUpDownValueMeaning 0x01000000

#if !__LP64__
/// Draw cntl.
#define drawCntl 0
/// Test cntl.
#define testCntl 1
/// Calc c rgns.
#define calcCRgns 2
/// Init cntl.
#define initCntl 3
/// Disp cntl.
#define dispCntl 4
/// Pos cntl.
#define posCntl 5
/// Thumb cntl.
#define thumbCntl 6
/// Drag cntl.
#define dragCntl 7
/// Auto track.
#define autoTrack 8
/// Calc cntl rgn.
#define calcCntlRgn 10
/// Calc thumb rgn.
#define calcThumbRgn 11
/// Draw thumb outline.
#define drawThumbOutline 12
/// Control msg draw ghost.
#define kControlMsgDrawGhost 13
/// Control msg calc best rect.
#define kControlMsgCalcBestRect 14
/// Control msg handle tracking.
#define kControlMsgHandleTracking 15
/// Control msg focus.
#define kControlMsgFocus 16
/// Control msg key down.
#define kControlMsgKeyDown 17
/// Control msg idle.
#define kControlMsgIdle 18
/// Control msg get features.
#define kControlMsgGetFeatures 19
/// Control msg set data.
#define kControlMsgSetData 20
/// Control msg get data.
#define kControlMsgGetData 21
/// Control msg activate.
#define kControlMsgActivate 22
/// Control msg set up background.
#define kControlMsgSetUpBackground 23
/// Control msg calc value from pos.
#define kControlMsgCalcValueFromPos 26
/// Control msg test new msg support.
#define kControlMsgTestNewMsgSupport 27
/// Control msg sub value changed.
#define kControlMsgSubValueChanged 25
/// Control msg sub control added.
#define kControlMsgSubControlAdded 28
/// Control msg sub control removed.
#define kControlMsgSubControlRemoved 29
/// Control msg apply text color.
#define kControlMsgApplyTextColor 30
/// Control msg get region.
#define kControlMsgGetRegion 31
/// Control msg flatten.
#define kControlMsgFlatten 32
/// Control msg set cursor.
#define kControlMsgSetCursor 33
/// Control msg drag enter.
#define kControlMsgDragEnter 38
/// Control msg drag leave.
#define kControlMsgDragLeave 39
/// Control msg drag within.
#define kControlMsgDragWithin 40
/// Control msg drag receive.
#define kControlMsgDragReceive 41
/// Control msg display debug info.
#define kControlMsgDisplayDebugInfo 46
/// Control msg contextual menu click.
#define kControlMsgContextualMenuClick 47
/// Control msg get click activation.
#define kControlMsgGetClickActivation 48

#endif

/// Control size normal.
#define kControlSizeNormal 0
/// Control size small.
#define kControlSizeSmall 1
/// Control size large.
#define kControlSizeLarge 2
/// Control size mini.
#define kControlSizeMini 3
/// Control size auto.
#define kControlSizeAuto 0xFFFF

/// Draw control entire control.
#define kDrawControlEntireControl 0
/// Draw control indicator only.
#define kDrawControlIndicatorOnly 129

#if !__LP64__
/// Drag control entire control.
#define kDragControlEntireControl 0
/// Drag control indicator.
#define kDragControlIndicator 1

#endif

#if !__LP64__
/// Control supports new messages.
#define kControlSupportsNewMessages ' ok '
#endif

/// Control key filter block key.
#define kControlKeyFilterBlockKey 0
/// Control key filter pass key.
#define kControlKeyFilterPassKey 1

/// Control kind signature apple.
#define kControlKindSignatureApple 'appl'
#if !__LP64__

#ifdef oldTemp
/// The resource template of type 'cctb'.
  type 'cctb' {
          unsigned hex longint;
         integer;
         integer = $$Countof(ColorSpec) - 1;
         wide array ColorSpec {
                 integer cFrameColor,
                             cBodyColor,
                                cTextColor,
                                cElevatorColor;
                    unsigned integer;
                 unsigned integer;
                 unsigned integer;
         };
 };
#else
/// The resource template of type 'cctb'.
   type 'cctb' {
          unsigned hex longint = 0;
         integer = 0;
         integer = $$Countof(ColorSpec) - 1;
         wide array ColorSpec {
                 integer cFrameColor,
                             cBodyColor,
                                cTextColor,
                                cElevatorColor,
                                cFillPatColor,
                             cArrowsLight,
                              cArrowsDark,
                               cThumbLight,
                               cThumbDark,
                                cHiliteLight,
                              cHiliteDark,
                               cTitleBarLight,
                                cTitleBarDark,
                             cTingeLight,
                               cTingeDark;
                    unsigned integer;
                 unsigned integer;
                 unsigned integer;
         };
 };
#endif

/// The resource template of type 'CNTL'.
type 'CNTL' {
      rect;
     integer;
     byte invisible, visible;
     fill byte;
     integer;
     integer;
     integer pushButProc,
                     checkBoxProc,
                      radioButProc,
                      pushButProcUseWFont = 8,
                       checkBoxProcUseWFont,
                      radioButProcUseWFont,
                      scrollBarProc = 16;
        longint;
     pstring;
};

/// Popup menu CDE fproc.
#define popupMenuCDEFproc 1008

#endif

#endif
