/// The Window Manager: creating, ordering, sizing and grouping windows.
#ifndef __MACWINDOWS__
#define __MACWINDOWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/Drag.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/HIToolbar.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The HI window ref type.
typedef WindowRef HIWindowRef;

/// The property creator type.
typedef OSType PropertyCreator;

/// The property tag type.
typedef OSType PropertyTag;

/// The window class type.
typedef UInt32 WindowClass;

/// Constants.
enum {
    /// Alert window class.
    kAlertWindowClass = 1,
    /// Movable alert window class.
    kMovableAlertWindowClass = 2,
    /// Modal window class.
    kModalWindowClass = 3,
    /// Movable modal window class.
    kMovableModalWindowClass = 4,
    /// Floating window class.
    kFloatingWindowClass = 5,
    /// Document window class.
    kDocumentWindowClass = 6,
    /// Utility window class.
    kUtilityWindowClass = 8,
    /// Help window class.
    kHelpWindowClass = 10,
    /// Sheet window class.
    kSheetWindowClass = 11,
    /// Toolbar window class.
    kToolbarWindowClass = 12,
    /// Plain window class.
    kPlainWindowClass = 13,
    /// Overlay window class.
    kOverlayWindowClass = 14,
    /// Sheet alert window class.
    kSheetAlertWindowClass = 15,
    /// Alt plain window class.
    kAltPlainWindowClass = 16,
    /// Simple window class.
    kSimpleWindowClass = 18,
    /// Drawer window class.
    kDrawerWindowClass = 20,
    /// All window classes.
    kAllWindowClasses = -1
};

/// HI window bit values.
enum {
    /// HI window bit: close box.
    kHIWindowBitCloseBox = 1,
    /// HI window bit: zoom box.
    kHIWindowBitZoomBox = 2,
    /// HI window bit: collapse box.
    kHIWindowBitCollapseBox = 4,
    /// HI window bit: resizable.
    kHIWindowBitResizable = 5,
    /// HI window bit: side titlebar.
    kHIWindowBitSideTitlebar = 6,
    /// HI window bit: toolbar button.
    kHIWindowBitToolbarButton = 7,
    /// HI window bit: unified title and toolbar.
    kHIWindowBitUnifiedTitleAndToolbar = 8,
    /// HI window bit: textured.
    kHIWindowBitTextured = 9,
    /// HI window bit: no title bar.
    kHIWindowBitNoTitleBar = 10,
    /// HI window bit: textured square corners.
    kHIWindowBitTexturedSquareCorners = 11,
    /// HI window bit: no textured content separator.
    kHIWindowBitNoTexturedContentSeparator = 12,
    /// HI window bit: round bottom bar corners.
    kHIWindowBitRoundBottomBarCorners = 13,
    /// HI window bit: does not cycle.
    kHIWindowBitDoesNotCycle = 16,
    /// HI window bit: no updates.
    kHIWindowBitNoUpdates = 17,
    /// HI window bit: no activates.
    kHIWindowBitNoActivates = 18,
    /// HI window bit: opaque for events.
    kHIWindowBitOpaqueForEvents = 19,
    /// HI window bit: compositing.
    kHIWindowBitCompositing = 20,
    /// HI window bit: high resolution capable.
    kHIWindowBitHighResolutionCapable = 21,
    /// HI window bit: no shadow.
    kHIWindowBitNoShadow = 22,
    /// HI window bit: can be visible without login.
    kHIWindowBitCanBeVisibleWithoutLogin = 23,
    /// HI window bit: async drag.
    kHIWindowBitAsyncDrag = 24,
    /// HI window bit: hide on suspend.
    kHIWindowBitHideOnSuspend = 25,
    /// HI window bit: standard handler.
    kHIWindowBitStandardHandler = 26,
    /// HI window bit: hide on full screen.
    kHIWindowBitHideOnFullScreen = 27,
    /// HI window bit: in window menu.
    kHIWindowBitInWindowMenu = 28,
    /// HI window bit: live resize.
    kHIWindowBitLiveResize = 29,
    /// HI window bit: ignore clicks.
    kHIWindowBitIgnoreClicks = 30,
    /// HI window bit: no constrain.
    kHIWindowBitNoConstrain = 32,
    /// HI window bit: does not hide.
    kHIWindowBitDoesNotHide = 33,
    /// HI window bit: auto view drag tracking.
    kHIWindowBitAutoViewDragTracking = 34,
    /// HI window bit: auto calibration.
    kHIWindowBitAutoCalibration = 36,
    /// HI window bit: full screen primary.
    kHIWindowBitFullScreenPrimary = 45,
    /// HI window bit: full screen auxiliary.
    kHIWindowBitFullScreenAuxiliary = 46
};

/// Window values.
enum {
    /// Window: no attributes.
    kWindowNoAttributes = 0,
    /// Window: close box attribute.
    kWindowCloseBoxAttribute = (1 << (kHIWindowBitCloseBox - 1)),
    /// Window: horizontal zoom attribute.
    kWindowHorizontalZoomAttribute = (1 << (kHIWindowBitZoomBox - 1)),
    /// Window: vertical zoom attribute.
    kWindowVerticalZoomAttribute = (1 << kHIWindowBitZoomBox),
    /// Window: full zoom attribute.
    kWindowFullZoomAttribute = (kWindowVerticalZoomAttribute | kWindowHorizontalZoomAttribute),
    /// Window: collapse box attribute.
    kWindowCollapseBoxAttribute = (1 << (kHIWindowBitCollapseBox - 1)),
    /// Window: resizable attribute.
    kWindowResizableAttribute = (1 << (kHIWindowBitResizable - 1)),
    /// Window: side titlebar attribute.
    kWindowSideTitlebarAttribute = (1 << (kHIWindowBitSideTitlebar - 1)),
    /// Window: toolbar button attribute.
    kWindowToolbarButtonAttribute = (1 << (kHIWindowBitToolbarButton - 1)),
    /// Window: unified title and toolbar attribute.
    kWindowUnifiedTitleAndToolbarAttribute = (1 << (kHIWindowBitUnifiedTitleAndToolbar - 1)),
    /// Window: metal attribute.
    kWindowMetalAttribute = (1 << (kHIWindowBitTextured - 1)),
    /// Window: no title bar attribute.
    kWindowNoTitleBarAttribute = (1 << (kHIWindowBitNoTitleBar - 1)),
    /// Window: textured square corners attribute.
    kWindowTexturedSquareCornersAttribute = (1 << (kHIWindowBitTexturedSquareCorners - 1)),
    /// Window: metal no content separator attribute.
    kWindowMetalNoContentSeparatorAttribute = (1 << (kHIWindowBitNoTexturedContentSeparator - 1)),
    /// Window: has round bottom bar corners attribute.
    kWindowHasRoundBottomBarCornersAttribute = (1 << (kHIWindowBitRoundBottomBarCorners - 1)),
    /// Window: does not cycle attribute.
    kWindowDoesNotCycleAttribute = (1 << (kHIWindowBitDoesNotCycle - 1)),
    /// Window: no updates attribute.
    kWindowNoUpdatesAttribute = (1 << (kHIWindowBitNoUpdates - 1)),
    /// Window: no activates attribute.
    kWindowNoActivatesAttribute = (1 << (kHIWindowBitNoActivates - 1)),
    /// Window: opaque for events attribute.
    kWindowOpaqueForEventsAttribute = (1 << (kHIWindowBitOpaqueForEvents - 1)),
    /// Window: compositing attribute.
    kWindowCompositingAttribute = (1 << (kHIWindowBitCompositing - 1)),
    /// Window: no shadow attribute.
    kWindowNoShadowAttribute = (1 << (kHIWindowBitNoShadow - 1)),
    /// Window: can be visible without login attribute.
    kWindowCanBeVisibleWithoutLoginAttribute = (1 << (kHIWindowBitCanBeVisibleWithoutLogin - 1)),
    /// Window: hide on suspend attribute.
    kWindowHideOnSuspendAttribute = (1 << (kHIWindowBitHideOnSuspend - 1)),
    /// Window: async drag attribute.
    kWindowAsyncDragAttribute = (1 << (kHIWindowBitAsyncDrag - 1)),
    /// Window: standard handler attribute.
    kWindowStandardHandlerAttribute = (1 << (kHIWindowBitStandardHandler - 1)),
    /// Window: hide on full screen attribute.
    kWindowHideOnFullScreenAttribute = (1 << (kHIWindowBitHideOnFullScreen - 1)),
    /// Window: in window menu attribute.
    kWindowInWindowMenuAttribute = (1 << (kHIWindowBitInWindowMenu - 1)),
    /// Window: live resize attribute.
    kWindowLiveResizeAttribute = (1 << (kHIWindowBitLiveResize - 1)),
    /// Window: ignore clicks attribute.
    kWindowIgnoreClicksAttribute = (1 << (kHIWindowBitIgnoreClicks - 1)),
    /// Window: high resolution capable attribute.
    kWindowHighResolutionCapableAttribute = (1 << (kHIWindowBitHighResolutionCapable - 1)),
    /// Window: standard document attributes.
    kWindowStandardDocumentAttributes = (kWindowCloseBoxAttribute | kWindowFullZoomAttribute | kWindowCollapseBoxAttribute | kWindowResizableAttribute),
    /// Window: standard floating attributes.
    kWindowStandardFloatingAttributes = (kWindowCloseBoxAttribute | kWindowCollapseBoxAttribute)
};

/// Constants.
enum {
    /// Window no constrain attribute.
    kWindowNoConstrainAttribute = 0x80000000
};

/// The window attributes type.
typedef OptionBits WindowAttributes;

/// Constants.
enum {
    /// HI window bit framework scaled.
    kHIWindowBitFrameworkScaled = kHIWindowBitHighResolutionCapable
};

/// Constants.
enum {
    /// Window framework scaled attribute.
    kWindowFrameworkScaledAttribute = kWindowHighResolutionCapableAttribute
};

/// Constants.
enum {
    /// Window def proc type.
    kWindowDefProcType = 'WDEF'
};

/// Constants.
enum {
    /// Standard window definition.
    kStandardWindowDefinition = 0,
    /// Round window definition.
    kRoundWindowDefinition = 1,
    /// Floating window definition.
    kFloatingWindowDefinition = 124
};

/// Constants.
enum {
    /// Document window variant code.
    kDocumentWindowVariantCode = 0,
    /// Modal dialog variant code.
    kModalDialogVariantCode = 1,
    /// Plain dialog variant code.
    kPlainDialogVariantCode = 2,
    /// Shadow dialog variant code.
    kShadowDialogVariantCode = 3,
    /// Movable modal dialog variant code.
    kMovableModalDialogVariantCode = 5,
    /// Alert variant code.
    kAlertVariantCode = 7,
    /// Movable alert variant code.
    kMovableAlertVariantCode = 9,
    /// Side floater variant code.
    kSideFloaterVariantCode = 8
};

