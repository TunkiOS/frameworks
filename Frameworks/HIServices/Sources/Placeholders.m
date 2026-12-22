// Placeholder bodies for what HIServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <HIServices/HIServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "HIServices: %s is not implemented\n", name);
    abort();
}

Boolean AXAPIEnabled(void) { Stop(__func__); }
Boolean AXIsProcessTrusted(void) { Stop(__func__); }
Boolean AXIsProcessTrustedWithOptions(CFDictionaryRef _Nullable options) { Stop(__func__); }
AXError AXMakeProcessTrusted(CFStringRef _Nonnull executablePath) { Stop(__func__); }
AXError AXObserverAddNotification(AXObserverRef _Nonnull observer, AXUIElementRef _Nonnull element, CFStringRef _Nonnull notification, void * _Nullable refcon) { Stop(__func__); }
AXError AXObserverCreate(pid_t application, AXObserverCallback _Nonnull callback, AXObserverRef _Nullable *outObserver) { Stop(__func__); }
AXError AXObserverCreateWithInfoCallback(pid_t application, AXObserverCallbackWithInfo _Nonnull callback, AXObserverRef _Nullable *outObserver) { Stop(__func__); }
CFRunLoopSourceRef _Nonnull AXObserverGetRunLoopSource(AXObserverRef _Nonnull observer) { Stop(__func__); }
CFTypeID AXObserverGetTypeID(void) { Stop(__func__); }
AXError AXObserverRemoveNotification(AXObserverRef _Nonnull observer, AXUIElementRef _Nonnull element, CFStringRef _Nonnull notification) { Stop(__func__); }
AXTextMarkerRef _Nonnull AXTextMarkerCreate(CFAllocatorRef _Nullable allocator, const UInt8 * _Nonnull bytes, CFIndex length) { Stop(__func__); }
const UInt8 * _Nonnull AXTextMarkerGetBytePtr(AXTextMarkerRef _Nonnull marker) { Stop(__func__); }
CFIndex AXTextMarkerGetLength(AXTextMarkerRef _Nonnull marker) { Stop(__func__); }
CFTypeID AXTextMarkerGetTypeID(void) { Stop(__func__); }
AXTextMarkerRef _Nonnull AXTextMarkerRangeCopyEndMarker(AXTextMarkerRangeRef _Nonnull textMarkerRange) { Stop(__func__); }
AXTextMarkerRef _Nonnull AXTextMarkerRangeCopyStartMarker(AXTextMarkerRangeRef _Nonnull textMarkerRange) { Stop(__func__); }
AXTextMarkerRangeRef _Nonnull AXTextMarkerRangeCreate(CFAllocatorRef _Nullable allocator, AXTextMarkerRef _Nonnull startMarker, AXTextMarkerRef _Nonnull endMarker) { Stop(__func__); }
AXTextMarkerRangeRef _Nonnull AXTextMarkerRangeCreateWithBytes(CFAllocatorRef _Nullable allocator, const UInt8 * _Nonnull startMarkerBytes, CFIndex startMarkerLength, const UInt8 * _Nonnull endMarkerBytes, CFIndex endMarkerLength) { Stop(__func__); }
CFTypeID AXTextMarkerRangeGetTypeID(void) { Stop(__func__); }
AXError AXUIElementCopyActionDescription(AXUIElementRef _Nonnull element, CFStringRef _Nonnull action, CFStringRef _Nullable *description) { Stop(__func__); }
AXError AXUIElementCopyActionNames(AXUIElementRef _Nonnull element, CFArrayRef _Nullable *names) { Stop(__func__); }
AXError AXUIElementCopyAttributeNames(AXUIElementRef _Nonnull element, CFArrayRef _Nullable *names) { Stop(__func__); }
AXError AXUIElementCopyAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFTypeRef _Nullable *value) { Stop(__func__); }
AXError AXUIElementCopyAttributeValues(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFIndex index, CFIndex maxValues, CFArrayRef _Nullable *values) { Stop(__func__); }
AXError AXUIElementCopyElementAtPosition(AXUIElementRef _Nonnull application, float x, float y, AXUIElementRef _Nullable *element) { Stop(__func__); }
AXError AXUIElementCopyMultipleAttributeValues(AXUIElementRef _Nonnull element, CFArrayRef _Nonnull attributes, AXCopyMultipleAttributeOptions options, CFArrayRef _Nullable *values) { Stop(__func__); }
AXError AXUIElementCopyParameterizedAttributeNames(AXUIElementRef _Nonnull element, CFArrayRef _Nullable *names) { Stop(__func__); }
AXError AXUIElementCopyParameterizedAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull parameterizedAttribute, CFTypeRef _Nonnull parameter, CFTypeRef _Nullable *result) { Stop(__func__); }
AXUIElementRef _Nonnull AXUIElementCreateApplication(pid_t pid) { Stop(__func__); }
AXUIElementRef _Nonnull AXUIElementCreateSystemWide(void) { Stop(__func__); }
AXError AXUIElementGetAttributeValueCount(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFIndex * _Nonnull count) { Stop(__func__); }
AXError AXUIElementGetPid(AXUIElementRef _Nonnull element, pid_t * _Nonnull pid) { Stop(__func__); }
CFTypeID AXUIElementGetTypeID(void) { Stop(__func__); }
AXError AXUIElementIsAttributeSettable(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, Boolean * _Nonnull settable) { Stop(__func__); }
AXError AXUIElementPerformAction(AXUIElementRef _Nonnull element, CFStringRef _Nonnull action) { Stop(__func__); }
AXError AXUIElementPostKeyboardEvent(AXUIElementRef _Nonnull application, CGCharCode keyChar, CGKeyCode virtualKey, Boolean keyDown) { Stop(__func__); }
AXError AXUIElementSetAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFTypeRef _Nonnull value) { Stop(__func__); }
AXError AXUIElementSetMessagingTimeout(AXUIElementRef _Nonnull element, float timeoutInSeconds) { Stop(__func__); }
AXValueRef _Nullable AXValueCreate(AXValueType theType, const void * _Nonnull valuePtr) { Stop(__func__); }
AXValueType AXValueGetType(AXValueRef _Nonnull value) { Stop(__func__); }
CFTypeID AXValueGetTypeID(void) { Stop(__func__); }
Boolean AXValueGetValue(AXValueRef _Nonnull value, AXValueType theType, void * _Nonnull valuePtr) { Stop(__func__); }
OSStatus CopyProcessName(const ProcessSerialNumber *psn, CFStringRef *name) { Stop(__func__); }
void DisposeIconActionUPP(IconActionUPP userUPP) { Stop(__func__); }
void DisposeIconGetterUPP(IconGetterUPP userUPP) { Stop(__func__); }
void ExitToShell(void) { Stop(__func__); }
OSErr GetCurrentProcess(ProcessSerialNumber *pPSN) { Stop(__func__); }
OSErr GetFrontProcess(ProcessSerialNumber *pPSN) { Stop(__func__); }
OSErr GetIconFamilyData(IconFamilyHandle iconFamily, OSType iconType, Handle h) { Stop(__func__); }
IconRef GetIconRefVariant(IconRef inIconRef, OSType inVariant, IconTransformType *outTransform) { Stop(__func__); }
OSErr GetNextProcess(ProcessSerialNumber *pPSN) { Stop(__func__); }
OSStatus GetProcessBundleLocation(const ProcessSerialNumber *psn, FSRef *location) { Stop(__func__); }
OSStatus GetProcessForPID(pid_t pid, ProcessSerialNumber *psn) { Stop(__func__); }
OSErr GetProcessInformation(const ProcessSerialNumber *PSN, ProcessInfoRec *info) { Stop(__func__); }
OSStatus GetProcessPID(const ProcessSerialNumber *psn, pid_t *pid) { Stop(__func__); }
Boolean HIShapeContainsPoint(HIShapeRef inShape, const CGPoint *inPoint) { Stop(__func__); }
HIShapeRef HIShapeCreateCopy(HIShapeRef inShape) { Stop(__func__); }
HIShapeRef HIShapeCreateDifference(HIShapeRef inShape1, HIShapeRef inShape2) { Stop(__func__); }
HIShapeRef HIShapeCreateEmpty(void) { Stop(__func__); }
HIShapeRef HIShapeCreateIntersection(HIShapeRef inShape1, HIShapeRef inShape2) { Stop(__func__); }
HIMutableShapeRef HIShapeCreateMutable(void) { Stop(__func__); }
HIMutableShapeRef HIShapeCreateMutableCopy(HIShapeRef inOrig) { Stop(__func__); }
HIMutableShapeRef HIShapeCreateMutableWithRect(const CGRect *inRect) { Stop(__func__); }
HIShapeRef HIShapeCreateUnion(HIShapeRef inShape1, HIShapeRef inShape2) { Stop(__func__); }
HIShapeRef HIShapeCreateWithQDRgn(RgnHandle inRgn) { Stop(__func__); }
HIShapeRef HIShapeCreateWithRect(const CGRect *inRect) { Stop(__func__); }
HIShapeRef HIShapeCreateXor(HIShapeRef inShape1, HIShapeRef inShape2) { Stop(__func__); }
OSStatus HIShapeDifference(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) { Stop(__func__); }
OSStatus HIShapeEnumerate(HIShapeRef inShape, OptionBits inOptions, HIShapeEnumerateProcPtr inProc, void *inRefcon) { Stop(__func__); }
OSStatus HIShapeGetAsQDRgn(HIShapeRef inShape, RgnHandle outRgn) { Stop(__func__); }
CGRect *HIShapeGetBounds(HIShapeRef inShape, CGRect *outRect) { Stop(__func__); }
CFTypeID HIShapeGetTypeID(void) { Stop(__func__); }
OSStatus HIShapeInset(HIMutableShapeRef inShape, CGFloat inDX, CGFloat inDY) { Stop(__func__); }
OSStatus HIShapeIntersect(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) { Stop(__func__); }
Boolean HIShapeIntersectsRect(HIShapeRef inShape, const CGRect *inRect) { Stop(__func__); }
Boolean HIShapeIsEmpty(HIShapeRef inShape) { Stop(__func__); }
Boolean HIShapeIsRectangular(HIShapeRef inShape) { Stop(__func__); }
OSStatus HIShapeOffset(HIMutableShapeRef inShape, CGFloat inDX, CGFloat inDY) { Stop(__func__); }
OSStatus HIShapeReplacePathInCGContext(HIShapeRef inShape, CGContextRef inContext) { Stop(__func__); }
OSStatus HIShapeSetEmpty(HIMutableShapeRef inShape) { Stop(__func__); }
OSStatus HIShapeSetWithShape(HIMutableShapeRef inDestShape, HIShapeRef inSrcShape) { Stop(__func__); }
OSStatus HIShapeUnion(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) { Stop(__func__); }
OSStatus HIShapeUnionWithRect(HIMutableShapeRef inShape, const CGRect *inRect) { Stop(__func__); }
OSStatus HIShapeXor(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) { Stop(__func__); }
OSStatus ICAddMapEntry(ICInstance inst, Handle entries, const ICMapEntry *entry) { Stop(__func__); }
OSStatus ICAddProfile(ICInstance inst, ICProfileID prototypeID, ICProfileID *newID) { Stop(__func__); }
OSStatus ICBegin(ICInstance inst, ICPerm perm) { Stop(__func__); }
OSStatus ICCountMapEntries(ICInstance inst, Handle entries, long *count) { Stop(__func__); }
OSStatus ICCountPref(ICInstance inst, long *count) { Stop(__func__); }
OSStatus ICCountProfiles(ICInstance inst, long *count) { Stop(__func__); }
OSStatus ICCreateGURLEvent(ICInstance inst, OSType helperCreator, Handle urlH, AppleEvent *theEvent) { Stop(__func__); }
OSStatus ICDeleteMapEntry(ICInstance inst, Handle entries, long pos) { Stop(__func__); }
OSStatus ICDeletePref(ICInstance inst, ConstStr255Param key) { Stop(__func__); }
OSStatus ICDeleteProfile(ICInstance inst, ICProfileID thisID) { Stop(__func__); }
OSStatus ICEditPreferences(ICInstance inst, ConstStr255Param key) { Stop(__func__); }
OSStatus ICEnd(ICInstance inst) { Stop(__func__); }
OSStatus ICFindPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr *attr, Handle prefh) { Stop(__func__); }
OSStatus ICGetConfigName(ICInstance inst, Boolean longname, Str255 name) { Stop(__func__); }
OSStatus ICGetCurrentProfile(ICInstance inst, ICProfileID *currentID) { Stop(__func__); }
OSStatus ICGetDefaultPref(ICInstance inst, ConstStr255Param key, Handle prefH) { Stop(__func__); }
OSStatus ICGetIndMapEntry(ICInstance inst, Handle entries, long index, long *pos, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICGetIndPref(ICInstance inst, long index, Str255 key) { Stop(__func__); }
OSStatus ICGetIndProfile(ICInstance inst, long index, ICProfileID *thisID) { Stop(__func__); }
OSStatus ICGetMapEntry(ICInstance inst, Handle entries, long pos, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICGetPerm(ICInstance inst, ICPerm *perm) { Stop(__func__); }
OSStatus ICGetPref(ICInstance inst, ConstStr255Param key, ICAttr *attr, void *buf, long *size) { Stop(__func__); }
OSStatus ICGetPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr *attr, Handle *prefh) { Stop(__func__); }
OSStatus ICGetProfileName(ICInstance inst, ICProfileID thisID, Str255 name) { Stop(__func__); }
OSStatus ICGetSeed(ICInstance inst, long *seed) { Stop(__func__); }
OSStatus ICGetVersion(ICInstance inst, long whichVersion, UInt32 *version) { Stop(__func__); }
OSStatus ICLaunchURL(ICInstance inst, ConstStr255Param hint, const void *data, long len, long *selStart, long *selEnd) { Stop(__func__); }
OSStatus ICMapEntriesFilename(ICInstance inst, Handle entries, ConstStr255Param filename, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICMapEntriesTypeCreator(ICInstance inst, Handle entries, OSType fType, OSType fCreator, ConstStr255Param filename, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICMapFilename(ICInstance inst, ConstStr255Param filename, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICMapTypeCreator(ICInstance inst, OSType fType, OSType fCreator, ConstStr255Param filename, ICMapEntry *entry) { Stop(__func__); }
OSStatus ICParseURL(ICInstance inst, ConstStr255Param hint, const void *data, long len, long *selStart, long *selEnd, Handle url) { Stop(__func__); }
OSStatus ICSendGURLEvent(ICInstance inst, AppleEvent *theEvent) { Stop(__func__); }
OSStatus ICSetCurrentProfile(ICInstance inst, ICProfileID newID) { Stop(__func__); }
OSStatus ICSetMapEntry(ICInstance inst, Handle entries, long pos, const ICMapEntry *entry) { Stop(__func__); }
OSStatus ICSetPref(ICInstance inst, ConstStr255Param key, ICAttr attr, const void *buf, long size) { Stop(__func__); }
OSStatus ICSetPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr attr, Handle prefh) { Stop(__func__); }
OSStatus ICSetProfileName(ICInstance inst, ICProfileID thisID, ConstStr255Param name) { Stop(__func__); }
OSStatus ICStart(ICInstance *inst, OSType signature) { Stop(__func__); }
OSStatus ICStop(ICInstance inst) { Stop(__func__); }
Boolean IconRefContainsCGPoint(const CGPoint *testPt, const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) { Stop(__func__); }
Boolean IconRefIntersectsCGRect(const CGRect *testRect, const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) { Stop(__func__); }
HIShapeRef IconRefToHIShape(const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) { Stop(__func__); }
OSErr IconRefToIconFamily(IconRef theIconRef, IconSelectorValue whichIcons, IconFamilyHandle *iconFamily) { Stop(__func__); }
OSErr InvokeIconActionUPP(ResType theType, Handle *theIcon, void *yourDataPtr, IconActionUPP userUPP) { Stop(__func__); }
Handle InvokeIconGetterUPP(ResType theType, void *yourDataPtr, IconGetterUPP userUPP) { Stop(__func__); }
Boolean IsIconRefMaskEmpty(IconRef iconRef) { Stop(__func__); }
Boolean IsProcessVisible(const ProcessSerialNumber *psn) { Stop(__func__); }
OSErr KillProcess(const ProcessSerialNumber *inProcess) { Stop(__func__); }
OSErr LaunchApplication(LaunchPBPtr LaunchParams) { Stop(__func__); }
IconActionUPP NewIconActionUPP(IconActionProcPtr userRoutine) { Stop(__func__); }
IconGetterUPP NewIconGetterUPP(IconGetterProcPtr userRoutine) { Stop(__func__); }
OSStatus PasteboardClear(PasteboardRef _Nonnull inPasteboard) { Stop(__func__); }
OSStatus PasteboardCopyItemFlavorData(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, CFDataRef _Nullable *outData) { Stop(__func__); }
OSStatus PasteboardCopyItemFlavors(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFArrayRef _Nullable *outFlavorTypes) { Stop(__func__); }
OSStatus PasteboardCopyName(PasteboardRef _Nonnull inPasteboard, CFStringRef _Nullable *outName) { Stop(__func__); }
OSStatus PasteboardCopyPasteLocation(PasteboardRef _Nonnull inPasteboard, CFURLRef _Nullable *outPasteLocation) { Stop(__func__); }
OSStatus PasteboardCreate(CFStringRef _Nullable inName, PasteboardRef _Nullable *outPasteboard) { Stop(__func__); }
OSStatus PasteboardGetItemCount(PasteboardRef _Nonnull inPasteboard, ItemCount * _Nonnull outItemCount) { Stop(__func__); }
OSStatus PasteboardGetItemFlavorFlags(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, PasteboardFlavorFlags * _Nonnull outFlags) { Stop(__func__); }
OSStatus PasteboardGetItemIdentifier(PasteboardRef _Nonnull inPasteboard, CFIndex inIndex, PasteboardItemID _Nullable * _Nonnull outItem) { Stop(__func__); }
CFTypeID PasteboardGetTypeID(void) { Stop(__func__); }
OSStatus PasteboardPutItemFlavor(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, CFDataRef _Nullable inData, PasteboardFlavorFlags inFlags) { Stop(__func__); }
OSStatus PasteboardResolvePromises(PasteboardRef _Nonnull inPasteboard) { Stop(__func__); }
OSStatus PasteboardSetPasteLocation(PasteboardRef _Nonnull inPasteboard, CFURLRef _Nonnull inPasteLocation) { Stop(__func__); }
OSStatus PasteboardSetPromiseKeeper(PasteboardRef _Nonnull inPasteboard, PasteboardPromiseKeeperProcPtr _Nonnull inPromiseKeeper, void * _Nullable inContext) { Stop(__func__); }
PasteboardSyncFlags PasteboardSynchronize(PasteboardRef _Nonnull inPasteboard) { Stop(__func__); }
OSStatus PlotIconRefInContext(CGContextRef inContext, const CGRect *inRect, IconAlignmentType inAlign, IconTransformType inTransform, const RGBColor *inLabelColor, PlotIconRefFlags inFlags, IconRef inIconRef) { Stop(__func__); }
CFDictionaryRef ProcessInformationCopyDictionary(const ProcessSerialNumber *PSN, UInt32 infoToReturn) { Stop(__func__); }
OSErr SameProcess(const ProcessSerialNumber *PSN1, const ProcessSerialNumber *PSN2, Boolean *result) { Stop(__func__); }
OSErr SetFrontProcess(const ProcessSerialNumber *pPSN) { Stop(__func__); }
OSStatus SetFrontProcessWithOptions(const ProcessSerialNumber *inProcess, OptionBits inOptions) { Stop(__func__); }
OSErr SetIconFamilyData(IconFamilyHandle iconFamily, OSType iconType, Handle h) { Stop(__func__); }
OSErr ShowHideProcess(const ProcessSerialNumber *psn, Boolean visible) { Stop(__func__); }
OSStatus TransformProcessType(const ProcessSerialNumber *psn, ProcessApplicationTransformState transformState) { Stop(__func__); }
OSStatus TranslationCopyDestinationType(TranslationRef inTranslation, CFStringRef *outDestinationType) { Stop(__func__); }
OSStatus TranslationCopySourceType(TranslationRef inTranslation, CFStringRef *outSourceType) { Stop(__func__); }
OSStatus TranslationCreate(CFStringRef inSourceType, CFStringRef inDestinationType, TranslationFlags inTranslationFlags, TranslationRef *outTranslation) { Stop(__func__); }
OSStatus TranslationCreateWithSourceArray(CFArrayRef inSourceTypes, TranslationFlags inTranslationFlags, CFArrayRef *outDestinationTypes, CFDictionaryRef *outTranslations) { Stop(__func__); }
OSStatus TranslationGetTranslationFlags(TranslationRef inTranslation, TranslationFlags *outTranslationFlags) { Stop(__func__); }
CFTypeID TranslationGetTypeID(void) { Stop(__func__); }
OSStatus TranslationPerformForData(TranslationRef inTranslation, CFDataRef inSourceData, CFDataRef *outDestinationData) { Stop(__func__); }
OSStatus TranslationPerformForFile(TranslationRef inTranslation, const FSRef *inSourceFile, const FSRef *inDestinationDirectory, CFStringRef inDestinationName, FSRef *outTranslatedFile) { Stop(__func__); }
OSStatus TranslationPerformForURL(TranslationRef inTranslation, CFURLRef inSourceURL, CFURLRef inDestinationURL, CFURLRef *outTranslatedURL) { Stop(__func__); }
OSStatus UAZoomChangeFocus(const CGRect *inRect, const CGRect *inHighlightRect, UAZoomChangeFocusType inType) { Stop(__func__); }
Boolean UAZoomEnabled(void) { Stop(__func__); }
OSErr WakeUpProcess(const ProcessSerialNumber *PSN) { Stop(__func__); }
