/// Rez definitions for MacWindows.h: its constants and resource templates.

#ifndef __MACWINDOWS_R__
#define __MACWINDOWS_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Alert window class.
#define kAlertWindowClass 1
/// Movable alert window class.
#define kMovableAlertWindowClass 2
/// Modal window class.
#define kModalWindowClass 3
/// Movable modal window class.
#define kMovableModalWindowClass 4
/// Floating window class.
#define kFloatingWindowClass 5
/// Document window class.
#define kDocumentWindowClass 6
/// Utility window class.
#define kUtilityWindowClass 8
/// Help window class.
#define kHelpWindowClass 10
/// Sheet window class.
#define kSheetWindowClass 11
/// Toolbar window class.
#define kToolbarWindowClass 12
/// Plain window class.
#define kPlainWindowClass 13
/// Overlay window class.
#define kOverlayWindowClass 14
/// Sheet alert window class.
#define kSheetAlertWindowClass 15
/// Alt plain window class.
#define kAltPlainWindowClass 16
/// Simple window class.
#define kSimpleWindowClass 18
/// Drawer window class.
#define kDrawerWindowClass 20
/// All window classes.
#define kAllWindowClasses 0xFFFFFFFF

/// Window no attributes.
#define kWindowNoAttributes 0
/// Window close box attribute.
#define kWindowCloseBoxAttribute 0x01
/// Window horizontal zoom attribute.
#define kWindowHorizontalZoomAttribute 0x02
/// Window vertical zoom attribute.
#define kWindowVerticalZoomAttribute 0x04
/// Window full zoom attribute.
#define kWindowFullZoomAttribute 0x06
/// Window collapse box attribute.
#define kWindowCollapseBoxAttribute 0x08
/// Window resizable attribute.
#define kWindowResizableAttribute 0x10
/// Window side titlebar attribute.
#define kWindowSideTitlebarAttribute 0x20
/// Window toolbar button attribute.
#define kWindowToolbarButtonAttribute 0x40
/// Window unified title and toolbar attribute.
#define kWindowUnifiedTitleAndToolbarAttribute 0x80
/// Window metal attribute.
#define kWindowMetalAttribute 0x0100
/// Window no title bar attribute.
#define kWindowNoTitleBarAttribute 0x0200
/// Window textured square corners attribute.
#define kWindowTexturedSquareCornersAttribute 0x0400
/// Window metal no content separator attribute.
#define kWindowMetalNoContentSeparatorAttribute 0x0800
/// Window has round bottom bar corners attribute.
#define kWindowHasRoundBottomBarCornersAttribute 0x1000
/// Window does not cycle attribute.
#define kWindowDoesNotCycleAttribute 0x8000
/// Window no updates attribute.
#define kWindowNoUpdatesAttribute 0x00010000
/// Window no activates attribute.
#define kWindowNoActivatesAttribute 0x00020000
/// Window opaque for events attribute.
#define kWindowOpaqueForEventsAttribute 0x00040000
/// Window compositing attribute.
#define kWindowCompositingAttribute 0x00080000
/// Window no shadow attribute.
#define kWindowNoShadowAttribute 0x00200000
/// Window can be visible without login attribute.
#define kWindowCanBeVisibleWithoutLoginAttribute 0x00400000
/// Window hide on suspend attribute.
#define kWindowHideOnSuspendAttribute 0x01000000
/// Window async drag attribute.
#define kWindowAsyncDragAttribute 0x00800000
/// Window standard handler attribute.
#define kWindowStandardHandlerAttribute 0x02000000
/// Window hide on full screen attribute.
#define kWindowHideOnFullScreenAttribute 0x04000000
/// Window in window menu attribute.
#define kWindowInWindowMenuAttribute 0x08000000
/// Window live resize attribute.
#define kWindowLiveResizeAttribute 0x10000000
/// Window ignore clicks attribute.
#define kWindowIgnoreClicksAttribute 0x20000000
/// Window high resolution capable attribute.
#define kWindowHighResolutionCapableAttribute 0x00100000
/// Window standard document attributes.
#define kWindowStandardDocumentAttributes 0x1F
/// Window standard floating attributes.
#define kWindowStandardFloatingAttributes 0x09

