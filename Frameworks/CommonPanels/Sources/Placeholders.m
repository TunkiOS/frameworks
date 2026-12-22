// Placeholder bodies for what CommonPanels declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CommonPanels/CommonPanels.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CommonPanels: %s is not implemented\n", name);
    abort();
}

OSErr CMCalibrateDisplay(CalibratorInfo *theInfo) { Stop(__func__); }
void DisposeCalibrateEventUPP(CalibrateEventUPP userUPP) { Stop(__func__); }
void DisposeCalibrateUPP(CalibrateUPP userUPP) { Stop(__func__); }
void DisposeCanCalibrateUPP(CanCalibrateUPP userUPP) { Stop(__func__); }
void DisposeNColorChangedUPP(NColorChangedUPP userUPP) { Stop(__func__); }
OSStatus FCAddCollection(CFStringRef iCollection, OptionBits iCollectionOptions) { Stop(__func__); }
OSStatus FCAddFontDescriptorToCollection(FCFontDescriptorRef iDescriptor, CFStringRef iCollection) { Stop(__func__); }
CFArrayRef FCCopyCollectionNames(void) { Stop(__func__); }
CFArrayRef FCCopyFontDescriptorsInCollection(CFStringRef iCollection) { Stop(__func__); }
FCFontDescriptorRef FCFontDescriptorCreateWithFontAttributes(CFDictionaryRef iAttributes) { Stop(__func__); }
FCFontDescriptorRef FCFontDescriptorCreateWithName(CFStringRef iFontName, CGFloat iSize) { Stop(__func__); }
OSStatus FCRemoveCollection(CFStringRef iCollection) { Stop(__func__); }
OSStatus FCRemoveFontDescriptorFromCollection(FCFontDescriptorRef iDescriptor, CFStringRef iCollection) { Stop(__func__); }
Boolean FPIsFontPanelVisible(void) { Stop(__func__); }
OSStatus FPShowHideFontPanel(void) { Stop(__func__); }
Boolean GetColor(Point where, ConstStr255Param prompt, const RGBColor *inColor, RGBColor *outColor) { Stop(__func__); }
void InvokeCalibrateEventUPP(EventRecord *event, CalibrateEventUPP userUPP) { Stop(__func__); }
OSErr InvokeCalibrateUPP(CalibratorInfo *theInfo, CalibrateUPP userUPP) { Stop(__func__); }
Boolean InvokeCanCalibrateUPP(CMDisplayIDType displayID, Str255 errMessage, CanCalibrateUPP userUPP) { Stop(__func__); }
void InvokeNColorChangedUPP(SRefCon userData, NPMColor *newColor, NColorChangedUPP userUPP) { Stop(__func__); }
OSErr NPickColor(NColorPickerInfo *theColorInfo) { Stop(__func__); }
CalibrateEventUPP NewCalibrateEventUPP(CalibrateEventProcPtr userRoutine) { Stop(__func__); }
CalibrateUPP NewCalibrateUPP(CalibrateProcPtr userRoutine) { Stop(__func__); }
CanCalibrateUPP NewCanCalibrateUPP(CanCalibrateProcPtr userRoutine) { Stop(__func__); }
NColorChangedUPP NewNColorChangedUPP(NColorChangedProcPtr userRoutine) { Stop(__func__); }
OSStatus SetFontInfoForSelection(OSType iStyleType, UInt32 iNumStyles, void *iStyles, EventTargetRef iFPEventTarget) { Stop(__func__); }
