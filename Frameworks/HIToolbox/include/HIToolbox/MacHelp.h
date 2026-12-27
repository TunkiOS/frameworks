/// The Help Manager: help tags for controls, windows and menus.
#ifndef __MACHELP__
#define __MACHELP__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/Dialogs.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Mac help version.
    kMacHelpVersion = 0x0003
};

/// Constants.
enum {
    /// HM help menu ID.
    kHMHelpMenuID = -16490
};

/// The HM content request type.
typedef SInt16 HMContentRequest;

/// HM values.
enum {
    /// HM: supply content.
    kHMSupplyContent = 0,
    /// HM: dispose content.
    kHMDisposeContent = 1
};

/// The HM content type type.
typedef UInt32 HMContentType;

/// Constants.
enum {
    /// HM no content.
    kHMNoContent = 'none',
    /// HMCF string content.
    kHMCFStringContent = 'cfst',
    /// HMCF string localized content.
    kHMCFStringLocalizedContent = 'cfsl',
    /// HM pascal str content.
    kHMPascalStrContent = 'pstr',
    /// HM text res content.
    kHMTextResContent = 'text',
    /// HMTE handle content.
    kHMTEHandleContent = 'txth',
    /// HM string res content.
    kHMStringResContent = 'str#',
    /// HM str res content.
    kHMStrResContent = 'str '
};

/// The HM tag display side type.
typedef SInt16 HMTagDisplaySide;

/// HM values.
enum {
    /// HM: default side.
    kHMDefaultSide = 0,
    /// HM: outside top script aligned.
    kHMOutsideTopScriptAligned = 1,
    /// HM: outside left center aligned.
    kHMOutsideLeftCenterAligned = 2,
    /// HM: outside bottom script aligned.
    kHMOutsideBottomScriptAligned = 3,
    /// HM: outside right center aligned.
    kHMOutsideRightCenterAligned = 4,
    /// HM: outside top left aligned.
    kHMOutsideTopLeftAligned = 5,
    /// HM: outside top right aligned.
    kHMOutsideTopRightAligned = 6,
    /// HM: outside left top aligned.
    kHMOutsideLeftTopAligned = 7,
    /// HM: outside left bottom aligned.
    kHMOutsideLeftBottomAligned = 8,
    /// HM: outside bottom left aligned.
    kHMOutsideBottomLeftAligned = 9,
    /// HM: outside bottom right aligned.
    kHMOutsideBottomRightAligned = 10,
    /// HM: outside right top aligned.
    kHMOutsideRightTopAligned = 11,
    /// HM: outside right bottom aligned.
    kHMOutsideRightBottomAligned = 12,
    /// HM: outside top center aligned.
    kHMOutsideTopCenterAligned = 13,
    /// HM: outside bottom center aligned.
    kHMOutsideBottomCenterAligned = 14,
    /// HM: inside right center aligned.
    kHMInsideRightCenterAligned = 15,
    /// HM: inside left center aligned.
    kHMInsideLeftCenterAligned = 16,
    /// HM: inside bottom center aligned.
    kHMInsideBottomCenterAligned = 17,
    /// HM: inside top center aligned.
    kHMInsideTopCenterAligned = 18,
    /// HM: inside top left corner.
    kHMInsideTopLeftCorner = 19,
    /// HM: inside top right corner.
    kHMInsideTopRightCorner = 20,
    /// HM: inside bottom left corner.
    kHMInsideBottomLeftCorner = 21,
    /// HM: inside bottom right corner.
    kHMInsideBottomRightCorner = 22,
    /// HM: absolute center aligned.
    kHMAbsoluteCenterAligned = 23
};

