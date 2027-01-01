/// Application-wide state: the system UI mode, the dock tile and the toolbox version.
#ifndef __MACAPPLICATION__
#define __MACAPPLICATION__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/HIObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// HI toolbox version number.
extern const float kHIToolboxVersionNumber AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// HI toolbox version number 10_3.
#define kHIToolboxVersionNumber10_3 (145.0)

/// HI toolbox version number 10_3_2.
#define kHIToolboxVersionNumber10_3_2 (145.35)

/// HI toolbox version number 10_3_3.
#define kHIToolboxVersionNumber10_3_3 (145.38)

/// HI toolbox version number 10_3_4.
#define kHIToolboxVersionNumber10_3_4 (145.41)

/// HI toolbox version number 10_3_5.
#define kHIToolboxVersionNumber10_3_5 (145.43)

/// HI toolbox version number 10_3_9.
#define kHIToolboxVersionNumber10_3_9 (145.48)

/// HI toolbox version number 10_4.
#define kHIToolboxVersionNumber10_4 (219)

/// HI toolbox version number 10_4_1.
#define kHIToolboxVersionNumber10_4_1 (219.1)

/// HI toolbox version number 10_4_2.
#define kHIToolboxVersionNumber10_4_2 (220)

/// HI toolbox version number 10_4_2 sec update.
#define kHIToolboxVersionNumber10_4_2_SecUpdate (221)

/// HI toolbox version number 10_4_4.
#define kHIToolboxVersionNumber10_4_4 (222)

/// HI toolbox version number 10_4_4 intel.
#define kHIToolboxVersionNumber10_4_4_Intel (223)

/// HI toolbox version number 10_4_6.
#define kHIToolboxVersionNumber10_4_6 (225)

/// HI toolbox version number 10_4_7.
#define kHIToolboxVersionNumber10_4_7 (226)

/// HI toolbox version number 10_4_9.
#define kHIToolboxVersionNumber10_4_9 (227)

/// HI toolbox version number 10_5.
#define kHIToolboxVersionNumber10_5 (343)

/// HI toolbox version number 10_5_1.
#define kHIToolboxVersionNumber10_5_1 (343)

/// HI toolbox version number 10_5_2.
#define kHIToolboxVersionNumber10_5_2 (352)

/// HI toolbox version number 10_5_3.
#define kHIToolboxVersionNumber10_5_3 (352)

/// HI toolbox version number 10_5_4.
#define kHIToolboxVersionNumber10_5_4 (352)

/// HI toolbox version number 10_5_5.
#define kHIToolboxVersionNumber10_5_5 (352)

/// HI toolbox version number 10_5_6.
#define kHIToolboxVersionNumber10_5_6 (353)

/// HI toolbox version number 10_5_7.
#define kHIToolboxVersionNumber10_5_7 (353)

/// The HIObject class identifier of the HI application.
#define kHIApplicationClassID CFSTR ("com.apple.HIApplication")

/// UI mode values.
enum {
    /// UI mode: normal.
    kUIModeNormal = 0,
    /// UI mode: content suppressed.
    kUIModeContentSuppressed = 1,
    /// UI mode: content hidden.
    kUIModeContentHidden = 2,
    /// UI mode: all suppressed.
    kUIModeAllSuppressed = 4,
    /// UI mode: all hidden.
    kUIModeAllHidden = 3
};

/// The system UI mode type.
typedef UInt32 SystemUIMode;

/// UI option values.
enum {
    /// UI option: auto show menu bar.
    kUIOptionAutoShowMenuBar = 1 << 0,
    /// UI option: animate menu bar.
    kUIOptionAnimateMenuBar = 1 << 1,
    /// UI option: disable apple menu.
    kUIOptionDisableAppleMenu = 1 << 2,
    /// UI option: disable process switch.
    kUIOptionDisableProcessSwitch = 1 << 3,
    /// UI option: disable force quit.
    kUIOptionDisableForceQuit = 1 << 4,
    /// UI option: disable session terminate.
    kUIOptionDisableSessionTerminate = 1 << 5,
    /// UI option: disable hide.
    kUIOptionDisableHide = 1 << 6,
    /// UI option: disable menu bar transparency.
    kUIOptionDisableMenuBarTransparency = 1 << 9
};

