#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDefaultColorPickerWidth = 383,
    kDefaultColorPickerHeight = 238
};
typedef SInt16 DialogPlacementSpec;

enum {
    kAtSpecifiedOrigin = 0,
    kDeepestColorScreen = 1,
    kCenterOnMainScreen = 2
};

enum {
    kColorPickerDialogIsMoveable = 1,
    kColorPickerDialogIsModal = 2,
    kColorPickerCanModifyPalette = 4,
    kColorPickerCanAnimatePalette = 8,
    kColorPickerAppIsColorSyncAware = 16,
    kColorPickerInSystemDialog = 32,
    kColorPickerInApplicationDialog = 64,
    kColorPickerInPickerDialog = 128,
    kColorPickerDetachedFromChoices = 256,
    kColorPickerCallColorProcLive = 512
};

#pragma pack(push, 2)
struct NPMColor {
    CMProfileRef profile;
    CMColor color;
};
#pragma pack(pop)
typedef struct NPMColor NPMColor;
typedef NPMColor *NPMColorPtr;
struct OpaquePicker;
typedef struct OpaquePicker *Picker;
typedef Picker picker;

struct PickerMenuItemInfo {
    SInt16 editMenuID;
    SInt16 cutItem;
    SInt16 copyItem;
    SInt16 pasteItem;
    SInt16 clearItem;
    SInt16 undoItem;
};
typedef struct PickerMenuItemInfo PickerMenuItemInfo;
typedef void (*NColorChangedProcPtr)(SRefCon, NPMColor *);
typedef NColorChangedProcPtr NColorChangedUPP;
extern NColorChangedUPP NewNColorChangedUPP(NColorChangedProcPtr userRoutine);
extern void DisposeNColorChangedUPP(NColorChangedUPP userUPP);
extern void InvokeNColorChangedUPP(SRefCon userData, NPMColor *newColor, NColorChangedUPP userUPP);
typedef void *ColorChangedUPP;
typedef void *UserEventUPP;

#pragma pack(push, 2)
struct NColorPickerInfo {
    NPMColor theColor;
    CMProfileRef dstProfile;
    UInt32 flags;
    DialogPlacementSpec placeWhere;
    Point dialogOrigin;
    OSType pickerType;
    NColorChangedUPP colorProc;
    URefCon colorProcData;
    Str255 prompt;
    PickerMenuItemInfo mInfo;
    Boolean newColorChosen;
    UInt8 reserved;
};
#pragma pack(pop)
typedef struct NColorPickerInfo NColorPickerInfo;
extern Boolean GetColor(Point where, ConstStr255Param prompt, const RGBColor *inColor, RGBColor *outColor);
extern OSErr NPickColor(NColorPickerInfo *theColorInfo);

#ifdef __cplusplus
}
#endif