/// HM values.
enum {
    /// HM: top side.
    kHMTopSide = kHMOutsideTopScriptAligned,
    /// HM: left side.
    kHMLeftSide = kHMOutsideLeftCenterAligned,
    /// HM: bottom side.
    kHMBottomSide = kHMOutsideBottomScriptAligned,
    /// HM: right side.
    kHMRightSide = kHMOutsideRightCenterAligned,
    /// HM: top left corner.
    kHMTopLeftCorner = kHMOutsideTopLeftAligned,
    /// HM: top right corner.
    kHMTopRightCorner = kHMOutsideTopRightAligned,
    /// HM: left top corner.
    kHMLeftTopCorner = kHMOutsideLeftTopAligned,
    /// HM: left bottom corner.
    kHMLeftBottomCorner = kHMOutsideLeftBottomAligned,
    /// HM: bottom left corner.
    kHMBottomLeftCorner = kHMOutsideBottomLeftAligned,
    /// HM: bottom right corner.
    kHMBottomRightCorner = kHMOutsideBottomRightAligned,
    /// HM: right top corner.
    kHMRightTopCorner = kHMOutsideRightTopAligned,
    /// HM: right bottom corner.
    kHMRightBottomCorner = kHMOutsideRightBottomAligned
};

/// The HM content provided type type.
typedef SInt16 HMContentProvidedType;

/// HM content values.
enum {
    /// HM content: provided.
    kHMContentProvided = 0,
    /// HM content: not provided.
    kHMContentNotProvided = 1,
    /// HM content: not provided dont propagate.
    kHMContentNotProvidedDontPropagate = 2
};

/// HM values.
enum {
    /// HM: minimum content index.
    kHMMinimumContentIndex = 0,
    /// HM: maximum content index.
    kHMMaximumContentIndex = 1
};

/// Err HM illegal content for values.
enum {
    /// Err HM illegal content for: minimum state.
    errHMIllegalContentForMinimumState = -10980,
    /// Err HM illegal content for: maximum state.
    errHMIllegalContentForMaximumState = -10981
};

/// Constants.
enum {
    /// HM illegal content for minimum state.
    kHMIllegalContentForMinimumState = errHMIllegalContentForMinimumState
};

/// Constants.
enum {
    /// Help tag event handler tag.
    kHelpTagEventHandlerTag = 'hevt'
};

/// The layout of an HM string res type.
struct HMStringResType {
    /// Hmm res ID.
    short hmmResID;
    /// Hmm index.
    short hmmIndex;
};

/// The HM string res type record.
typedef struct HMStringResType HMStringResType;

/// The layout of an HM help content.
struct HMHelpContent {
    /// Content type.
    HMContentType contentType;
    union {
        /// Tag CF string.
        CFStringRef tagCFString;
        /// Tag string.
        Str255 tagString;
        /// Tag string res.
        HMStringResType tagStringRes;
        /// Tag TE handle.
        TEHandle tagTEHandle;
        /// Tag text res.
        SInt16 tagTextRes;
        /// Tag str res.
        SInt16 tagStrRes;
    /// U.
    } u;
};

/// The HM help content record.
typedef struct HMHelpContent HMHelpContent;

/// The layout of an HM help content rec.
struct HMHelpContentRec {
    /// Version.
    SInt32 version;
    /// Abs hot rect.
    Rect absHotRect;
    /// Tag side.
    HMTagDisplaySide tagSide;
    /// Content.
    HMHelpContent content[2];
};

/// The HM help content rec record.
typedef struct HMHelpContentRec HMHelpContentRec;

/// A pointer to a HM help content.
typedef HMHelpContentRec *HMHelpContentPtr;

/// The callback signature for HM control content.
typedef OSStatus (*HMControlContentProcPtr)(ControlRef inControl, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent);

/// The callback signature for HM window content.
typedef OSStatus (*HMWindowContentProcPtr)(WindowRef inWindow, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent);

/// The callback signature for HM menu title content.
typedef OSStatus (*HMMenuTitleContentProcPtr)(MenuRef inMenu, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent);

/// The callback signature for HM menu item content.
typedef OSStatus (*HMMenuItemContentProcPtr)(const MenuTrackingData *inTrackingData, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent);

/// A universal procedure pointer to an HM control content callback.
typedef HMControlContentProcPtr HMControlContentUPP;

/// A universal procedure pointer to an HM window content callback.
typedef HMWindowContentProcPtr HMWindowContentUPP;

/// A universal procedure pointer to an HM menu title content callback.
typedef HMMenuTitleContentProcPtr HMMenuTitleContentUPP;

/// A universal procedure pointer to an HM menu item content callback.
typedef HMMenuItemContentProcPtr HMMenuItemContentUPP;