/// The system UI options type.
typedef OptionBits SystemUIOptions;

/// Sets system UI mode.
extern OSStatus SetSystemUIMode(SystemUIMode inMode, SystemUIOptions inOptions) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets system UI mode.
extern void GetSystemUIMode(SystemUIMode *outMode, SystemUIOptions *outOptions) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets application text encoding.
extern TextEncoding GetApplicationTextEncoding(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// HI about box name key.
#define kHIAboutBoxNameKey CFSTR ("HIAboutBoxName")

/// HI about box version key.
#define kHIAboutBoxVersionKey CFSTR ("HIAboutBoxVersion")

/// HI about box copyright key.
#define kHIAboutBoxCopyrightKey CFSTR ("HIAboutBoxCopyright")

/// HI about box description key.
#define kHIAboutBoxDescriptionKey CFSTR ("HIAboutBoxDescription")

/// HI about box string file key.
#define kHIAboutBoxStringFileKey CFSTR ("HIAboutBoxStringFile")

/// Searches window show (HI).
extern OSStatus HISearchWindowShow(CFStringRef inSearchString, OptionBits inFlags) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Shows the HI dictionary window.
extern void HIDictionaryWindowShow(DCSDictionaryRef dictionary, CFTypeRef textString, CFRange selectionRange, CTFontRef textFont, CGPoint textOrigin, Boolean verticalText, const CGAffineTransform *viewTransform) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

#if !__LP64__

/// The focused window, or the frontmost modal one if asked to consider it.
extern WindowRef HIApplicationGetFocus(Boolean inConsideringModalFocus);

/// Sets the menu of the application's Dock tile, or with NULL takes it away.
extern OSStatus SetApplicationDockTileMenu(MenuRef inMenu);

/// The menu of the application's Dock tile, or NULL.
extern MenuRef GetApplicationDockTileMenu(void);

/// Gives a port to draw the application's Dock tile in, or NULL while it is being drawn.
extern CGrafPtr BeginQDContextForApplicationDockTile(void);

/// Ends drawing the application's Dock tile and frees the port.
extern void EndQDContextForApplicationDockTile(CGrafPtr inContext);

/// Shows a window about the application: its own strings, or those a dictionary or a strings file it names gives.
extern OSStatus HIAboutBox(CFDictionaryRef inOptions);

/// The script the application's text is in.
extern ScriptCode GetApplicationScript(void);

#endif /* !__LP64__ */

#if !__LP64__
/// The application's object, whose event target is the application's.
extern HIObjectRef HIApplicationGetCurrent(void);

/// Makes an image the application's Dock tile, in place of its icon.
extern OSStatus SetApplicationDockTileImage(CGImageRef inImage);

/// Puts an image over the application's Dock tile, as a badge is.
extern OSStatus OverlayApplicationDockTileImage(CGImageRef inImage);

/// Makes the application's Dock tile its icon again.
extern OSStatus RestoreApplicationDockTileImage(void);

/// Locks the application's Dock tile and gives a context to draw in it, 128 by 128. NULL while it is locked.
extern CGContextRef BeginCGContextForApplicationDockTile(void);

/// The same as BeginCGContextForApplicationDockTile, with the size to draw in, in the context's own pixels.
extern CGContextRef HIApplicationCreateDockTileContext(HISize *outContextSize);

/// Ends the drawing of the application's Dock tile, and the context with it.
extern void EndCGContextForApplicationDockTile(CGContextRef inContext);

/// Makes an image of a pixel map, with another of the same size as its mask, which the caller releases.
extern OSStatus CreateCGImageFromPixMaps(PixMapHandle inImage, PixMapHandle inMask, CGImageRef *outImage);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __MACAPPLICATION__ */
