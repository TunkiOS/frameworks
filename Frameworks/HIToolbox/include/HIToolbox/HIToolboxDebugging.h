/// Routines that print HIToolbox objects for debugging.
#ifndef __HITOOLBOXDEBUGGING__
#define __HITOOLBOXDEBUGGING__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Dialogs.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Performs the debug print main event queue operation.
extern void DebugPrintMainEventQueue(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Performs the debug print event operation.
extern void DebugPrintEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

#ifdef __cplusplus
}
#endif

#endif /* __HITOOLBOXDEBUGGING__ */