/// Window framework scaled attribute.
#define kWindowFrameworkScaledAttribute 0x00100000
/// Window def proc type.
#define kWindowDefProcType 'WDEF'
/// Standard window definition.
#define kStandardWindowDefinition 0
/// Round window definition.
#define kRoundWindowDefinition 1
/// Floating window definition.
#define kFloatingWindowDefinition 124

/// Document window variant code.
#define kDocumentWindowVariantCode 0
/// Modal dialog variant code.
#define kModalDialogVariantCode 1
/// Plain dialog variant code.
#define kPlainDialogVariantCode 2
/// Shadow dialog variant code.
#define kShadowDialogVariantCode 3
/// Movable modal dialog variant code.
#define kMovableModalDialogVariantCode 5
/// Alert variant code.
#define kAlertVariantCode 7
/// Movable alert variant code.
#define kMovableAlertVariantCode 9
/// Side floater variant code.
#define kSideFloaterVariantCode 8

/// Window document def proc res ID.
#define kWindowDocumentDefProcResID 64
/// Window dialog def proc res ID.
#define kWindowDialogDefProcResID 65
/// Window utility def proc res ID.
#define kWindowUtilityDefProcResID 66
/// Window utility side title def proc res ID.
#define kWindowUtilitySideTitleDefProcResID 67
/// Window sheet def proc res ID.
#define kWindowSheetDefProcResID 68
/// Window simple def proc res ID.
#define kWindowSimpleDefProcResID 69
/// Window sheet alert def proc res ID.
#define kWindowSheetAlertDefProcResID 70

/// Window document proc.
#define kWindowDocumentProc 1024
/// Window grow document proc.
#define kWindowGrowDocumentProc 1025
/// Window vert zoom document proc.
#define kWindowVertZoomDocumentProc 1026
/// Window vert zoom grow document proc.
#define kWindowVertZoomGrowDocumentProc 1027
/// Window horiz zoom document proc.
#define kWindowHorizZoomDocumentProc 1028
/// Window horiz zoom grow document proc.
#define kWindowHorizZoomGrowDocumentProc 1029
/// Window full zoom document proc.
#define kWindowFullZoomDocumentProc 1030
/// Window full zoom grow document proc.
#define kWindowFullZoomGrowDocumentProc 1031

/// Window plain dialog proc.
#define kWindowPlainDialogProc 1040
/// Window shadow dialog proc.
#define kWindowShadowDialogProc 1041
/// Window modal dialog proc.
#define kWindowModalDialogProc 1042
/// Window movable modal dialog proc.
#define kWindowMovableModalDialogProc 1043
/// Window alert proc.
#define kWindowAlertProc 1044
/// Window movable alert proc.
#define kWindowMovableAlertProc 1045

/// Window movable modal grow proc.
#define kWindowMovableModalGrowProc 1046

/// Window float proc.
#define kWindowFloatProc 1057
/// Window float grow proc.
#define kWindowFloatGrowProc 1059
/// Window float vert zoom proc.
#define kWindowFloatVertZoomProc 1061
/// Window float vert zoom grow proc.
#define kWindowFloatVertZoomGrowProc 1063
/// Window float horiz zoom proc.
#define kWindowFloatHorizZoomProc 1065
/// Window float horiz zoom grow proc.
#define kWindowFloatHorizZoomGrowProc 1067
/// Window float full zoom proc.
#define kWindowFloatFullZoomProc 1069
/// Window float full zoom grow proc.
#define kWindowFloatFullZoomGrowProc 1071

/// Window float side proc.
#define kWindowFloatSideProc 1073
/// Window float side grow proc.
#define kWindowFloatSideGrowProc 1075
/// Window float side vert zoom proc.
#define kWindowFloatSideVertZoomProc 1077
/// Window float side vert zoom grow proc.
#define kWindowFloatSideVertZoomGrowProc 1079
/// Window float side horiz zoom proc.
#define kWindowFloatSideHorizZoomProc 1081
/// Window float side horiz zoom grow proc.
#define kWindowFloatSideHorizZoomGrowProc 1083
/// Window float side full zoom proc.
#define kWindowFloatSideFullZoomProc 1085
/// Window float side full zoom grow proc.
#define kWindowFloatSideFullZoomGrowProc 1087

