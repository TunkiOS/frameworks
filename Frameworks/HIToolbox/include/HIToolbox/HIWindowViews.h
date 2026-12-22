/// Views that window frames use, such as the grow box.
#ifndef __HIWINDOWVIEWS__
#define __HIWINDOWVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// HI view window content ID.
extern const HIViewID kHIViewWindowContentID AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// HI view window close box ID.
extern const HIViewID kHIViewWindowCloseBoxID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window collapse box ID.
extern const HIViewID kHIViewWindowCollapseBoxID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window zoom box ID.
extern const HIViewID kHIViewWindowZoomBoxID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window toolbar button ID.
extern const HIViewID kHIViewWindowToolbarButtonID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window title ID.
extern const HIViewID kHIViewWindowTitleID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window toolbar ID.
extern const HIViewID kHIViewWindowToolbarID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI view window grow box ID.
extern const HIViewID kHIViewWindowGrowBoxID AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// HI window values.
enum {
    /// HI window: title bar part.
    kHIWindowTitleBarPart = 2,
    /// HI window: drag part.
    kHIWindowDragPart = 3,
    /// HI window: title proxy icon part.
    kHIWindowTitleProxyIconPart = 2
};

/// The HIObject class identifier of the HI grow box view.
#define kHIGrowBoxViewClassID CFSTR ("com.apple.higrowboxview")

/// Constants.
enum {
    /// Control kind HI grow box view.
    kControlKindHIGrowBoxView = 'grow'
};

#ifdef __cplusplus
}
#endif

#endif /* __HIWINDOWVIEWS__ */
