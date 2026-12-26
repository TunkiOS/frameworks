/// Group boxes, placards, window headers and user panes.
#ifndef __HICONTAINERVIEWS__
#define __HICONTAINERVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control group box values.
enum {
    /// Control group box: text title proc.
    kControlGroupBoxTextTitleProc = 160,
    /// Control group box: check box proc.
    kControlGroupBoxCheckBoxProc = 161,
    /// Control group box: popup button proc.
    kControlGroupBoxPopupButtonProc = 162,
    /// Control group box: secondary text title proc.
    kControlGroupBoxSecondaryTextTitleProc = 164,
    /// Control group box: secondary check box proc.
    kControlGroupBoxSecondaryCheckBoxProc = 165,
    /// Control group box: secondary popup button proc.
    kControlGroupBoxSecondaryPopupButtonProc = 166
};

/// Control kind values.
enum {
    /// Control kind: group box.
    kControlKindGroupBox = 'grpb',
    /// Control kind: check group box.
    kControlKindCheckGroupBox = 'cgrp',
    /// Control kind: popup group box.
    kControlKindPopupGroupBox = 'pgrp'
};

/// The HIObject class identifier of the HI group box.
#define kHIGroupBoxClassID CFSTR ("com.apple.HIGroupBox")

/// The HIObject class identifier of the HI check box group.
#define kHICheckBoxGroupClassID CFSTR ("com.apple.HICheckBoxGroup")

/// Control group box values.
enum {
    /// Control group box: menu handle tag.
    kControlGroupBoxMenuHandleTag = 'mhan',
    /// Control group box: menu ref tag.
    kControlGroupBoxMenuRefTag = 'mhan',
    /// Control group box: font style tag.
    kControlGroupBoxFontStyleTag = kControlFontStyleTag
};

/// Constants.
enum {
    /// Control group box title rect tag.
    kControlGroupBoxTitleRectTag = 'trec'
};

/// Constants.
enum {
    /// Control group box frame rect tag.
    kControlGroupBoxFrameRectTag = 'frec'
};

/// Constants.
enum {
    /// Control placard proc.
    kControlPlacardProc = 224
};

/// Constants.
enum {
    /// Control kind placard.
    kControlKindPlacard = 'plac'
};

/// The HIObject class identifier of the HI placard view.
#define kHIPlacardViewClassID CFSTR ("com.apple.HIPlacardView")

/// Control window values.
enum {
    /// Control window: header proc.
    kControlWindowHeaderProc = 336,
    /// Control window: list view header proc.
    kControlWindowListViewHeaderProc = 337
};

/// Constants.
enum {
    /// Control kind window header.
    kControlKindWindowHeader = 'whed'
};

/// Constants.
enum {
    /// Control window header is list header tag.
    kControlWindowHeaderIsListHeaderTag = 'islh'
};

/// The HIObject class identifier of the HI window header view.
#define kHIWindowHeaderViewClassID CFSTR ("com.apple.HIWindowHeaderView")

/// Constants.
enum {
    /// Control user pane proc.
    kControlUserPaneProc = 256
};

/// Constants.
enum {
    /// Control kind user pane.
    kControlKindUserPane = 'upan'
};

/// The HIObject class identifier of the HI user pane.
#define kHIUserPaneClassID CFSTR ("com.apple.HIUserPane")

/// Control user values.
enum {
    /// Control user: item draw proc tag.
    kControlUserItemDrawProcTag = 'uidp',
    /// Control user: pane draw proc tag.
    kControlUserPaneDrawProcTag = 'draw',
    /// Control user: pane hit test proc tag.
    kControlUserPaneHitTestProcTag = 'hitt',
    /// Control user: pane tracking proc tag.
    kControlUserPaneTrackingProcTag = 'trak',
    /// Control user: pane idle proc tag.
    kControlUserPaneIdleProcTag = 'idle',
    /// Control user: pane key down proc tag.
    kControlUserPaneKeyDownProcTag = 'keyd',
    /// Control user: pane activate proc tag.
    kControlUserPaneActivateProcTag = 'acti',
    /// Control user: pane focus proc tag.
    kControlUserPaneFocusProcTag = 'foci',
    /// Control user: pane background proc tag.
    kControlUserPaneBackgroundProcTag = 'back'
};

/// The callback signature for control user pane draw.
typedef void (*ControlUserPaneDrawProcPtr)(ControlRef control, ControlPartCode part);

/// The callback signature for control user pane hit test.
typedef ControlPartCode (*ControlUserPaneHitTestProcPtr)(ControlRef control, Point where);

/// The callback signature for control user pane tracking.
typedef ControlPartCode (*ControlUserPaneTrackingProcPtr)(ControlRef control, Point startPt, ControlActionUPP actionProc);

/// The callback signature for control user pane idle.
typedef void (*ControlUserPaneIdleProcPtr)(ControlRef control);