/// Window sheet proc.
#define kWindowSheetProc 1088
/// Window sheet alert proc.
#define kWindowSheetAlertProc 1120

/// Window simple proc.
#define kWindowSimpleProc 1104
/// Window simple frame proc.
#define kWindowSimpleFrameProc 1105

/// Window overlay proc.
#define kWindowOverlayProc 1136
/// Window no position.
#define kWindowNoPosition 0x0000
/// Window default position.
#define kWindowDefaultPosition 0x0000
/// Window center main screen.
#define kWindowCenterMainScreen 0x280A
/// Window alert position main screen.
#define kWindowAlertPositionMainScreen 0x300A
/// Window stagger main screen.
#define kWindowStaggerMainScreen 0x380A
/// Window center parent window.
#define kWindowCenterParentWindow 0xA80A
/// Window alert position parent window.
#define kWindowAlertPositionParentWindow 0xB00A
/// Window stagger parent window.
#define kWindowStaggerParentWindow 0xB80A
/// Window center parent window screen.
#define kWindowCenterParentWindowScreen 0x680A
/// Window alert position parent window screen.
#define kWindowAlertPositionParentWindowScreen 0x700A
/// Window stagger parent window screen.
#define kWindowStaggerParentWindowScreen 0x780A

/// Window center on main screen.
#define kWindowCenterOnMainScreen 1
/// Window center on parent window.
#define kWindowCenterOnParentWindow 2
/// Window center on parent window screen.
#define kWindowCenterOnParentWindowScreen 3
/// Window cascade on main screen.
#define kWindowCascadeOnMainScreen 4
/// Window cascade on parent window.
#define kWindowCascadeOnParentWindow 5
/// Window cascade on parent window screen.
#define kWindowCascadeOnParentWindowScreen 6
/// Window cascade start at parent window screen.
#define kWindowCascadeStartAtParentWindowScreen 10
/// Window alert position on main screen.
#define kWindowAlertPositionOnMainScreen 7
/// Window alert position on parent window.
#define kWindowAlertPositionOnParentWindow 8
/// Window alert position on parent window screen.
#define kWindowAlertPositionOnParentWindowScreen 9

/// Window definition version one.
#define kWindowDefinitionVersionOne 1
/// Window definition version two.
#define kWindowDefinitionVersionTwo 2

/// Window is collapsed state.
#define kWindowIsCollapsedState 0x01
/// Stored window system tag.
#define kStoredWindowSystemTag 'appl'
/// Stored basic window description ID.
#define kStoredBasicWindowDescriptionID 'sbas'
/// Stored window pascal title ID.
#define kStoredWindowPascalTitleID 's255'
/// Stored window title CF string ID.
#define kStoredWindowTitleCFStringID 'cfst'

/// The resource template of type 'wind'.
type 'wind' as 'flac';

#ifndef wctb_RezTemplateVersion
#ifdef oldTemp
/// Wctb rez template version.
#define wctb_RezTemplateVersion 0
#else
/// Wctb rez template version.
#define wctb_RezTemplateVersion 1
#endif
#endif

/// The resource template of type 'wctb'.
type 'wctb' {
#if wctb_RezTemplateVersion == 0
            unsigned hex longint;
         integer;
#elif wctb_RezTemplateVersion == 1
          unsigned hex longint = 0;
         integer = 0;
#endif
          integer = $$Countof(ColorSpec) - 1;
         wide array ColorSpec {
                 integer wContentColor,
                             wFrameColor,
                               wTextColor,
                                wHiliteColor,
                              wTitleBarColor,
                                wHiliteLight,
                              wHiliteDark,
                               wTitleBarLight,
                                wTitleBarDark,
                             wDialogLight,
                              wDialogDark,
                               wTingeLight,
                               wTingeDark;
                    unsigned integer;
                 unsigned integer;
                 unsigned integer;
         };
 };

#ifndef WIND_RezTemplateVersion
/// WIND rez template version.
#define WIND_RezTemplateVersion 1
#endif

/// The resource template of type 'WIND'.
type 'WIND' {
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
     pstring Untitled = "Untitled";

#if WIND_RezTemplateVersion == 1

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

#endif
