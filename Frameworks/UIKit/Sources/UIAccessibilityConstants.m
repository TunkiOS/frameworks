#import <UIKit/UIKit.h>

// Accessibility trait and notification values, as the system exports them;
// read from Mac Catalyst 27.0 by symbol (Constants.tsv).

const UIAccessibilityTraits UIAccessibilityTraitAdjustable = 4096;
const UIAccessibilityTraits UIAccessibilityTraitAllowsDirectInteraction = 8192;
const UIAccessibilityTraits UIAccessibilityTraitButton = 1;
const UIAccessibilityTraits UIAccessibilityTraitCausesPageTurn = 16384;
const UIAccessibilityTraits UIAccessibilityTraitHeader = 65536;
const UIAccessibilityTraits UIAccessibilityTraitImage = 4;
const UIAccessibilityTraits UIAccessibilityTraitKeyboardKey = 32;
const UIAccessibilityTraits UIAccessibilityTraitLink = 2;
const UIAccessibilityTraits UIAccessibilityTraitNone = 0;
const UIAccessibilityTraits UIAccessibilityTraitNotEnabled = 256;
const UIAccessibilityTraits UIAccessibilityTraitPlaysSound = 16;
const UIAccessibilityTraits UIAccessibilityTraitSearchField = 1024;
const UIAccessibilityTraits UIAccessibilityTraitSelected = 8;
const UIAccessibilityTraits UIAccessibilityTraitStartsMediaSession = 2048;
const UIAccessibilityTraits UIAccessibilityTraitStaticText = 64;
const UIAccessibilityTraits UIAccessibilityTraitSummaryElement = 128;
const UIAccessibilityTraits UIAccessibilityTraitSupportsZoom = 70368744177664;
const UIAccessibilityTraits UIAccessibilityTraitTabBar = 32768;
const UIAccessibilityTraits UIAccessibilityTraitToggleButton = 9007199254740992;
const UIAccessibilityTraits UIAccessibilityTraitUpdatesFrequently = 512;

const UIAccessibilityNotifications UIAccessibilityAnnouncementNotification = 1008;
const UIAccessibilityNotifications UIAccessibilityLayoutChangedNotification = 1001;
const UIAccessibilityNotifications UIAccessibilityPageScrolledNotification = 1009;
const UIAccessibilityNotifications UIAccessibilityPauseAssistiveTechnologyNotification = 1033;
const UIAccessibilityNotifications UIAccessibilityResumeAssistiveTechnologyNotification = 1034;
const UIAccessibilityNotifications UIAccessibilityScreenChangedNotification = 1000;