/// Wraps a procedure as an HM control content UPP.
extern HMControlContentUPP NewHMControlContentUPP(HMControlContentProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an HM window content UPP.
extern HMWindowContentUPP NewHMWindowContentUPP(HMWindowContentProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an HM menu title content UPP.
extern HMMenuTitleContentUPP NewHMMenuTitleContentUPP(HMMenuTitleContentProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an HM menu item content UPP.
extern HMMenuItemContentUPP NewHMMenuItemContentUPP(HMMenuItemContentProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an HM control content UPP.
extern void DisposeHMControlContentUPP(HMControlContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an HM window content UPP.
extern void DisposeHMWindowContentUPP(HMWindowContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an HM menu title content UPP.
extern void DisposeHMMenuTitleContentUPP(HMMenuTitleContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an HM menu item content UPP.
extern void DisposeHMMenuItemContentUPP(HMMenuItemContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an HM control content UPP wraps.
extern OSStatus InvokeHMControlContentUPP(ControlRef inControl, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMControlContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an HM window content UPP wraps.
extern OSStatus InvokeHMWindowContentUPP(WindowRef inWindow, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMWindowContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an HM menu title content UPP wraps.
extern OSStatus InvokeHMMenuTitleContentUPP(MenuRef inMenu, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuTitleContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an HM menu item content UPP wraps.
extern OSStatus InvokeHMMenuItemContentUPP(const MenuTrackingData *inTrackingData, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuItemContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the HM control content UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HMControlContentUPP NewHMControlContentUPP(HMControlContentProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHMControlContentUPP(HMControlContentUPP) { }
    inline OSStatus InvokeHMControlContentUPP(ControlRef inControl, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMControlContentUPP userUPP) { return (*userUPP)(inControl, inGlobalMouse, inRequest, outContentProvided, ioHelpContent); }
#else
    #define NewHMControlContentUPP(userRoutine) ((HMControlContentUPP)userRoutine)
    #define DisposeHMControlContentUPP(userUPP)
    #define InvokeHMControlContentUPP(inControl, inGlobalMouse, inRequest, outContentProvided, ioHelpContent, userUPP) (*userUPP)(inControl, inGlobalMouse, inRequest, outContentProvided, ioHelpContent)
#endif

/// Inline and macro forms of the HM window content UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HMWindowContentUPP NewHMWindowContentUPP(HMWindowContentProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHMWindowContentUPP(HMWindowContentUPP) { }
    inline OSStatus InvokeHMWindowContentUPP(WindowRef inWindow, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMWindowContentUPP userUPP) { return (*userUPP)(inWindow, inGlobalMouse, inRequest, outContentProvided, ioHelpContent); }
#else
    #define NewHMWindowContentUPP(userRoutine) ((HMWindowContentUPP)userRoutine)
    #define DisposeHMWindowContentUPP(userUPP)
    #define InvokeHMWindowContentUPP(inWindow, inGlobalMouse, inRequest, outContentProvided, ioHelpContent, userUPP) (*userUPP)(inWindow, inGlobalMouse, inRequest, outContentProvided, ioHelpContent)
#endif

/// Inline and macro forms of the HM menu title content UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HMMenuTitleContentUPP NewHMMenuTitleContentUPP(HMMenuTitleContentProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHMMenuTitleContentUPP(HMMenuTitleContentUPP) { }
    inline OSStatus InvokeHMMenuTitleContentUPP(MenuRef inMenu, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuTitleContentUPP userUPP) { return (*userUPP)(inMenu, inRequest, outContentProvided, ioHelpContent); }
#else
    #define NewHMMenuTitleContentUPP(userRoutine) ((HMMenuTitleContentUPP)userRoutine)
    #define DisposeHMMenuTitleContentUPP(userUPP)
    #define InvokeHMMenuTitleContentUPP(inMenu, inRequest, outContentProvided, ioHelpContent, userUPP) (*userUPP)(inMenu, inRequest, outContentProvided, ioHelpContent)
#endif

/// Inline and macro forms of the HM menu item content UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HMMenuItemContentUPP NewHMMenuItemContentUPP(HMMenuItemContentProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHMMenuItemContentUPP(HMMenuItemContentUPP) { }
    inline OSStatus InvokeHMMenuItemContentUPP(const MenuTrackingData *inTrackingData, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuItemContentUPP userUPP) { return (*userUPP)(inTrackingData, inRequest, outContentProvided, ioHelpContent); }
#else
    #define NewHMMenuItemContentUPP(userRoutine) ((HMMenuItemContentUPP)userRoutine)
    #define DisposeHMMenuItemContentUPP(userUPP)
    #define InvokeHMMenuItemContentUPP(inTrackingData, inRequest, outContentProvided, ioHelpContent, userUPP) (*userUPP)(inTrackingData, inRequest, outContentProvided, ioHelpContent)
#endif

/// HM hide tag values.
enum {
    /// HM hide tag: fade.
    kHMHideTagFade = 1 << 0,
    /// HM hide tag: immediately.
    kHMHideTagImmediately = 1 << 1
};

#if !__LP64__

// The Help Manager's help tags of the 32-bit Toolbox.

/// Gives a control the help tag it is to show.
extern OSStatus HMSetControlHelpContent(ControlRef inControl, const HMHelpContentRec *inContent);

/// Reads the help tag a control was given.
extern OSStatus HMGetControlHelpContent(ControlRef inControl, HMHelpContentRec *outContent);

/// Gives a window the help tag it is to show.
extern OSStatus HMSetWindowHelpContent(WindowRef inWindow, const HMHelpContentRec *inContent);

/// Reads the help tag a window was given.
extern OSStatus HMGetWindowHelpContent(WindowRef inWindow, HMHelpContentRec *outContent);

/// Gives a menu item, or the menu's title for item 0, its help tag.
extern OSStatus HMSetMenuItemHelpContent(MenuRef inMenu, MenuItemIndex inItem, const HMHelpContentRec *inContent);

/// Reads the help tag of a menu item or title.
extern OSStatus HMGetMenuItemHelpContent(MenuRef inMenu, MenuItemIndex inItem, HMHelpContentRec *outContent);

/// Names the procedure that supplies a control's help tag when it is wanted.
extern OSStatus HMInstallControlContentCallback(ControlRef inControl, HMControlContentUPP inContentUPP);

/// Names the procedure that supplies a window's help tag when it is wanted.
extern OSStatus HMInstallWindowContentCallback(WindowRef inWindow, HMWindowContentUPP inContentUPP);

/// Names the procedure that supplies a menu title's help tag when it is wanted.
extern OSStatus HMInstallMenuTitleContentCallback(MenuRef inMenu, HMMenuTitleContentUPP inContentUPP);

/// Names the procedure that supplies the help tags of a menu's items.
extern OSStatus HMInstallMenuItemContentCallback(MenuRef inMenu, HMMenuItemContentUPP inContentUPP);

/// Reads a control's help tag procedure.
extern OSStatus HMGetControlContentCallback(ControlRef inControl, HMControlContentUPP *outContentUPP);

/// Reads a window's help tag procedure.
extern OSStatus HMGetWindowContentCallback(WindowRef inWindow, HMWindowContentUPP *outContentUPP);

/// Reads a menu title's help tag procedure.
extern OSStatus HMGetMenuTitleContentCallback(MenuRef inMenu, HMMenuTitleContentUPP *outContentUPP);

/// Reads the help tag procedure of a menu's items.
extern OSStatus HMGetMenuItemContentCallback(MenuRef inMenu, HMMenuItemContentUPP *outContentUPP);

/// Whether help tags are on.
extern Boolean HMAreHelpTagsDisplayed(void);

/// Turns help tags on or off for the program.
extern OSStatus HMSetHelpTagsDisplayed(Boolean inDisplayTags);

/// Sets how long the mouse rests before a tag shows.
extern OSStatus HMSetTagDelay(Duration inDelay);

/// Reads how long the mouse rests before a tag shows.
extern OSStatus HMGetTagDelay(Duration *outDelay);

/// Puts a help tag up.
extern OSStatus HMDisplayTag(const HMHelpContentRec *inContent);

/// Takes the help tag down.
extern OSStatus HMHideTag(void);

/// Takes the help tag down, fading or at once.
extern OSStatus HMHideTagWithOptions(OptionBits inOptions);

/// Gets the Help menu, for a program to add its items to.
extern OSStatus HMGetHelpMenu(MenuRef *outHelpMenu, MenuItemIndex *outFirstCustomItemIndex);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __MACHELP__ */
