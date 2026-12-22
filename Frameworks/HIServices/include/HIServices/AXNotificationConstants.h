#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>

#define kAXMainWindowChangedNotification CFSTR("AXMainWindowChanged")
#define kAXFocusedWindowChangedNotification CFSTR("AXFocusedWindowChanged")
#define kAXFocusedUIElementChangedNotification CFSTR("AXFocusedUIElementChanged")
#define kAXApplicationActivatedNotification CFSTR("AXApplicationActivated")
#define kAXApplicationDeactivatedNotification CFSTR("AXApplicationDeactivated")
#define kAXApplicationHiddenNotification CFSTR("AXApplicationHidden")
#define kAXApplicationShownNotification CFSTR("AXApplicationShown")
#define kAXWindowCreatedNotification CFSTR("AXWindowCreated")
#define kAXWindowMovedNotification CFSTR("AXWindowMoved")
#define kAXWindowResizedNotification CFSTR("AXWindowResized")
#define kAXWindowMiniaturizedNotification CFSTR("AXWindowMiniaturized")
#define kAXWindowDeminiaturizedNotification CFSTR("AXWindowDeminiaturized")
#define kAXDrawerCreatedNotification CFSTR("AXDrawerCreated")
#define kAXSheetCreatedNotification CFSTR("AXSheetCreated")
#define kAXHelpTagCreatedNotification CFSTR("AXHelpTagCreated")
#define kAXValueChangedNotification CFSTR("AXValueChanged")
#define kAXUIElementDestroyedNotification CFSTR("AXUIElementDestroyed")
#define kAXElementBusyChangedNotification CFSTR("AXElementBusyChanged")
#define kAXMenuOpenedNotification CFSTR("AXMenuOpened")
#define kAXMenuClosedNotification CFSTR("AXMenuClosed")
#define kAXMenuItemSelectedNotification CFSTR("AXMenuItemSelected")
#define kAXRowCountChangedNotification CFSTR("AXRowCountChanged")
#define kAXRowExpandedNotification CFSTR("AXRowExpanded")
#define kAXRowCollapsedNotification CFSTR("AXRowCollapsed")
#define kAXSelectedCellsChangedNotification CFSTR("AXSelectedCellsChanged")
#define kAXUnitsChangedNotification CFSTR("AXUnitsChanged")
#define kAXSelectedChildrenMovedNotification CFSTR("AXSelectedChildrenMoved")
#define kAXSelectedChildrenChangedNotification CFSTR("AXSelectedChildrenChanged")
#define kAXResizedNotification CFSTR("AXResized")
#define kAXMovedNotification CFSTR("AXMoved")
#define kAXCreatedNotification CFSTR("AXCreated")
#define kAXSelectedRowsChangedNotification CFSTR("AXSelectedRowsChanged")
#define kAXSelectedColumnsChangedNotification CFSTR("AXSelectedColumnsChanged")
#define kAXSelectedTextChangedNotification CFSTR("AXSelectedTextChanged")
#define kAXTitleChangedNotification CFSTR("AXTitleChanged")
#define kAXLayoutChangedNotification CFSTR("AXLayoutChanged")
#define kAXAnnouncementRequestedNotification CFSTR("AXAnnouncementRequested")
#define kAXUIElementsKey CFSTR("AXUIElementsKey")
#define kAXPriorityKey CFSTR("AXPriorityKey")
#define kAXAnnouncementKey CFSTR("AXAnnouncementKey")
#define kAXUIElementTitleKey CFSTR("AXUIElementTitleKey")

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) AXPriority : CFIndex;
typedef enum AXPriority AXPriority;

enum API_AVAILABLE(macos(10.9)) AXPriority : CFIndex {
    kAXPriorityLow = 10,
    kAXPriorityMedium = 50,
    kAXPriorityHigh = 90
};
#else
typedef CFIndex AXPriority;

enum API_AVAILABLE(macos(10.9)) {
    kAXPriorityLow = 10,
    kAXPriorityMedium = 50,
    kAXPriorityHigh = 90
};
#endif

#ifdef __cplusplus
}
#endif