/// Constants.
enum {
    /// Document proc.
    documentProc = 0,
    /// D box proc.
    dBoxProc = 1,
    /// Plain d box.
    plainDBox = 2,
    /// Alt d box proc.
    altDBoxProc = 3,
    /// No grow doc proc.
    noGrowDocProc = 4,
    /// Movable d box proc.
    movableDBoxProc = 5,
    /// Zoom doc proc.
    zoomDocProc = 8,
    /// Zoom no grow.
    zoomNoGrow = 12,
    /// Float proc.
    floatProc = 1985,
    /// Float grow proc.
    floatGrowProc = 1987,
    /// Float zoom proc.
    floatZoomProc = 1989,
    /// Float zoom grow proc.
    floatZoomGrowProc = 1991,
    /// Float side proc.
    floatSideProc = 1993,
    /// Float side grow proc.
    floatSideGrowProc = 1995,
    /// Float side zoom proc.
    floatSideZoomProc = 1997,
    /// Float side zoom grow proc.
    floatSideZoomGrowProc = 1999
};

/// Window values.
enum {
    /// Window: document def proc res ID.
    kWindowDocumentDefProcResID = 64,
    /// Window: dialog def proc res ID.
    kWindowDialogDefProcResID = 65,
    /// Window: utility def proc res ID.
    kWindowUtilityDefProcResID = 66,
    /// Window: utility side title def proc res ID.
    kWindowUtilitySideTitleDefProcResID = 67,
    /// Window: sheet def proc res ID.
    kWindowSheetDefProcResID = 68,
    /// Window: simple def proc res ID.
    kWindowSimpleDefProcResID = 69,
    /// Window: sheet alert def proc res ID.
    kWindowSheetAlertDefProcResID = 70
};

/// Window values.
enum {
    /// Window: document proc.
    kWindowDocumentProc = 1024,
    /// Window: grow document proc.
    kWindowGrowDocumentProc = 1025,
    /// Window: vert zoom document proc.
    kWindowVertZoomDocumentProc = 1026,
    /// Window: vert zoom grow document proc.
    kWindowVertZoomGrowDocumentProc = 1027,
    /// Window: horiz zoom document proc.
    kWindowHorizZoomDocumentProc = 1028,
    /// Window: horiz zoom grow document proc.
    kWindowHorizZoomGrowDocumentProc = 1029,
    /// Window: full zoom document proc.
    kWindowFullZoomDocumentProc = 1030,
    /// Window: full zoom grow document proc.
    kWindowFullZoomGrowDocumentProc = 1031
};

/// Window values.
enum {
    /// Window: plain dialog proc.
    kWindowPlainDialogProc = 1040,
    /// Window: shadow dialog proc.
    kWindowShadowDialogProc = 1041,
    /// Window: modal dialog proc.
    kWindowModalDialogProc = 1042,
    /// Window: movable modal dialog proc.
    kWindowMovableModalDialogProc = 1043,
    /// Window: alert proc.
    kWindowAlertProc = 1044,
    /// Window: movable alert proc.
    kWindowMovableAlertProc = 1045
};

/// Constants.
enum {
    /// Window movable modal grow proc.
    kWindowMovableModalGrowProc = 1046
};

/// Window float values.
enum {
    /// Window float: proc.
    kWindowFloatProc = 1057,
    /// Window float: grow proc.
    kWindowFloatGrowProc = 1059,
    /// Window float: vert zoom proc.
    kWindowFloatVertZoomProc = 1061,
    /// Window float: vert zoom grow proc.
    kWindowFloatVertZoomGrowProc = 1063,
    /// Window float: horiz zoom proc.
    kWindowFloatHorizZoomProc = 1065,
    /// Window float: horiz zoom grow proc.
    kWindowFloatHorizZoomGrowProc = 1067,
    /// Window float: full zoom proc.
    kWindowFloatFullZoomProc = 1069,
    /// Window float: full zoom grow proc.
    kWindowFloatFullZoomGrowProc = 1071
};

/// Window float side values.
enum {
    /// Window float side: proc.
    kWindowFloatSideProc = 1073,
    /// Window float side: grow proc.
    kWindowFloatSideGrowProc = 1075,
    /// Window float side: vert zoom proc.
    kWindowFloatSideVertZoomProc = 1077,
    /// Window float side: vert zoom grow proc.
    kWindowFloatSideVertZoomGrowProc = 1079,
    /// Window float side: horiz zoom proc.
    kWindowFloatSideHorizZoomProc = 1081,
    /// Window float side: horiz zoom grow proc.
    kWindowFloatSideHorizZoomGrowProc = 1083,
    /// Window float side: full zoom proc.
    kWindowFloatSideFullZoomProc = 1085,
    /// Window float side: full zoom grow proc.
    kWindowFloatSideFullZoomGrowProc = 1087
};

/// Window sheet values.
enum {
    /// Window sheet: proc.
    kWindowSheetProc = 1088,
    /// Window sheet: alert proc.
    kWindowSheetAlertProc = 1120
};

/// Window simple values.
enum {
    /// Window simple: proc.
    kWindowSimpleProc = 1104,
    /// Window simple: frame proc.
    kWindowSimpleFrameProc = 1105
};

/// Constants.
enum {
    /// Window overlay proc.
    kWindowOverlayProc = 1136
};

/// Window values.
enum {
    /// Window: no position.
    kWindowNoPosition = 0x0000,
    /// Window: default position.
    kWindowDefaultPosition = 0x0000,
    /// Window: center main screen.
    kWindowCenterMainScreen = 0x280A,
    /// Window: alert position main screen.
    kWindowAlertPositionMainScreen = 0x300A,
    /// Window: stagger main screen.
    kWindowStaggerMainScreen = 0x380A,
    /// Window: center parent window.
    kWindowCenterParentWindow = 0xA80A,
    /// Window: alert position parent window.
    kWindowAlertPositionParentWindow = 0xB00A,
    /// Window: stagger parent window.
    kWindowStaggerParentWindow = 0xB80A,
    /// Window: center parent window screen.
    kWindowCenterParentWindowScreen = 0x680A,
    /// Window: alert position parent window screen.
    kWindowAlertPositionParentWindowScreen = 0x700A,
    /// Window: stagger parent window screen.
    kWindowStaggerParentWindowScreen = 0x780A
};

/// The window position method type.
typedef UInt32 WindowPositionMethod;

/// Window values.
enum {
    /// Window: center on main screen.
    kWindowCenterOnMainScreen = 1,
    /// Window: center on parent window.
    kWindowCenterOnParentWindow = 2,
    /// Window: center on parent window screen.
    kWindowCenterOnParentWindowScreen = 3,
    /// Window: cascade on main screen.
    kWindowCascadeOnMainScreen = 4,
    /// Window: cascade on parent window.
    kWindowCascadeOnParentWindow = 5,
    /// Window: cascade on parent window screen.
    kWindowCascadeOnParentWindowScreen = 6,
    /// Window: cascade start at parent window screen.
    kWindowCascadeStartAtParentWindowScreen = 10,
    /// Window: alert position on main screen.
    kWindowAlertPositionOnMainScreen = 7,
    /// Window: alert position on parent window.
    kWindowAlertPositionOnParentWindow = 8,
    /// Window: alert position on parent window screen.
    kWindowAlertPositionOnParentWindowScreen = 9
};

/// The window region code type.
typedef UInt16 WindowRegionCode;

/// Window values.
enum {
    /// Window: title bar rgn.
    kWindowTitleBarRgn = 0,
    /// Window: title text rgn.
    kWindowTitleTextRgn = 1,
    /// Window: close box rgn.
    kWindowCloseBoxRgn = 2,
    /// Window: zoom box rgn.
    kWindowZoomBoxRgn = 3,
    /// Window: drag rgn.
    kWindowDragRgn = 5,
    /// Window: grow rgn.
    kWindowGrowRgn = 6,
    /// Window: collapse box rgn.
    kWindowCollapseBoxRgn = 7,
    /// Window: title proxy icon rgn.
    kWindowTitleProxyIconRgn = 8,
    /// Window: structure rgn.
    kWindowStructureRgn = 32,
    /// Window: content rgn.
    kWindowContentRgn = 33,
    /// Window: update rgn.
    kWindowUpdateRgn = 34,
    /// Window: opaque rgn.
    kWindowOpaqueRgn = 35,
    /// Window: global port rgn.
    kWindowGlobalPortRgn = 40,
    /// Window: toolbar button rgn.
    kWindowToolbarButtonRgn = 41
};

/// Constants.
enum {
    /// Dialog kind.
    dialogKind = 2,
    /// User kind.
    userKind = 8,
    /// Dialog window kind.
    kDialogWindowKind = 2,
    /// Application window kind.
    kApplicationWindowKind = 8
};

/// The window part code type.
typedef SInt16 WindowPartCode;

/// In values.
enum {
    /// In: desk.
    inDesk = 0,
    /// In: no window.
    inNoWindow = 0,
    /// In: menu bar.
    inMenuBar = 1,
    /// In: sys window.
    inSysWindow = 2,
    /// In: content.
    inContent = 3,
    /// In: drag.
    inDrag = 4,
    /// In: grow.
    inGrow = 5,
    /// In: go away.
    inGoAway = 6,
    /// In: zoom in.
    inZoomIn = 7,
    /// In: zoom out.
    inZoomOut = 8,
    /// In: collapse box.
    inCollapseBox = 11,
    /// In: proxy icon.
    inProxyIcon = 12,
    /// In: toolbar button.
    inToolbarButton = 13,
    /// In: structure.
    inStructure = 15
};

/// The window def part code type.
typedef SInt16 WindowDefPartCode;

/// W values.
enum {
    /// W: no hit.
    wNoHit = 0,
    /// W: in content.
    wInContent = 1,
    /// W: in drag.
    wInDrag = 2,
    /// W: in grow.
    wInGrow = 3,
    /// W: in go away.
    wInGoAway = 4,
    /// W: in zoom in.
    wInZoomIn = 5,
    /// W: in zoom out.
    wInZoomOut = 6,
    /// W: in collapse box.
    wInCollapseBox = 9,
    /// W: in proxy icon.
    wInProxyIcon = 10,
    /// W: in toolbar button.
    wInToolbarButton = 11,
    /// W: in structure.
    wInStructure = 13
};

