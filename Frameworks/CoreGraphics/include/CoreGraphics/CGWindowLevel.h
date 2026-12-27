#pragma once
#include <CoreGraphics/CGBase.h>
#include <stdint.h>

/// A window's stacking level: windows at a higher level are in front of those at a lower one.
typedef int32_t CGWindowLevel;

/// The levels that the system gives a purpose.
typedef CF_ENUM(int32_t, CGWindowLevelKey) {
    kCGBaseWindowLevelKey CF_SWIFT_NAME(baseWindow) = 0,
    kCGMinimumWindowLevelKey CF_SWIFT_NAME(minimumWindow),
    kCGDesktopWindowLevelKey CF_SWIFT_NAME(desktopWindow),
    kCGBackstopMenuLevelKey CF_SWIFT_NAME(backstopMenu),
    kCGNormalWindowLevelKey CF_SWIFT_NAME(normalWindow),
    kCGFloatingWindowLevelKey CF_SWIFT_NAME(floatingWindow),
    kCGTornOffMenuWindowLevelKey CF_SWIFT_NAME(tornOffMenuWindow),
    kCGDockWindowLevelKey CF_SWIFT_NAME(dockWindow),
    kCGMainMenuWindowLevelKey CF_SWIFT_NAME(mainMenuWindow),
    kCGStatusWindowLevelKey CF_SWIFT_NAME(statusWindow),
    kCGModalPanelWindowLevelKey CF_SWIFT_NAME(modalPanelWindow),
    kCGPopUpMenuWindowLevelKey CF_SWIFT_NAME(popUpMenuWindow),
    kCGDraggingWindowLevelKey CF_SWIFT_NAME(draggingWindow),
    kCGScreenSaverWindowLevelKey CF_SWIFT_NAME(screenSaverWindow),
    kCGMaximumWindowLevelKey CF_SWIFT_NAME(maximumWindow),
    kCGOverlayWindowLevelKey CF_SWIFT_NAME(overlayWindow),
    kCGHelpWindowLevelKey CF_SWIFT_NAME(helpWindow),
    kCGUtilityWindowLevelKey CF_SWIFT_NAME(utilityWindow),
    kCGDesktopIconWindowLevelKey CF_SWIFT_NAME(desktopIconWindow),
    kCGCursorWindowLevelKey CF_SWIFT_NAME(cursorWindow),
    kCGAssistiveTechHighWindowLevelKey CF_SWIFT_NAME(assistiveTechHighWindow),
    kCGNumberOfWindowLevelKeys
};
