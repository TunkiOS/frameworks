/// The tabbed view.
#ifndef __HITABBEDVIEW__
#define __HITABBEDVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Control tab values.
enum {
    /// Control tab: large proc.
    kControlTabLargeProc = 128,
    /// Control tab: small proc.
    kControlTabSmallProc = 129,
    /// Control tab: large north proc.
    kControlTabLargeNorthProc = 128,
    /// Control tab: small north proc.
    kControlTabSmallNorthProc = 129,
    /// Control tab: large south proc.
    kControlTabLargeSouthProc = 130,
    /// Control tab: small south proc.
    kControlTabSmallSouthProc = 131,
    /// Control tab: large east proc.
    kControlTabLargeEastProc = 132,
    /// Control tab: small east proc.
    kControlTabSmallEastProc = 133,
    /// Control tab: large west proc.
    kControlTabLargeWestProc = 134,
    /// Control tab: small west proc.
    kControlTabSmallWestProc = 135
};

/// The control tab direction type.
typedef UInt16 ControlTabDirection;

/// Control tab direction values.
enum {
    /// Control tab direction: north.
    kControlTabDirectionNorth = 0,
    /// Control tab direction: south.
    kControlTabDirectionSouth = 1,
    /// Control tab direction: east.
    kControlTabDirectionEast = 2,
    /// Control tab direction: west.
    kControlTabDirectionWest = 3
};

/// The control tab size type.
typedef UInt16 ControlTabSize;

/// Control tab size values.
enum {
    /// Control tab size: large.
    kControlTabSizeLarge = kControlSizeNormal,
    /// Control tab size: small.
    kControlTabSizeSmall = kControlSizeSmall,
    /// Control tab size: mini.
    kControlTabSizeMini = kControlSizeMini
};

/// The layout of a control tab entry.
struct ControlTabEntry {
    /// Icon.
    ControlButtonContentInfo *icon;
    /// Name.
    CFStringRef name;
    /// Enabled.
    Boolean enabled;
};

/// The control tab entry record.
typedef struct ControlTabEntry ControlTabEntry;

/// Constants.
enum {
    /// Control kind tabs.
    kControlKindTabs = 'tabs'
};

/// The HIObject class identifier of the HI tabbed view.
#define kHITabbedViewClassID CFSTR ("com.apple.HITabbedView")

/// Control tab values.
enum {
    /// Control tab: content rect tag.
    kControlTabContentRectTag = 'rect',
    /// Control tab: enabled flag tag.
    kControlTabEnabledFlagTag = 'enab',
    /// Control tab: font style tag.
    kControlTabFontStyleTag = kControlFontStyleTag,
    /// Control tab: info tag.
    kControlTabInfoTag = 'tabi',
    /// Control tab: image content tag.
    kControlTabImageContentTag = kControlContentTag
};

/// Control tab info version values.
enum {
    /// Control tab info version: zero.
    kControlTabInfoVersionZero = 0,
    /// Control tab info version: one.
    kControlTabInfoVersionOne = 1
};

/// The layout of a control tab info rec.
struct ControlTabInfoRec {
    /// Version.
    SInt16 version;
    /// Icon suite ID.
    SInt16 iconSuiteID;
    /// Name.
    Str255 name;
};

/// The control tab info rec record.
typedef struct ControlTabInfoRec ControlTabInfoRec;

/// The layout of a control tab info rec v 1.
struct ControlTabInfoRecV1 {
    /// Version.
    SInt16 version;
    /// Icon suite ID.
    SInt16 iconSuiteID;
    /// Name.
    CFStringRef name;
};

/// The control tab info rec v 1 record.
typedef struct ControlTabInfoRecV1 ControlTabInfoRecV1;

/// Constants.
enum {
    /// Control tab list res type.
    kControlTabListResType = 'tab#'
};

#pragma pack(pop)

#if !__LP64__

// The tabs control for 32-bit programs.

/// Makes a tabs control.
extern OSStatus CreateTabsControl(WindowRef window, const Rect *boundsRect, ControlTabSize size, ControlTabDirection direction, UInt16 numTabs, const ControlTabEntry *tabArray, ControlRef *outControl);

/// Reads where the controls of a tabs control's front tab go.
extern OSErr GetTabContentRect(ControlRef inTabControl, Rect *outContentRect);

/// Lets one tab of a tabs control answer clicks or not.
extern OSErr SetTabEnabled(ControlRef inTabControl, SInt16 inTabToHilite, Boolean inEnabled);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HITABBEDVIEW__ */