/// The callback signature for control user pane key down.
typedef ControlPartCode (*ControlUserPaneKeyDownProcPtr)(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers);

/// The callback signature for control user pane activate.
typedef void (*ControlUserPaneActivateProcPtr)(ControlRef control, Boolean activating);

/// The callback signature for control user pane focus.
typedef ControlPartCode (*ControlUserPaneFocusProcPtr)(ControlRef control, ControlFocusPart action);

/// A universal procedure pointer to a control user pane draw callback.
typedef ControlUserPaneDrawProcPtr ControlUserPaneDrawUPP;

/// A universal procedure pointer to a control user pane hit test callback.
typedef ControlUserPaneHitTestProcPtr ControlUserPaneHitTestUPP;

/// A universal procedure pointer to a control user pane tracking callback.
typedef ControlUserPaneTrackingProcPtr ControlUserPaneTrackingUPP;

/// A universal procedure pointer to a control user pane idle callback.
typedef ControlUserPaneIdleProcPtr ControlUserPaneIdleUPP;

/// A universal procedure pointer to a control user pane key down callback.
typedef ControlUserPaneKeyDownProcPtr ControlUserPaneKeyDownUPP;

/// A universal procedure pointer to a control user pane activate callback.
typedef ControlUserPaneActivateProcPtr ControlUserPaneActivateUPP;

/// A universal procedure pointer to a control user pane focus callback.
typedef ControlUserPaneFocusProcPtr ControlUserPaneFocusUPP;

