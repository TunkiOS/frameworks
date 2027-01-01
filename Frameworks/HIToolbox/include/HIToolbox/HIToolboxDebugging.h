/// Routines that print HIToolbox objects for debugging.
#ifndef __HITOOLBOXDEBUGGING__
#define __HITOOLBOXDEBUGGING__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Dialogs.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Performs the debug print main event queue operation.
extern void DebugPrintMainEventQueue(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Performs the debug print event operation.
extern void DebugPrintEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

#if !__LP64__

/// Turns the tracing of marked events on or off.
extern void DebugSetEventTraceEnabled(Boolean inEnabled);

/// Marks or unmarks a class and kind of event for tracing.
extern void DebugTraceEvent(OSType inEventClass, UInt32 inEventKind, Boolean inTrace);

/// Marks or unmarks an event for tracing by its name.
extern void DebugTraceEventByName(const char *eventName, Boolean inTrace);

/// Prints whether tracing is on and which events are marked.
extern void DebugPrintTracedEvents(void);

/// Prints the events in a queue.
extern void DebugPrintEventQueue(EventQueueRef inQueue);

/// Prints a control.
extern void DebugPrintControl(ControlRef inControl);

/// Prints a window's controls, each under the one it is embedded in.
extern void DebugPrintControlHierarchy(WindowRef inWindow);

/// Prints a dialog and its items.
extern void DebugPrintDialogInfo(DialogRef inDialog);

/// Prints a window.
extern void DebugPrintWindow(WindowRef windowRef);

/// Prints a window group, its windows and the groups in it, on standard output.
extern void DebugPrintWindowGroup(WindowGroupRef inGroup);

/// Prints every window group, from the root.
extern void DebugPrintAllWindowGroups(void);

/// Prints the window list on standard output.
extern void DebugPrintWindowList(void);

/// Flashes a window's visible region.
extern void DebugFlashWindowVisRgn(WindowRef windowRef);

/// Flashes a window's update region.
extern void DebugFlashWindowUpdateRgn(WindowRef inWindow);

/// Flashes what a window is about to draw again.
extern OSStatus HIViewFlashDirtyArea(WindowRef inWindow);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HITOOLBOXDEBUGGING__ */