/// Window values.
enum {
    /// Window: can grow.
    kWindowCanGrow = (1 << 0),
    /// Window: can zoom.
    kWindowCanZoom = (1 << 1),
    /// Window: can collapse.
    kWindowCanCollapse = (1 << 2),
    /// Window: is modal.
    kWindowIsModal = (1 << 3),
    /// Window: can get window region.
    kWindowCanGetWindowRegion = (1 << 4),
    /// Window: is alert.
    kWindowIsAlert = (1 << 5),
    /// Window: has title bar.
    kWindowHasTitleBar = (1 << 6),
    /// Window: supports drag hilite.
    kWindowSupportsDragHilite = (1 << 7),
    /// Window: supports modified bit.
    kWindowSupportsModifiedBit = (1 << 8),
    /// Window: can draw in current port.
    kWindowCanDrawInCurrentPort = (1 << 9),
    /// Window: can setup proxy drag image.
    kWindowCanSetupProxyDragImage = (1 << 10),
    /// Window: can measure title.
    kWindowCanMeasureTitle = (1 << 11),
    /// Window: wants dispose at process death.
    kWindowWantsDisposeAtProcessDeath = (1 << 12),
    /// Window: supports get grow image region.
    kWindowSupportsGetGrowImageRegion = (1 << 13),
    /// Window: is opaque.
    kWindowIsOpaque = (1 << 14),
    /// Window: def supports color graf port.
    kWindowDefSupportsColorGrafPort = 0x40000002
};

/// Constants.
enum {
    /// Mouse up out of slop.
    kMouseUpOutOfSlop = -2147450880
};

/// First window of class.
#define kFirstWindowOfClass ((WindowRef) (-1))

/// Last window of class.
#define kLastWindowOfClass ((WindowRef) 0)

/// The layout of a w state data.
struct WStateData {
    /// User state.
    Rect userState;
    /// Std state.
    Rect stdState;
};

/// The w state data record.
typedef struct WStateData WStateData;

/// A pointer to a w state data.
typedef WStateData *WStateDataPtr;

/// The w state data handle type.
typedef WStateDataPtr *WStateDataHandle;

/// A universal procedure pointer to a window def callback.
typedef void *WindowDefUPP;

/// Window def values.
enum {
    /// Window def: proc ptr.
    kWindowDefProcPtr = 0,
    /// Window def: object class.
    kWindowDefObjectClass = 1,
    /// Window def: proc ID.
    kWindowDefProcID = 2,
    /// Window def: HI view.
    kWindowDefHIView = 3
};

/// The window def type type.
typedef UInt32 WindowDefType;

/// The layout of a window def spec.
struct WindowDefSpec {
    /// Def type.
    WindowDefType defType;
    union {
        /// Def proc.
        WindowDefUPP defProc;
        /// Class ref.
        void *classRef;
        /// Proc ID.
        short procID;
        /// Root view.
        void *rootView;
    /// U.
    } u;
};

/// The window def spec record.
typedef struct WindowDefSpec WindowDefSpec;

/// A pointer to a window def spec.
typedef WindowDefSpec *WindowDefSpecPtr;

/// HI window backing location values.
enum {
    /// HI window backing location: default.
    kHIWindowBackingLocationDefault = 0,
    /// HI window backing location: video memory.
    kHIWindowBackingLocationVideoMemory = 1,
    /// HI window backing location: main memory.
    kHIWindowBackingLocationMainMemory = 2
};

/// The HI window backing location type.
typedef UInt32 HIWindowBackingLocation;

/// HI window sharing values.
enum {
    /// HI window sharing: none.
    kHIWindowSharingNone = 0,
    /// HI window sharing: read only.
    kHIWindowSharingReadOnly = 1,
    /// HI window sharing: read write.
    kHIWindowSharingReadWrite = 2
};

/// The HI window sharing type type.
typedef UInt32 HIWindowSharingType;

/// The window modality type.
typedef UInt32 WindowModality;

/// Window modality values.
enum {
    /// Window modality: none.
    kWindowModalityNone = 0,
    /// Window modality: system modal.
    kWindowModalitySystemModal = 1,
    /// Window modality: app modal.
    kWindowModalityAppModal = 2,
    /// Window modality: window modal.
    kWindowModalityWindowModal = 3
};

/// The opaque struct behind a window group ref reference.
struct OpaqueWindowGroupRef;

/// An opaque reference to a window group.
typedef struct OpaqueWindowGroupRef *WindowGroupRef;

/// First window of group.
#define kFirstWindowOfGroup ((WindowRef) (-1))

/// Last window of group.
#define kLastWindowOfGroup ((WindowRef) NULL)

/// First window group.
#define kFirstWindowGroup ((WindowGroupRef) (-1))

/// Last window group.
#define kLastWindowGroup ((WindowGroupRef) NULL)

/// The window group attributes type.
typedef UInt32 WindowGroupAttributes;

/// Window group attr values.
enum {
    /// Window group attr: select as layer.
    kWindowGroupAttrSelectAsLayer = 1 << 0,
    /// Window group attr: move together.
    kWindowGroupAttrMoveTogether = 1 << 1,
    /// Window group attr: layer together.
    kWindowGroupAttrLayerTogether = 1 << 2,
    /// Window group attr: shared activation.
    kWindowGroupAttrSharedActivation = 1 << 3,
    /// Window group attr: hide on collapse.
    kWindowGroupAttrHideOnCollapse = 1 << 4,
    /// Window group attr: fixed level.
    kWindowGroupAttrFixedLevel = 1 << 5
};

/// The window activation scope type.
typedef UInt32 WindowActivationScope;

/// Window activation scope values.
enum {
    /// Window activation scope: none.
    kWindowActivationScopeNone = 0,
    /// Window activation scope: independent.
    kWindowActivationScopeIndependent = 1,
    /// Window activation scope: all.
    kWindowActivationScopeAll = 2
};

/// Constants.
enum {
    /// Next window group.
    kNextWindowGroup = 1,
    /// Previous window group.
    kPreviousWindowGroup = 0
};

/// The window group content options type.
typedef UInt32 WindowGroupContentOptions;

/// Window group contents values.
enum {
    /// Window group contents: return windows.
    kWindowGroupContentsReturnWindows = 1 << 0,
    /// Window group contents: recurse.
    kWindowGroupContentsRecurse = 1 << 1,
    /// Window group contents: visible.
    kWindowGroupContentsVisible = 1 << 2
};

/// Window group level values.
enum {
    /// Window group level: active.
    kWindowGroupLevelActive = 1,
    /// Window group level: inactive.
    kWindowGroupLevelInactive = 2,
    /// Window group level: promoted.
    kWindowGroupLevelPromoted = 3
};

/// User focus auto.
#define kUserFocusAuto ((WindowRef) (-1))

/// HI window depth values.
enum {
    /// HI window depth: invalid.
    kHIWindowDepthInvalid = 0,
    /// HI window depth: 32 bit.
    kHIWindowDepth32Bit = 1,
    /// HI window depth: 64 bit.
    kHIWindowDepth64Bit = 2,
    /// HI window depth: float.
    kHIWindowDepthFloat = 3
};

/// The HI window depth type.
typedef UInt32 HIWindowDepth;

/// The scroll window options type.
typedef UInt32 ScrollWindowOptions;

/// Scroll window values.
enum {
    /// Scroll window: no options.
    kScrollWindowNoOptions = 0,
    /// Scroll window: invalidate.
    kScrollWindowInvalidate = (1 << 0),
    /// Scroll window: erase to port background.
    kScrollWindowEraseToPortBackground = (1 << 1)
};

/// Constants.
enum {
    /// HI window ignore obscuring windows.
    kHIWindowIgnoreObscuringWindows = 1 << 0
};

/// Constants.
enum {
    /// Window menu include rotate.
    kWindowMenuIncludeRotate = 1 << 0
};

/// HI window menu values.
enum {
    /// HI window menu: creator.
    kHIWindowMenuCreator = 'wind',
    /// HI window menu: window tag.
    kHIWindowMenuWindowTag = 'wind'
};

/// The window transition effect type.
typedef UInt32 WindowTransitionEffect;

/// Window values.
enum {
    /// Window: zoom transition effect.
    kWindowZoomTransitionEffect = 1,
    /// Window: sheet transition effect.
    kWindowSheetTransitionEffect = 2,
    /// Window: slide transition effect.
    kWindowSlideTransitionEffect = 3,
    /// Window: fade transition effect.
    kWindowFadeTransitionEffect = 4,
    /// Window: genie transition effect.
    kWindowGenieTransitionEffect = 5
};

/// The window transition action type.
typedef UInt32 WindowTransitionAction;

/// Window values.
enum {
    /// Window: show transition action.
    kWindowShowTransitionAction = 1,
    /// Window: hide transition action.
    kWindowHideTransitionAction = 2,
    /// Window: move transition action.
    kWindowMoveTransitionAction = 3,
    /// Window: resize transition action.
    kWindowResizeTransitionAction = 4
};

/// The layout of a transition window options.
struct TransitionWindowOptions {
    /// Version.
    UInt32 version;
    /// Duration.
    EventTime duration;
    /// Window.
    WindowRef window;
    /// User data.
    void *userData;
};

/// The transition window options record.
typedef struct TransitionWindowOptions TransitionWindowOptions;

/// The window constrain options type.
typedef UInt32 WindowConstrainOptions;

/// Window constrain values.
enum {
    /// Window constrain: may resize.
    kWindowConstrainMayResize = (1 << 0),
    /// Window constrain: move regardless of fit.
    kWindowConstrainMoveRegardlessOfFit = (1 << 1),
    /// Window constrain: allow partial.
    kWindowConstrainAllowPartial = (1 << 2),
    /// Window constrain: calc only.
    kWindowConstrainCalcOnly = (1 << 3),
    /// Window constrain: use transition window.
    kWindowConstrainUseTransitionWindow = (1 << 4),
    /// Window constrain: move minimum.
    kWindowConstrainMoveMinimum = (1 << 6),
    /// Window constrain: use specified bounds.
    kWindowConstrainUseSpecifiedBounds = (1 << 8),
    /// Window constrain: standard options.
    kWindowConstrainStandardOptions = kWindowConstrainMoveRegardlessOfFit
};

/// The window latent visibility type.
typedef UInt32 WindowLatentVisibility;

/// Window latent visible values.
enum {
    /// Window latent visible: floater.
    kWindowLatentVisibleFloater = 1 << 0,
    /// Window latent visible: suspend.
    kWindowLatentVisibleSuspend = 1 << 1,
    /// Window latent visible: full screen.
    kWindowLatentVisibleFullScreen = 1 << 2,
    /// Window latent visible: app hidden.
    kWindowLatentVisibleAppHidden = 1 << 3,
    /// Window latent visible: collapsed owner.
    kWindowLatentVisibleCollapsedOwner = 1 << 4,
    /// Window latent visible: collapsed group.
    kWindowLatentVisibleCollapsedGroup = 1 << 5
};