/// Wraps a procedure as a control user pane draw UPP.
extern ControlUserPaneDrawUPP NewControlUserPaneDrawUPP(ControlUserPaneDrawProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane hit test UPP.
extern ControlUserPaneHitTestUPP NewControlUserPaneHitTestUPP(ControlUserPaneHitTestProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane tracking UPP.
extern ControlUserPaneTrackingUPP NewControlUserPaneTrackingUPP(ControlUserPaneTrackingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane idle UPP.
extern ControlUserPaneIdleUPP NewControlUserPaneIdleUPP(ControlUserPaneIdleProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane key down UPP.
extern ControlUserPaneKeyDownUPP NewControlUserPaneKeyDownUPP(ControlUserPaneKeyDownProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane activate UPP.
extern ControlUserPaneActivateUPP NewControlUserPaneActivateUPP(ControlUserPaneActivateProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a control user pane focus UPP.
extern ControlUserPaneFocusUPP NewControlUserPaneFocusUPP(ControlUserPaneFocusProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane draw UPP.
extern void DisposeControlUserPaneDrawUPP(ControlUserPaneDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane hit test UPP.
extern void DisposeControlUserPaneHitTestUPP(ControlUserPaneHitTestUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane tracking UPP.
extern void DisposeControlUserPaneTrackingUPP(ControlUserPaneTrackingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane idle UPP.
extern void DisposeControlUserPaneIdleUPP(ControlUserPaneIdleUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane key down UPP.
extern void DisposeControlUserPaneKeyDownUPP(ControlUserPaneKeyDownUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane activate UPP.
extern void DisposeControlUserPaneActivateUPP(ControlUserPaneActivateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control user pane focus UPP.
extern void DisposeControlUserPaneFocusUPP(ControlUserPaneFocusUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane draw UPP wraps.
extern void InvokeControlUserPaneDrawUPP(ControlRef control, ControlPartCode part, ControlUserPaneDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane hit test UPP wraps.
extern ControlPartCode InvokeControlUserPaneHitTestUPP(ControlRef control, Point where, ControlUserPaneHitTestUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane tracking UPP wraps.
extern ControlPartCode InvokeControlUserPaneTrackingUPP(ControlRef control, Point startPt, ControlActionUPP actionProc, ControlUserPaneTrackingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane idle UPP wraps.
extern void InvokeControlUserPaneIdleUPP(ControlRef control, ControlUserPaneIdleUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane key down UPP wraps.
extern ControlPartCode InvokeControlUserPaneKeyDownUPP(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers, ControlUserPaneKeyDownUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane activate UPP wraps.
extern void InvokeControlUserPaneActivateUPP(ControlRef control, Boolean activating, ControlUserPaneActivateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control user pane focus UPP wraps.
extern ControlPartCode InvokeControlUserPaneFocusUPP(ControlRef control, ControlFocusPart action, ControlUserPaneFocusUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the control user pane draw UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneDrawUPP NewControlUserPaneDrawUPP(ControlUserPaneDrawProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneDrawUPP(ControlUserPaneDrawUPP) { }
    inline void InvokeControlUserPaneDrawUPP(ControlRef control, ControlPartCode part, ControlUserPaneDrawUPP userUPP) { (*userUPP)(control, part); }
#else
    #define NewControlUserPaneDrawUPP(userRoutine) ((ControlUserPaneDrawUPP)userRoutine)
    #define DisposeControlUserPaneDrawUPP(userUPP)
    #define InvokeControlUserPaneDrawUPP(control, part, userUPP) (*userUPP)(control, part)
#endif

/// Inline and macro forms of the control user pane hit test UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneHitTestUPP NewControlUserPaneHitTestUPP(ControlUserPaneHitTestProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneHitTestUPP(ControlUserPaneHitTestUPP) { }
    inline ControlPartCode InvokeControlUserPaneHitTestUPP(ControlRef control, Point where, ControlUserPaneHitTestUPP userUPP) { return (*userUPP)(control, where); }
#else
    #define NewControlUserPaneHitTestUPP(userRoutine) ((ControlUserPaneHitTestUPP)userRoutine)
    #define DisposeControlUserPaneHitTestUPP(userUPP)
    #define InvokeControlUserPaneHitTestUPP(control, where, userUPP) (*userUPP)(control, where)
#endif

/// Inline and macro forms of the control user pane tracking UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneTrackingUPP NewControlUserPaneTrackingUPP(ControlUserPaneTrackingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneTrackingUPP(ControlUserPaneTrackingUPP) { }
    inline ControlPartCode InvokeControlUserPaneTrackingUPP(ControlRef control, Point startPt, ControlActionUPP actionProc, ControlUserPaneTrackingUPP userUPP) { return (*userUPP)(control, startPt, actionProc); }
#else
    #define NewControlUserPaneTrackingUPP(userRoutine) ((ControlUserPaneTrackingUPP)userRoutine)
    #define DisposeControlUserPaneTrackingUPP(userUPP)
    #define InvokeControlUserPaneTrackingUPP(control, startPt, actionProc, userUPP) (*userUPP)(control, startPt, actionProc)
#endif

/// Inline and macro forms of the control user pane idle UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneIdleUPP NewControlUserPaneIdleUPP(ControlUserPaneIdleProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneIdleUPP(ControlUserPaneIdleUPP) { }
    inline void InvokeControlUserPaneIdleUPP(ControlRef control, ControlUserPaneIdleUPP userUPP) { (*userUPP)(control); }
#else
    #define NewControlUserPaneIdleUPP(userRoutine) ((ControlUserPaneIdleUPP)userRoutine)
    #define DisposeControlUserPaneIdleUPP(userUPP)
    #define InvokeControlUserPaneIdleUPP(control, userUPP) (*userUPP)(control)
#endif

/// Inline and macro forms of the control user pane key down UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneKeyDownUPP NewControlUserPaneKeyDownUPP(ControlUserPaneKeyDownProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneKeyDownUPP(ControlUserPaneKeyDownUPP) { }
    inline ControlPartCode InvokeControlUserPaneKeyDownUPP(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers, ControlUserPaneKeyDownUPP userUPP) { return (*userUPP)(control, keyCode, charCode, modifiers); }
#else
    #define NewControlUserPaneKeyDownUPP(userRoutine) ((ControlUserPaneKeyDownUPP)userRoutine)
    #define DisposeControlUserPaneKeyDownUPP(userUPP)
    #define InvokeControlUserPaneKeyDownUPP(control, keyCode, charCode, modifiers, userUPP) (*userUPP)(control, keyCode, charCode, modifiers)
#endif

/// Inline and macro forms of the control user pane activate UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneActivateUPP NewControlUserPaneActivateUPP(ControlUserPaneActivateProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneActivateUPP(ControlUserPaneActivateUPP) { }
    inline void InvokeControlUserPaneActivateUPP(ControlRef control, Boolean activating, ControlUserPaneActivateUPP userUPP) { (*userUPP)(control, activating); }
#else
    #define NewControlUserPaneActivateUPP(userRoutine) ((ControlUserPaneActivateUPP)userRoutine)
    #define DisposeControlUserPaneActivateUPP(userUPP)
    #define InvokeControlUserPaneActivateUPP(control, activating, userUPP) (*userUPP)(control, activating)
#endif

/// Inline and macro forms of the control user pane focus UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlUserPaneFocusUPP NewControlUserPaneFocusUPP(ControlUserPaneFocusProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlUserPaneFocusUPP(ControlUserPaneFocusUPP) { }
    inline ControlPartCode InvokeControlUserPaneFocusUPP(ControlRef control, ControlFocusPart action, ControlUserPaneFocusUPP userUPP) { return (*userUPP)(control, action); }
#else
    #define NewControlUserPaneFocusUPP(userRoutine) ((ControlUserPaneFocusUPP)userRoutine)
    #define DisposeControlUserPaneFocusUPP(userUPP)
    #define InvokeControlUserPaneFocusUPP(control, action, userUPP) (*userUPP)(control, action)
#endif

#if !__LP64__

/// Makes a group box whose title is a pop-up button over the menu with an ID.
extern OSStatus CreatePopupGroupBoxControl(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HICONTAINERVIEWS__ */