/// HI window values.
enum {
    /// HI window: behavior transient.
    kHIWindowBehaviorTransient = 1 << 0,
    /// HI window: behavior stationary.
    kHIWindowBehaviorStationary = 1 << 1,
    /// HI window: can join all spaces.
    kHIWindowCanJoinAllSpaces = 1 << 8,
    /// HI window: move to active space.
    kHIWindowMoveToActiveSpace = 1 << 9,
    /// HI window: expose hidden.
    kHIWindowExposeHidden = kHIWindowBehaviorTransient,
    /// HI window: visible in all spaces.
    kHIWindowVisibleInAllSpaces = kHIWindowCanJoinAllSpaces
};

/// The HI window availability type.
typedef OptionBits HIWindowAvailability;

/// Window edge values.
enum {
    /// Window edge: default.
    kWindowEdgeDefault = 0,
    /// Window edge: top.
    kWindowEdgeTop = 1 << 0,
    /// Window edge: left.
    kWindowEdgeLeft = 1 << 1,
    /// Window edge: bottom.
    kWindowEdgeBottom = 1 << 2,
    /// Window edge: right.
    kWindowEdgeRight = 1 << 3
};

/// Window drawer values.
enum {
    /// Window drawer: opening.
    kWindowDrawerOpening = 1,
    /// Window drawer: open.
    kWindowDrawerOpen = 2,
    /// Window drawer: closing.
    kWindowDrawerClosing = 3,
    /// Window drawer: closed.
    kWindowDrawerClosed = 4
};

/// The window drawer state type.
typedef UInt32 WindowDrawerState;

/// Window offset unchanged.
#define kWindowOffsetUnchanged ((float) (-1.0))

/// Constants.
enum {
    /// HI toolbar view draw background tag.
    kHIToolbarViewDrawBackgroundTag = 'back'
};

/// The HI window scale mode type.
typedef UInt32 HIWindowScaleMode;

/// HI window scale mode values.
enum {
    /// HI window scale mode: unscaled.
    kHIWindowScaleModeUnscaled = 0,
    /// HI window scale mode: magnified.
    kHIWindowScaleModeMagnified = 1,
    /// HI window scale mode: framework scaled.
    kHIWindowScaleModeFrameworkScaled = 2
};

/// The layout of an HI content border metrics.
struct HIContentBorderMetrics {
    /// Top.
    CGFloat top;
    /// Left.
    CGFloat left;
    /// Bottom.
    CGFloat bottom;
    /// Right.
    CGFloat right;
};

/// The HI content border metrics record.
typedef struct HIContentBorderMetrics HIContentBorderMetrics;

/// Constants.
enum {
    /// Window property persistent.
    kWindowPropertyPersistent = 0x00000001
};

/// Window msg values.
enum {
    /// Window msg: draw.
    kWindowMsgDraw = 0,
    /// Window msg: hit test.
    kWindowMsgHitTest = 1,
    /// Window msg: calculate shape.
    kWindowMsgCalculateShape = 2,
    /// Window msg: initialize.
    kWindowMsgInitialize = 3,
    /// Window msg: clean up.
    kWindowMsgCleanUp = 4,
    /// Window msg: draw grow outline.
    kWindowMsgDrawGrowOutline = 5,
    /// Window msg: draw grow box.
    kWindowMsgDrawGrowBox = 6
};

/// Window msg get values.
enum {
    /// Window msg get: features.
    kWindowMsgGetFeatures = 7,
    /// Window msg get: region.
    kWindowMsgGetRegion = 8
};

/// Window msg values.
enum {
    /// Window msg: drag hilite.
    kWindowMsgDragHilite = 9,
    /// Window msg: modified.
    kWindowMsgModified = 10,
    /// Window msg: draw in current port.
    kWindowMsgDrawInCurrentPort = 11,
    /// Window msg: setup proxy drag image.
    kWindowMsgSetupProxyDragImage = 12,
    /// Window msg: state changed.
    kWindowMsgStateChanged = 13,
    /// Window msg: measure title.
    kWindowMsgMeasureTitle = 14
};

/// Constants.
enum {
    /// Window msg get grow image region.
    kWindowMsgGetGrowImageRegion = 19
};

/// W values.
enum {
    /// W: draw.
    wDraw = kWindowMsgDraw,
    /// W: hit.
    wHit = kWindowMsgHitTest,
    /// W: calc rgns.
    wCalcRgns = kWindowMsgCalculateShape,
    /// W: new.
    wNew = kWindowMsgInitialize,
    /// W: dispose.
    wDispose = kWindowMsgCleanUp,
    /// W: grow.
    wGrow = kWindowMsgDrawGrowOutline,
    /// W: draw g icon.
    wDrawGIcon = kWindowMsgDrawGrowBox
};

/// Constants.
enum {
    /// Window state title changed.
    kWindowStateTitleChanged = (1 << 0)
};

/// The layout of a setup window proxy drag image rec.
struct SetupWindowProxyDragImageRec {
    /// Image g world.
    GWorldPtr imageGWorld;
    /// Image rgn.
    RgnHandle imageRgn;
    /// Outline rgn.
    RgnHandle outlineRgn;
};

/// The setup window proxy drag image rec record.
typedef struct SetupWindowProxyDragImageRec SetupWindowProxyDragImageRec;

/// The layout of a measure window title rec.
struct MeasureWindowTitleRec {
    /// Full title width.
    SInt16 fullTitleWidth;
    /// Title text width.
    SInt16 titleTextWidth;
    /// Is unicode title.
    Boolean isUnicodeTitle;
    /// Unused.
    Boolean unused;
};

/// The measure window title rec record.
typedef struct MeasureWindowTitleRec MeasureWindowTitleRec;

/// A pointer to a measure window title rec.
typedef MeasureWindowTitleRec *MeasureWindowTitleRecPtr;

/// The layout of a get grow image region rec.
struct GetGrowImageRegionRec {
    /// Grow rect.
    Rect growRect;
    /// Grow image region.
    RgnHandle growImageRegion;
};

/// The get grow image region rec record.
typedef struct GetGrowImageRegionRec GetGrowImageRegionRec;

/// The layout of a get window region rec.
struct GetWindowRegionRec {
    /// Win rgn.
    RgnHandle winRgn;
    /// Region code.
    WindowRegionCode regionCode;
};

/// The get window region rec record.
typedef struct GetWindowRegionRec GetWindowRegionRec;

/// A pointer to a get window region.
typedef GetWindowRegionRec *GetWindowRegionPtr;

/// A pointer to a get window region rec.
typedef GetWindowRegionRec *GetWindowRegionRecPtr;

/// Constants.
enum {
    /// Desk pat ID.
    deskPatID = 16
};

/// W values.
enum {
    /// W: content color.
    wContentColor = 0,
    /// W: frame color.
    wFrameColor = 1,
    /// W: text color.
    wTextColor = 2,
    /// W: hilite color.
    wHiliteColor = 3,
    /// W: title bar color.
    wTitleBarColor = 4
};

/// The layout of a win c tab.
struct WinCTab {
    /// W c seed.
    long wCSeed;
    /// W c reserved.
    short wCReserved;
    /// Ct size.
    short ctSize;
    /// Ct table.
    ColorSpec ctTable[5];
};

/// The win c tab record.
typedef struct WinCTab WinCTab;

/// A pointer to a WC tab.
typedef WinCTab *WCTabPtr;

/// The WC tab handle type.
typedef WCTabPtr *WCTabHandle;

/// Window definition version values.
enum {
    /// Window definition version: one.
    kWindowDefinitionVersionOne = 1,
    /// Window definition version: two.
    kWindowDefinitionVersionTwo = 2
};

/// Constants.
enum {
    /// Window is collapsed state.
    kWindowIsCollapsedState = (1 << 0L)
};

/// The layout of a basic window description.
struct BasicWindowDescription {
    /// Description size.
    UInt32 descriptionSize;
    /// Window content rect.
    Rect windowContentRect;
    /// Window zoom rect.
    Rect windowZoomRect;
    /// Window ref con.
    URefCon windowRefCon;
    /// Window state flags.
    UInt32 windowStateFlags;
    /// Window position method.
    WindowPositionMethod windowPositionMethod;
    /// Window definition version.
    UInt32 windowDefinitionVersion;
    union {
        struct {
            /// Window def proc.
            SInt16 windowDefProc;
            /// Window has close box.
            Boolean windowHasCloseBox;
        /// Version one.
        } versionOne;
        struct {
            /// Window class.
            WindowClass windowClass;
            /// Window attributes.
            WindowAttributes windowAttributes;
        /// Version two.
        } versionTwo;
    /// Window definition.
    } windowDefinition;
};

/// The basic window description record.
typedef struct BasicWindowDescription BasicWindowDescription;

/// Stored values.
enum {
    /// Stored: window system tag.
    kStoredWindowSystemTag = 'appl',
    /// Stored: basic window description ID.
    kStoredBasicWindowDescriptionID = 'sbas',
    /// Stored: window pascal title ID.
    kStoredWindowPascalTitleID = 's255',
    /// Stored: window title CF string ID.
    kStoredWindowTitleCFStringID = 'cfst'
};

/// The callback signature for desk hook.
typedef void (*DeskHookProcPtr)(Boolean mouseClick, EventRecord *theEvent);

/// The callback signature for window paint.
typedef OSStatus (*WindowPaintProcPtr)(GDHandle device, GrafPtr qdContext, WindowRef window, RgnHandle inClientPaintRgn, RgnHandle outSystemPaintRgn, void *refCon);

/// A universal procedure pointer to a desk hook callback.
typedef DeskHookProcPtr DeskHookUPP;

/// A universal procedure pointer to a window paint callback.
typedef WindowPaintProcPtr WindowPaintUPP;

/// Wraps a procedure as a window paint UPP.
extern WindowPaintUPP NewWindowPaintUPP(WindowPaintProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a window paint UPP.
extern void DisposeWindowPaintUPP(WindowPaintUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a window paint UPP wraps.
extern OSStatus InvokeWindowPaintUPP(GDHandle device, GrafPtr qdContext, WindowRef window, RgnHandle inClientPaintRgn, RgnHandle outSystemPaintRgn, void *refCon, WindowPaintUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the window paint UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline WindowPaintUPP NewWindowPaintUPP(WindowPaintProcPtr userRoutine) { return userRoutine; }
    inline void DisposeWindowPaintUPP(WindowPaintUPP) { }
    inline OSStatus InvokeWindowPaintUPP(GDHandle device, GrafPtr qdContext, WindowRef window, RgnHandle inClientPaintRgn, RgnHandle outSystemPaintRgn, void *refCon, WindowPaintUPP userUPP) { return (*userUPP)(device, qdContext, window, inClientPaintRgn, outSystemPaintRgn, refCon); }
#else
    #define NewWindowPaintUPP(userRoutine) ((WindowPaintUPP)userRoutine)
    #define DisposeWindowPaintUPP(userUPP)
    #define InvokeWindowPaintUPP(device, qdContext, window, inClientPaintRgn, outSystemPaintRgn, refCon, userUPP) (*userUPP)(device, qdContext, window, inClientPaintRgn, outSystemPaintRgn, refCon)
#endif

/// Constants.
enum {
    /// Window paint proc options none.
    kWindowPaintProcOptionsNone = 0
};

/// The window paint proc options type.
typedef OptionBits WindowPaintProcOptions;

/// Window group attr values.
enum {
    /// Window group attr: selectable.
    kWindowGroupAttrSelectable = kWindowGroupAttrSelectAsLayer,
    /// Window group attr: position fixed.
    kWindowGroupAttrPositionFixed = kWindowGroupAttrMoveTogether,
    /// Window group attr: z order fixed.
    kWindowGroupAttrZOrderFixed = kWindowGroupAttrLayerTogether
};

#if !__LP64__

// The Window Manager of the 32-bit Toolbox.

/// Makes a window the active one of its scope, or takes the activation away from it.
extern OSStatus ActivateWindow(WindowRef inWindow, Boolean inActivate);

/// Answers the active document window, or NULL when none is active.
extern WindowRef ActiveNonFloatingWindow(void);

/// Starts drawing what a window needs drawn: the port shows only that part, which counts as drawn.
extern void BeginUpdate(WindowRef window);

/// Moves a window in front of the others of its layer, without activating it.
extern void BringToFront(WindowRef window);

/// Gives a window some attributes and takes others away.
extern OSStatus ChangeWindowAttributes(WindowRef window, WindowAttributes setTheseAttributes, WindowAttributes clearTheseAttributes);

/// Sets some attributes of a window property and clears others.
extern OSStatus ChangeWindowPropertyAttributes(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear);

/// Collapses, or expands, every shown window that can collapse.
extern OSStatus CollapseAllWindows(Boolean collapse);

/// Collapses a window to its title bar, or expands it again.
extern OSStatus CollapseWindow(WindowRef window, Boolean collapse);

/// Answers the alternate title, retained for the caller, or NULL when it has none.
extern OSStatus CopyWindowAlternateTitle(WindowRef inWindow, CFStringRef *outTitle);

/// Answers a new string holding a window's title.
extern OSStatus CopyWindowTitleAsCFString(WindowRef inWindow, CFStringRef *outString);

/// Makes a hidden window of a class, with attributes, its content at the given global bounds.
extern OSStatus CreateNewWindow(WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow);

/// Hides a window and gives up the caller's reference to it; it leaves the list when the last one goes.
extern void DisposeWindow(WindowRef window);

/// Ends the drawing BeginUpdate started, giving the port its whole content again.
extern void EndUpdate(WindowRef window);

/// Answers the part of the screen a global point is in, and the window there.
extern WindowPartCode FindWindow(Point thePoint, WindowRef *window);

/// Answers the frontmost shown document window.
extern WindowRef FrontNonFloatingWindow(void);

/// Answers the frontmost shown window that can be worked in.
extern WindowRef FrontWindow(void);

/// Answers the frontmost window of a class, or of any class, shown or not as asked.
extern WindowRef GetFrontWindowOfClass(WindowClass inWindowClass, Boolean mustBeVisible);

/// Answers the window behind another in the list, shown or not.
extern WindowRef GetNextWindow(WindowRef window);

/// Answers the next window behind another of a class, or of any class.
extern WindowRef GetNextWindowOfClass(WindowRef inWindow, WindowClass inWindowClass, Boolean mustBeVisible);

/// Answers the window in front of another in the list.
extern WindowRef GetPreviousWindow(WindowRef inWindow);

/// Answers the value a program keeps with a window.
extern SRefCon GetWRefCon(WindowRef window);

/// Copies a window's title as a Pascal string.
extern void GetWTitle(WindowRef window, Str255 title);

/// Answers the variant of the definition a classic window was made with.
extern short GetWVariant(WindowRef window);

/// Answers which windows a window's activation competes with.
extern OSStatus GetWindowActivationScope(WindowRef inWindow, WindowActivationScope *outScope);

/// Answers a window's attributes.
extern OSStatus GetWindowAttributes(WindowRef window, WindowAttributes *outAttributes);

/// Answers the global bounds of a window's structure, content or port.
extern OSStatus GetWindowBounds(WindowRef window, WindowRegionCode regionCode, Rect *globalBounds);

/// Answers the control that Escape and Command-period press in a window.
extern OSStatus GetWindowCancelButton(WindowRef inWindow, ControlRef *outControl);

/// Answers a window's class.
extern OSStatus GetWindowClass(WindowRef window, WindowClass *outClass);

/// Answers the control that Return presses in a window.
extern OSStatus GetWindowDefaultButton(WindowRef inWindow, ControlRef *outControl);

/// Answers what a window's frame can do.
extern OSStatus GetWindowFeatures(WindowRef window, UInt32 *outFeatures);

/// Answers the window whose port this is, or NULL.
extern WindowRef GetWindowFromPort(CGrafPtr port);

/// Answers the number a program gave a window's use.
extern short GetWindowKind(WindowRef window);

/// Answers the frontmost window of the list, shown or not.
extern WindowRef GetWindowList(void);

/// Answers the port a window's content is drawn through.
extern CGrafPtr GetWindowPort(WindowRef window);

/// Copies the rectangle of a window's port, in its own coordinates, and answers the pointer given.
extern Rect *GetWindowPortBounds(WindowRef window, Rect *bounds);

/// Copies a window property's data into a buffer and answers how much was copied.
extern OSStatus GetWindowProperty(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer);

/// Answers the attributes of a window property.
extern OSStatus GetWindowPropertyAttributes(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits *attributes);

/// Answers the size of a window property's data.
extern OSStatus GetWindowPropertySize(WindowRef window, PropertyCreator creator, PropertyTag tag, ByteCount *size);

/// Answers the number of references to a window.
extern ItemCount GetWindowRetainCount(WindowRef inWindow);

/// Copies the bounds a window zooms out to, and answers the pointer given.
extern Rect *GetWindowStandardState(WindowRef window, Rect *rect);

/// Copies the bounds a window zooms back in to, and answers the pointer given.
extern Rect *GetWindowUserState(WindowRef window, Rect *rect);

/// Gives a window the attributes of one zero-terminated list of attribute numbers and takes those of another away.
extern OSStatus HIWindowChangeAttributes(WindowRef inWindow, const int *inAttrToSet, const int *inAttrToClear);

/// Shows what has been drawn in a window's buffer.
extern OSStatus HIWindowFlush(WindowRef inWindow);

/// Answers whether a window has the attribute of a number.
extern Boolean HIWindowTestAttribute(WindowRef inWindow, int inAttr);

/// Hides a window.
extern void HideWindow(WindowRef window);

/// Draws a window's frame as highlighted or not.
extern void HiliteWindow(WindowRef window, Boolean fHilite);

/// Adds a rectangle of a window's port to what it needs drawn.
extern OSStatus InvalWindowRect(WindowRef window, const Rect *bounds);

/// Answers whether a number is one of the window classes.
extern Boolean IsValidWindowClass(WindowClass inClass);

/// Answers whether a pointer is one of the program's windows.
extern Boolean IsValidWindowPtr(WindowRef possibleWindow);

/// Answers whether a window is active.
extern Boolean IsWindowActive(WindowRef inWindow);

/// Answers whether a window can collapse.
extern Boolean IsWindowCollapsable(WindowRef window);

/// Answers whether a window is collapsed to its title bar.
extern Boolean IsWindowCollapsed(WindowRef window);

/// Answers whether a window's frame is drawn as highlighted.
extern Boolean IsWindowHilited(WindowRef window);

/// Answers whether a window is zoomed out, and copies the bounds it zooms out to.
extern Boolean IsWindowInStandardState(WindowRef inWindow, const Point *inIdealSize, Rect *outIdealStandardState);

/// Answers whether a window would be shown, with the reasons it is hidden.
extern Boolean IsWindowLatentVisible(WindowRef inWindow, WindowLatentVisibility *outLatentVisible);

/// Answers whether a window's document has unsaved changes.
extern Boolean IsWindowModified(WindowRef window);

/// Answers whether any of a window needs drawing.
extern Boolean IsWindowUpdatePending(WindowRef window);

/// Answers whether a window is shown.
extern Boolean IsWindowVisible(WindowRef window);

/// Moves a window's content to a global point, and brings it to the front if asked.
extern void MoveWindow(WindowRef window, short hGlobal, short vGlobal, Boolean front);

/// Moves a window's structure to a global point.
extern OSStatus MoveWindowStructure(WindowRef window, short hGlobal, short vGlobal);

/// Makes a window of a classic definition, shown or not, in front of or behind another.
extern WindowRef NewCWindow(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon);

/// Makes a window of a classic definition, as NewCWindow does.
extern WindowRef NewWindow(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short theProc, WindowRef behind, Boolean goAwayFlag, SRefCon refCon);

/// Gives up a reference to a window.
extern OSStatus ReleaseWindow(WindowRef inWindow);

/// Removes a window property.
extern OSStatus RemoveWindowProperty(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag);

/// Moves a window to a place on the screen or by its parent: centered, cascaded or where alerts go.
extern OSStatus RepositionWindow(WindowRef window, WindowRef parentWindow, WindowPositionMethod method);

/// Takes a reference to a window.
extern OSStatus RetainWindow(WindowRef inWindow);

/// Brings a window to the front of its layer and activates it.
extern void SelectWindow(WindowRef window);

/// Moves a window behind another, or behind all for NULL.
extern void SendBehind(WindowRef window, WindowRef behindWindow);

/// Makes a window's port the current port.
extern void SetPortWindowPort(WindowRef window);

/// Sets the value a program keeps with a window.
extern void SetWRefCon(WindowRef window, SRefCon data);

/// Sets a window's title from a Pascal string.
extern void SetWTitle(WindowRef window, ConstStr255Param title);

/// Sets the title the window list shows, retaining it.
extern OSStatus SetWindowAlternateTitle(WindowRef inWindow, CFStringRef inTitle);

/// Sets the global bounds of a window's structure or content.
extern OSStatus SetWindowBounds(WindowRef window, WindowRegionCode regionCode, const Rect *globalBounds);

/// Sets the control that Escape and Command-period press in a window.
extern OSStatus SetWindowCancelButton(WindowRef inWindow, ControlRef inControl);

/// Sets the control that Return presses in a window.
extern OSStatus SetWindowDefaultButton(WindowRef inWindow, ControlRef inControl);

/// Sets the number a program gives a window's use.
extern void SetWindowKind(WindowRef window, short kind);

/// Marks a window's document as having unsaved changes or not.
extern OSStatus SetWindowModified(WindowRef window, Boolean modified);

/// Keeps a copy of data with a window under a creator and a tag.
extern OSStatus SetWindowProperty(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount propertySize, const void *propertyBuffer);

/// Sets the bounds a window zooms out to.
extern void SetWindowStandardState(WindowRef window, const Rect *rect);

/// Sets a window's title from a string.
extern OSStatus SetWindowTitleWithCFString(WindowRef inWindow, CFStringRef inString);

/// Sets the bounds a window zooms back in to.
extern void SetWindowUserState(WindowRef window, const Rect *rect);

/// Shows or hides a window without changing its order or activation.
extern void ShowHide(WindowRef window, Boolean showFlag);

/// Shows a window.
extern void ShowWindow(WindowRef window);

/// Sizes a window's content, its top left staying put; it needs drawing again if asked.
extern void SizeWindow(WindowRef window, short w, short h, Boolean fUpdate);

/// Takes a rectangle of a window's port out of what it needs drawn.
extern OSStatus ValidWindowRect(WindowRef window, const Rect *bounds);

/// Zooms a window out to its standard state or in to its user state, as the part says.
extern void ZoomWindow(WindowRef window, WindowPartCode partCode, Boolean front);

#endif /* !__LP64__ */

#if !__LP64__

// Window groups, tracking the mouse in a window's frame, and window
// regions, of the 32-bit Toolbox.

/// Gives a window group some attributes and takes others away.
extern OSStatus ChangeWindowGroupAttributes(WindowGroupRef inGroup, WindowGroupAttributes setTheseAttributes, WindowGroupAttributes clearTheseAttributes);

/// Answers the name of a window group, retained for the caller, or NULL when it has none.
extern OSStatus CopyWindowGroupName(WindowGroupRef inGroup, CFStringRef *outName);

/// Answers how many windows, or groups, a window group holds.
extern ItemCount CountWindowGroupContents(WindowGroupRef inGroup, WindowGroupContentOptions inOptions);

/// Makes a window group in the root group, in front of the others, at the normal level.
extern OSStatus CreateWindowGroup(WindowGroupAttributes inAttributes, WindowGroupRef *outGroup);

/// Moves a window as far as the mouse moves until its button comes up within the bounds, and selects it unless Command is held.
extern void DragWindow(WindowRef window, Point startPt, const Rect *boundsRect);

/// Answers the desktop region: the screens without the menu bar, in global coordinates. The Window Manager owns it.
extern RgnHandle GetGrayRgn(void);

/// Answers the window at an index, counted from 1, of a window group's windows, or of all of them for NULL.
extern OSStatus GetIndexedWindow(WindowGroupRef inGroup, ItemCount inIndex, WindowGroupContentOptions inOptions, WindowRef *outWindow);

/// Answers the opacity of a window, from 0 to 1.
extern OSStatus GetWindowAlpha(WindowRef inWindow, CGFloat *outAlpha);

/// Answers the window group a window is in.
extern WindowGroupRef GetWindowGroup(WindowRef inWindow);

/// Answers the attributes of a window group.
extern OSStatus GetWindowGroupAttributes(WindowGroupRef inGroup, WindowGroupAttributes *outAttributes);

/// Copies the windows, or groups, a window group holds, up to a count, and answers how many were copied.
extern OSStatus GetWindowGroupContents(WindowGroupRef inGroup, WindowGroupContentOptions inOptions, ItemCount inAllowedItems, ItemCount *outNumItems, void **outItems);

/// Answers the window level of a window group.
extern OSStatus GetWindowGroupLevel(WindowGroupRef inGroup, SInt32 *outLevel);

/// Answers the window level a window group has while the application is active, inactive or promoted.
extern OSStatus GetWindowGroupLevelOfType(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel *outLevel);

/// Answers the window group of a window class's windows, or the root group for all classes.
extern WindowGroupRef GetWindowGroupOfClass(WindowClass windowClass);

/// Answers the window that owns a window group, or NULL.
extern WindowRef GetWindowGroupOwner(WindowGroupRef inGroup);

/// Answers the window group a group is in, or NULL for the root.
extern WindowGroupRef GetWindowGroupParent(WindowGroupRef inGroup);

/// Answers the number of references to a window group.
extern ItemCount GetWindowGroupRetainCount(WindowGroupRef inGroup);

/// Answers the window group behind, or in front of, another in their parent.
extern WindowGroupRef GetWindowGroupSibling(WindowGroupRef inGroup, Boolean inNextGroup);

/// Answers the index, counted from 1, of a window among a window group's windows.
extern OSStatus GetWindowIndex(WindowRef inWindow, WindowGroupRef inStartGroup, WindowGroupContentOptions inOptions, ItemCount *outIndex);

/// Copies a region of a window, in global coordinates, into the caller's region.
extern OSStatus GetWindowRegion(WindowRef window, WindowRegionCode inRegionCode, RgnHandle ioWinRgn);

/// Answers the smallest and largest content sizes the user may give a window.
extern OSStatus GetWindowResizeLimits(WindowRef inWindow, HISize *outMinLimits, HISize *outMaxLimits);

/// Follows the mouse dragging a window's grow box, and answers the size it ends at, the height in the high word and the width in the low, or 0 for no change.
extern long GrowWindow(WindowRef window, Point startPt, const Rect *bBox);

/// Answers the bounds of a region of a window in a coordinate space.
extern OSStatus HIWindowGetBounds(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIRect *outBounds);

/// Answers whether a window is zoomed out, and copies the bounds it zooms out to.
extern Boolean HIWindowIsInStandardState(WindowRef inWindow, const HISize *inIdealSize, HICoordinateSpace inSpace, HIRect *outIdealStandardState);

/// Sets the bounds of a window's structure or content in a coordinate space.
extern OSStatus HIWindowSetBounds(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, const HIRect *inBounds);

/// Answers whether a window is in a window group or in a group within it.
extern Boolean IsWindowContainedInGroup(WindowRef inWindow, WindowGroupRef inGroup);

/// Answers a point moved into a rectangle, its right and bottom edges left out, the vertical in the high word.
extern long PinRect(const Rect *theRect, Point thePt);

/// Gives up a reference to a window group; when the last one goes, its windows return to their classes' groups.
extern OSStatus ReleaseWindowGroup(WindowGroupRef inGroup);

/// Resizes a window as the mouse drags its grow box, and answers whether its size changed, with its new content bounds.
extern Boolean ResizeWindow(WindowRef inWindow, Point inStartPoint, const Rect *inSizeConstraints, Rect *outNewContentRect);

/// Takes a reference to a window group.
extern OSStatus RetainWindowGroup(WindowGroupRef inGroup);

/// Moves a window group behind another of the same parent, or behind all of them for NULL.
extern OSStatus SendWindowGroupBehind(WindowGroupRef inGroup, WindowGroupRef behindGroup);

/// Sets the opacity of a window, from 0 to 1.
extern OSStatus SetWindowAlpha(WindowRef inWindow, CGFloat inAlpha);

/// Puts a window in a window group.
extern OSStatus SetWindowGroup(WindowRef inWindow, WindowGroupRef inNewGroup);

/// Sets the window level of a window group.
extern OSStatus SetWindowGroupLevel(WindowGroupRef inGroup, SInt32 inLevel);

/// Sets the window level a window group has while the application is active, inactive or promoted.
extern OSStatus SetWindowGroupLevelOfType(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel inLevel);

/// Sets the name of a window group, retaining it.
extern OSStatus SetWindowGroupName(WindowGroupRef inGroup, CFStringRef inName);

/// Sets the window that owns a window group.
extern OSStatus SetWindowGroupOwner(WindowGroupRef inGroup, WindowRef inWindow);

/// Moves a window group into another, in front of that group's groups.
extern OSStatus SetWindowGroupParent(WindowGroupRef inGroup, WindowGroupRef inNewGroup);

/// Sets the smallest and largest content sizes the user may give a window; NULL leaves one as it is.
extern OSStatus SetWindowResizeLimits(WindowRef inWindow, const HISize *inMinLimits, const HISize *inMaxLimits);

/// Follows the mouse after a press in a window's zoom, close, collapse or toolbar box, and answers whether it was let go there.
extern Boolean TrackBox(WindowRef window, Point thePt, WindowPartCode partCode);

/// Follows the mouse after a press in a window's close box, and answers whether it was let go there.
extern Boolean TrackGoAway(WindowRef window, Point thePt);

#endif /* !__LP64__ */

#if !__LP64__

// Modality, sheets, drawers, focus, floating windows, placement, the
// ideal zoom and transitions, of the 32-bit Toolbox.

/// Answers whether the floating windows are shown, or hidden by HideFloatingWindows.
extern Boolean AreFloatingWindowsVisible(void);

/// Closes a drawer, hiding it; it closes at once.
extern OSStatus CloseDrawer(WindowRef inDrawerWindow, Boolean inAsync);

/// Moves a window, and shrinks it if the options allow, so that a region of it is within a screen rectangle, and answers its new structure bounds.
extern OSStatus ConstrainWindowToScreen(WindowRef inWindowRef, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, const Rect *inScreenRect, Rect *outStructure);

/// Leaves a sheet shown but no longer attached to its parent.
extern OSStatus DetachSheetWindow(WindowRef inSheet);

/// Starts a stretch in which window changes are meant to show together; calls nest.
extern OSStatus DisableScreenUpdates(void);

/// Ends a stretch DisableScreenUpdates began.
extern OSStatus EnableScreenUpdates(void);

/// Answers the frontmost shown window of a class with a part at a global point, and the part.
extern OSStatus FindWindowOfClass(const Point *where, WindowClass inWindowClass, WindowRef *outWindow, WindowPartCode *outWindowPart);

/// Answers the rectangle of a screen where windows may be placed: the screen below the menu bar.
extern OSStatus GetAvailableWindowPositioningBounds(GDHandle inDevice, Rect *outAvailableRect);

/// Copies the region of a screen where windows may be placed into the caller's region.
extern OSStatus GetAvailableWindowPositioningRegion(GDHandle inDevice, RgnHandle ioRgn);

/// Answers the edge of its parent a drawer is open on, or none when it is closed.
extern OptionBits GetDrawerCurrentEdge(WindowRef inDrawerWindow);

/// Answers how far a drawer stops short of each end of its parent's edge.
extern OSStatus GetDrawerOffsets(WindowRef inDrawerWindow, CGFloat *outLeadingOffset, CGFloat *outTrailingOffset);

/// Answers the window a drawer opens from.
extern WindowRef GetDrawerParent(WindowRef inDrawerWindow);

/// Answers the edge of its parent a drawer opens on when no edge is asked for.
extern OptionBits GetDrawerPreferredEdge(WindowRef inDrawerWindow);

/// Answers whether a drawer is open, closed, opening or closing.
extern WindowDrawerState GetDrawerState(WindowRef inDrawerWindow);

/// Answers the window a sheet is shown over, or NULL.
extern OSStatus GetSheetWindowParent(WindowRef inSheet, WindowRef *outParentWindow);

/// Answers the window keyboard input goes to.
extern WindowRef GetUserFocusWindow(void);

/// Answers the color a window's content is erased with.
extern OSStatus GetWindowContentColor(WindowRef window, RGBColor *color);

/// Answers the bounds ZoomWindowIdeal returns a window to when it zooms in.
extern OSStatus GetWindowIdealUserState(WindowRef inWindow, Rect *outUserState);

/// Answers a window's modality and, for a window-modal one, the window it makes unavailable.
extern OSStatus GetWindowModality(WindowRef inWindow, WindowModality *outModalKind, WindowRef *outUnavailableWindow);

/// Answers the number of references to a window, as GetWindowRetainCount does.
extern OSStatus GetWindowOwnerCount(WindowRef window, ItemCount *outCount);

/// Answers how far a window's structure reaches beyond its content on each side.
extern OSStatus GetWindowStructureWidths(WindowRef inWindow, Rect *outRect);

/// Moves a window, and shrinks it if the options allow, so that a region of it is within a screen rectangle, in a coordinate space.
extern OSStatus HIWindowConstrain(WindowRef inWindow, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, HICoordinateSpace inSpace, const HIRect *inScreenBounds, const HISize *inMinimumSize, HIRect *ioBounds);

/// Answers a new array of the drawers attached to a window.
extern OSStatus HIWindowCopyDrawers(WindowRef inWindow, CFArrayRef *outDrawers);

/// Answers the frontmost shown window from a start with a part at a location, the part, and the location in the window.
extern OSStatus HIWindowFindAtLocation(const HIPoint *inLocation, HICoordinateSpace inSpace, WindowRef inStartWindow, OptionBits inOptions, WindowRef *outWindow, WindowPartCode *outWindowPart, HIPoint *outWindowLocation);

/// Answers the rectangle of a display where windows may be placed, in a coordinate space.
extern OSStatus HIWindowGetAvailablePositioningBounds(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIRect *outAvailableRect);

#if !__LP64__
/// Gives a region of a window as a shape in a coordinate space, which the caller releases.
extern OSStatus HIWindowCopyShape(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIShapeRef *outShape);

/// Gives the area of a display where windows may be placed as a shape, which the caller releases.
extern OSStatus HIWindowCopyAvailablePositioningShape(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIShapeRef *outShape);

/// Gives a context to draw a collapsed window's Dock tile with, and the tile's size. HIWindowReleaseCollapsedDockTileContext ends it.
extern OSStatus HIWindowCreateCollapsedDockTileContext(WindowRef inWindow, CGContextRef *outContext, HISize *outContextSize);

/// Ends the drawing of a collapsed window's Dock tile, and the context with it.
extern OSStatus HIWindowReleaseCollapsedDockTileContext(WindowRef inWindow, CGContextRef inContext);

/// Gives the port a window's frame is drawn in.
extern CGrafPtr GetWindowStructurePort(WindowRef inWindow);

struct Palette;
/// A pointer to a palette of the Palette Manager.
typedef struct Palette *PalettePtr;
/// A handle to a palette.
typedef PalettePtr *PaletteHandle;

/// Gives a window a palette, and says whether the window is to be told when its colors change.
extern void SetPalette(WindowRef dstWindow, PaletteHandle srcPalette, Boolean cUpdates);

/// Gives a window a palette, with the updates it wants as the Palette Manager's update constants.
extern void NSetPalette(WindowRef dstWindow, PaletteHandle srcPalette, short nCUpdates);

/// The palette a window was given, or NULL.
extern PaletteHandle GetPalette(WindowRef srcWindow);

/// Makes a window's palette the one the display's colors follow. Displays here show every color, so nothing changes.
extern void ActivatePalette(WindowRef srcWindow);

/// Frees a palette.
extern void DisposePalette(PaletteHandle srcPalette);

/// Gives one animated entry of a window's palette another color.
extern void AnimateEntry(WindowRef dstWindow, short dstEntry, const RGBColor *srcRGB);

/// Gives a run of the animated entries of a window's palette the colors of a color table.
extern void AnimatePalette(WindowRef dstWindow, CTabHandle srcCTab, short srcIndex, short dstEntry, short dstLength);

/// The display a window's region is most on, and its bounds without the menu bar.
extern OSStatus HIWindowGetGreatestAreaDisplay(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, CGDirectDisplayID *outGreatestDisplay, HIRect *outGreatestDisplayRect);

/// Puts a window's description in a collection.
extern OSStatus StoreWindowIntoCollection(WindowRef window, Collection collection);

/// Makes a window from the description in a collection.
extern OSStatus CreateWindowFromCollection(Collection collection, WindowRef *outWindow);

/// Makes a window from a 'wind' resource.
extern OSStatus CreateWindowFromResource(SInt16 resID, WindowRef *outWindow);
#endif

/// Answers the bounds ZoomWindowIdeal returns a window to, in a coordinate space.
extern OSStatus HIWindowGetIdealUserState(WindowRef inWindow, HICoordinateSpace inSpace, HIRect *outUserState);

/// Answers whether a sheet or a window-modal window stands over a window, and which.
extern Boolean HIWindowIsDocumentModalTarget(WindowRef inWindow, WindowRef *outOwner);

/// Sets the bounds ZoomWindowIdeal returns a window to, in a coordinate space.
extern OSStatus HIWindowSetIdealUserState(WindowRef inWindow, HICoordinateSpace inSpace, const HIRect *inUserState);

/// Answers whether a window is shown and has the keyboard focus.
extern Boolean HIWindowShowsFocus(WindowRef inWindow);

/// Hides every shown floating window, to be shown again together.
extern OSStatus HideFloatingWindows(void);

/// Hides a sheet and detaches it from its parent.
extern OSStatus HideSheetWindow(WindowRef inSheet);

/// Adds a region of a window's port to what it needs drawn.
extern OSStatus InvalWindowRgn(WindowRef window, RgnHandle region);

/// Opens a drawer beside its parent, on an edge or the one it prefers; it opens at once.
extern OSStatus OpenDrawer(WindowRef inDrawerWindow, OptionBits inEdge, Boolean inAsync);

/// Moves the pixels within a rectangle of a window's port, and adds the part uncovered to what needs drawing if asked.
extern OSStatus ScrollWindowRect(WindowRef inWindow, const Rect *inScrollRect, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn);

/// Sets how far a drawer stops short of each end of its parent's edge.
extern OSStatus SetDrawerOffsets(WindowRef inDrawerWindow, CGFloat inLeadingOffset, CGFloat inTrailingOffset);

/// Sets the window a drawer opens from.
extern OSStatus SetDrawerParent(WindowRef inDrawerWindow, WindowRef inParent);

/// Sets the edge of its parent a drawer opens on when no edge is asked for.
extern OSStatus SetDrawerPreferredEdge(WindowRef inDrawerWindow, OptionBits inEdge);

/// Sends keyboard input to a window, or back to the active one for kUserFocusAuto.
extern OSStatus SetUserFocusWindow(WindowRef inWindow);

/// Sets which windows a window's activation competes with.
extern OSStatus SetWindowActivationScope(WindowRef inWindow, WindowActivationScope inScope);

/// Sets the color a window's content is erased with.
extern OSStatus SetWindowContentColor(WindowRef window, const RGBColor *color);

/// Sets the bounds ZoomWindowIdeal returns a window to when it zooms in.
extern OSStatus SetWindowIdealUserState(WindowRef inWindow, const Rect *inUserState);

/// Sets a window's modality and, for a window-modal one, the window it makes unavailable.
extern OSStatus SetWindowModality(WindowRef inWindow, WindowModality inModalKind, WindowRef inUnavailableWindow);

/// Shows again the floating windows HideFloatingWindows hid.
extern OSStatus ShowFloatingWindows(void);

/// Shows a sheet over a parent window, hanging from the top of its content.
extern OSStatus ShowSheetWindow(WindowRef inSheet, WindowRef inParentWindow);

/// Opens a drawer that is closed, or closes one that is open.
extern OSStatus ToggleDrawer(WindowRef inDrawerWindow);

/// Shows, hides, moves or resizes a window; the effect is not animated.
extern OSStatus TransitionWindow(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect);

/// Shows, hides, moves or resizes a window along with its parent; the effect is not animated.
extern OSStatus TransitionWindowAndParent(WindowRef inWindow, WindowRef inParentWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect);

/// Shows, hides, moves or resizes a window with options; the effect is not animated.
extern OSStatus TransitionWindowWithOptions(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const HIRect *inBounds, Boolean inAsync, const TransitionWindowOptions *inOptions);

/// Takes a region of a window's port out of what it needs drawn.
extern OSStatus ValidWindowRgn(WindowRef window, RgnHandle region);

/// Zooms a window out to an ideal content size the screen allows, or back in to where it was.
extern OSStatus ZoomWindowIdeal(WindowRef inWindow, WindowPartCode inPartCode, Point *ioIdealSize);

#endif /* !__LP64__ */

#if !__LP64__

// Window classes and their attributes, window numbers and the settings
// the window server keeps, and the classic painting calls, of the 32-bit
// Toolbox.

/// Works out a window's visible region again.
extern void CalcVis(WindowRef window);

/// Works out the visible regions of a window and those behind it again.
extern void CalcVisBehind(WindowRef startWindow, RgnHandle clobberedRgn);

/// Sets the Window Manager port's clip region to the desktop less the windows in front of a window.
extern void ClipAbove(WindowRef window);

/// Draws a window's grow box.
extern void DrawGrowIcon(WindowRef window);

/// Answers the attributes a window of a class can have.
extern WindowAttributes GetAvailableWindowAttributes(WindowClass inClass);

/// Answers the screen device most of a window's region is on, and its bounds.
extern OSStatus GetWindowGreatestAreaDevice(WindowRef inWindow, WindowRegionCode inRegion, GDHandle *outGreatestDevice, Rect *outGreatestDeviceRect);

/// Answers the picture SetWindowPic gave a window.
extern PicHandle GetWindowPic(WindowRef window);

/// Answers which of a window's frame widgets is drawn pressed.
extern OSStatus GetWindowWidgetHilite(WindowRef inWindow, WindowDefPartCode *outHilite);

/// Sets and clears the bits saying where a window appears, such as in Expose and on every space.
extern OSStatus HIWindowChangeAvailability(WindowRef inWindow, HIWindowAvailability inSetAvailability, HIWindowAvailability inClearAvailability);

/// Changes a document, floating, utility or movable modal window to another of those classes, dropping the attributes the new class cannot have.
extern OSStatus HIWindowChangeClass(WindowRef inWindow, WindowClass inWindowClass);

/// Adds and removes features from those a window reports.
extern OSStatus HIWindowChangeFeatures(WindowRef inWindow, UInt64 inSetThese, UInt64 inClearThese);

/// Answers the window a number identifies, or NULL.
extern WindowRef HIWindowFromCGWindowID(CGWindowID inWindowID);

/// Answers the bits saying where a window appears.
extern OSStatus HIWindowGetAvailability(WindowRef inWindow, HIWindowAvailability *outAvailability);

/// Answers where a window's buffer is kept, and where the program asked for it.
extern HIWindowBackingLocation HIWindowGetBackingLocation(WindowRef inWindow, HIWindowBackingLocation *outPreferredLocation);

/// Answers the number that identifies a window.
extern CGWindowID HIWindowGetCGWindowID(WindowRef inWindow);

/// Answers how far the frame's gradient reaches into a window's content on each edge.
extern HIContentBorderMetrics HIWindowGetContentBorderThickness(HIWindowRef inWindow);

/// Answers how a window is scaled to the display, and by how much.
extern OSStatus HIWindowGetScaleMode(WindowRef inWindow, HIWindowScaleMode *outMode, CGFloat *outScaleFactor);

/// Answers whether other processes may read or change a window's buffer.
extern HIWindowSharingType HIWindowGetSharingType(WindowRef inWindow);

/// Has a window's shadow worked out again from its shape.
extern OSStatus HIWindowInvalidateShadow(WindowRef inWindow);

/// Answers whether a window of a class can have an attribute, given by its kHIWindowBit number.
extern Boolean HIWindowIsAttributeAvailable(WindowClass inClass, int inAttr);

/// Sets where a window's buffer is preferably kept.
extern OSStatus HIWindowSetBackingLocation(WindowRef inWindow, HIWindowBackingLocation inLocation);

/// Sets how far the frame's gradient reaches into a window's content on each edge.
extern OSStatus HIWindowSetContentBorderThickness(HIWindowRef inWindow, const HIContentBorderMetrics *inBorderThickness);

/// Sets whether other processes may read or change a window's buffer.
extern OSStatus HIWindowSetSharingType(WindowRef inWindow, HIWindowSharingType inType);

/// Draws or removes the highlight on a window's frame that shows it would take a drop.
extern OSStatus HiliteWindowFrameForDrag(WindowRef window, Boolean hilited);

/// Has a window and every window behind it draw the part of a region, in global coordinates, that each covers.
extern void PaintBehind(WindowRef startWindow, RgnHandle clobberedRgn);

/// Has a window draw the part of a region, in global coordinates, that it covers.
extern void PaintOne(WindowRef window, RgnHandle clobberedRgn);

/// Gives a window another class, moving it among the windows of that class; its look and attributes stay.
extern OSStatus SetWindowClass(WindowRef inWindow, WindowClass inWindowClass);

/// Gives a window a picture to draw as its content.
extern void SetWindowPic(WindowRef window, PicHandle pic);

#endif /* !__LP64__ */

#if !__LP64__

// Window proxies and dragging a region, of the 32-bit Toolbox.

/// Follows the mouse with an outline of a region until the button is released, and answers how far it moved.
extern long DragGrayRgn(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc);

/// Like DragGrayRgn, drawing the outline in the port's drag pattern.
extern long DragTheRgn(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc);

/// Answers the alias of the file a window stands for.
extern OSStatus GetWindowProxyAlias(WindowRef window, AliasHandle *alias);

/// Answers the FSSpec of the file a window stands for.
extern OSStatus GetWindowProxyFSSpec(WindowRef window, FSSpec *outFile);

/// Answers the icon a window's proxy is drawn with.
extern OSStatus GetWindowProxyIcon(WindowRef window, IconRef *outIcon);

/// Answers the FSRef of the file a window stands for.
extern OSStatus HIWindowGetProxyFSRef(WindowRef window, FSRef *outRef);

/// Makes a window stand for a file given by an FSRef.
extern OSStatus HIWindowSetProxyFSRef(WindowRef window, const FSRef *inRef);

/// Answers whether a mouse-down event is a Command-click on a window's title, which shows the path of its proxy.
extern Boolean IsWindowPathSelectClick(WindowRef window, const EventRecord *event);

/// Takes a window's proxy away, leaving the title bar standing for no file.
extern OSStatus RemoveWindowProxy(WindowRef window);

/// Makes a window stand for the file an alias leads to.
extern OSStatus SetWindowProxyAlias(WindowRef inWindow, AliasHandle inAlias);

/// Gives a window a proxy for a file not yet saved, by the creator and type it will have.
extern OSStatus SetWindowProxyCreatorAndType(WindowRef window, OSType fileCreator, OSType fileType, SInt16 vRefNum);

/// Makes a window stand for a file given by an FSSpec.
extern OSStatus SetWindowProxyFSSpec(WindowRef window, const FSSpec *inFile);

/// Sets the icon a window's proxy is drawn with.
extern OSStatus SetWindowProxyIcon(WindowRef window, IconRef icon);

/// Follows a press on a window's proxy, dragging the file it stands for, or answers that the window should be dragged instead.
extern OSStatus TrackWindowProxyDrag(WindowRef window, Point startPt);

/// Makes a drag that carries the file a window stands for, and sets the region, if there is one, to the outline to drag. EndWindowProxyDrag disposes of it.
extern OSStatus BeginWindowProxyDrag(WindowRef window, DragRef *outNewDrag, RgnHandle outDragOutlineRgn);

/// Follows a press on a window's proxy with the caller's drag, adding the window's file to it.
extern OSStatus TrackWindowProxyFromExistingDrag(WindowRef window, Point startPt, DragRef drag, RgnHandle inDragOutlineRgn);

/// Follows a drag of a window's proxy from an event's mouse location. Without a drag it makes one itself.
extern OSStatus HIWindowTrackProxyDrag(WindowRef inWindow, EventRef inEvent, DragRef inDrag);

/// Disposes of a drag BeginWindowProxyDrag made.
extern OSStatus EndWindowProxyDrag(WindowRef window, DragRef theDrag);

#endif /* !__LP64__ */

#if !__LP64__

// Windows made from resources, of the 32-bit Toolbox.

/// Makes a color window from the 'WIND' resource of an ID.
extern WindowRef GetNewCWindow(short windowID, void *wStorage, WindowRef behind);

/// Makes a window from the 'WIND' resource of an ID, as GetNewCWindow does.
extern WindowRef GetNewWindow(short windowID, void *wStorage, WindowRef behind);

#endif /* !__LP64__ */

#if !__LP64__

// Windows with a program's own definition, of the 32-bit Toolbox.

/// A window definition function: given the variation code, the window, a message and its
/// parameter, it answers the message.
typedef long (*WindowDefProcPtr)(short varCode, WindowRef window, short message, long param);

/// Makes a window whose frame a window definition gives: a function the Window Manager sends messages to, or a classic procID.
extern OSStatus CreateCustomWindow(const WindowDefSpec *def, WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow);

/// Frees a window definition's universal procedure pointer, which holds nothing.
extern void DisposeWindowDefUPP(WindowDefUPP userUPP);

/// Calls a window definition function with a message.
extern long InvokeWindowDefUPP(short varCode, WindowRef window, short message, long param, WindowDefUPP userUPP);

/// Makes a universal procedure pointer for a window definition function: the function itself.
extern WindowDefUPP NewWindowDefUPP(WindowDefProcPtr userRoutine);

/// Asks a custom window's definition for the window's shape again.
extern OSStatus ReshapeCustomWindow(WindowRef window);

/// Sets the definition NewCWindow uses for a procID's resource ID; NULL forgets it.
extern OSStatus RegisterWindowDefinition(SInt16 inResID, const WindowDefSpec *inDefSpec);

/// Sets the pattern a window's content is erased with, which is copied.
extern OSStatus SetWindowContentPattern(WindowRef window, PixPatHandle pixPat);

/// Copies the pattern a window's content is erased with.
extern OSStatus GetWindowContentPattern(WindowRef window, PixPatHandle outPixPat);

/// Sets the function that erases a window's content where it is exposed; NULL removes it.
extern OSStatus InstallWindowContentPaintProc(WindowRef window, WindowPaintUPP paintProc, WindowPaintProcOptions options, void *refCon);

/// Moves the pixels of a region of a window, and gives the part uncovered.
extern OSStatus ScrollWindowRegion(WindowRef inWindow, RgnHandle inScrollRgn, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn);

/// Adds a reference to a window, as RetainWindow does.
extern OSStatus CloneWindow(WindowRef window);

/// Makes a window of a class with the attributes a list ended by 0 numbers.
extern OSStatus HIWindowCreate(WindowClass inClass, const int *inAttributes, const WindowDefSpec *inDefSpec, HICoordinateSpace inSpace, const HIRect *inBounds, WindowRef *outWindow);

/// Gets the brush a window's background was set to.
extern OSStatus HIWindowGetThemeBackground(WindowRef inWindow, ThemeBrush *outThemeBrush);

/// Sets the menu of a window's Dock tile, or with NULL takes it away.
extern OSStatus SetWindowDockTileMenu(WindowRef inWindow, MenuRef inMenu);

/// The menu of a window's Dock tile, or NULL.
extern MenuRef GetWindowDockTileMenu(WindowRef inWindow);

/// Gives a port to draw a collapsed window's Dock tile in, for ReleaseQDContextForCollapsedWindowDockTile and not DisposePort to free.
extern OSStatus CreateQDContextForCollapsedWindowDockTile(WindowRef inWindow, CGrafPtr *outContext);

/// Frees the port of a collapsed window's Dock tile.
extern OSStatus ReleaseQDContextForCollapsedWindowDockTile(WindowRef inWindow, CGrafPtr inContext);

/// Gives a window a view of the program's own in place of a toolbar, or with NULL takes it away. The window releases it.
extern OSStatus HIWindowSetToolbarView(WindowRef inWindow, HIViewRef inView);

/// Updates the Dock tile of a collapsed window.
extern OSStatus UpdateCollapsedWindowDockTile(WindowRef inWindow);

/// Whether an event is a Command-press in the title of a window with a proxy.
extern Boolean IsWindowPathSelectEvent(WindowRef window, EventRef inEvent);

/// Pops a menu up under a window's title and tracks it.
extern OSStatus WindowPathSelect(WindowRef window, MenuRef menu, SInt32 *outMenuResult);

/// Makes a Window menu that lists the program's windows.
extern OSStatus CreateStandardWindowMenu(OptionBits inOptions, MenuRef *outMenu);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __MACWINDOWS__ */
