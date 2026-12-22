// Placeholder bodies for the HIToolbox functions not written yet.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if !defined(__APPLE__) || TARGET_OS_OSX
#include <HIToolbox/HIToolbox.h>
#include <stdio.h>
#include <stdlib.h>

/// unimpErr: what a routine that is not implemented returns.
static const OSStatus unimplemented = -4;

__attribute__((noreturn)) static void HIToolboxPlaceholder(const char *name) {
    fprintf(stderr, "HIToolbox: %s is not implemented\n", name);
    abort();
}

OSErr AEGetInteractionAllowed(AEInteractAllowed *level) { return unimplemented; }
OSErr AEGetTheCurrentEvent(AppleEvent *theAppleEvent) { return unimplemented; }
OSErr AEInteractWithUser(SInt32 timeOutInTicks, NMRecPtr nmReqPtr, AEIdleUPP idleProc) { return unimplemented; }
OSErr AEProcessAppleEvent(const EventRecord *theEventRecord) { return unimplemented; }
OSStatus AEProcessEvent(EventRef inEvent) { return unimplemented; }
OSErr AEResetTimer(const AppleEvent *reply) { return unimplemented; }
OSErr AEResumeTheCurrentEvent(const AppleEvent *theAppleEvent, const AppleEvent *reply, AEEventHandlerUPP dispatcher, SRefCon handlerRefcon) { return unimplemented; }
OSErr AESend(const AppleEvent *theAppleEvent, AppleEvent *reply, AESendMode sendMode, AESendPriority sendPriority, SInt32 timeOutInTicks, AEIdleUPP idleProc, AEFilterUPP filterProc) { return unimplemented; }
OSErr AESetInteractionAllowed(AEInteractAllowed level) { return unimplemented; }
OSErr AESetTheCurrentEvent(const AppleEvent *theAppleEvent) { return unimplemented; }
OSErr AESuspendTheCurrentEvent(const AppleEvent *theAppleEvent) { return unimplemented; }
EventRef AcquireFirstMatchingEventInQueue(EventQueueRef inQueue, ItemCount inNumTypes, const EventTypeSpec *inList, OptionBits inOptions) { HIToolboxPlaceholder(__func__); }
Boolean Button(void) { HIToolboxPlaceholder(__func__); }
Boolean CheckEventQueueForUserCancel(void) { HIToolboxPlaceholder(__func__); }
CGEventRef CopyEventCGEvent(EventRef inEvent) { HIToolboxPlaceholder(__func__); }
OSStatus CopySymbolicHotKeys(CFArrayRef *outHotKeyArray) { return unimplemented; }
OSStatus CopyThemeIdentifier(CFStringRef *outIdentifier) { return unimplemented; }
OSStatus CreateEventWithCGEvent(CFAllocatorRef inAllocator, CGEventRef inEvent, EventAttributes inAttributes, EventRef *outEvent) { return unimplemented; }
void DebugPrintEvent(EventRef inEvent) { HIToolboxPlaceholder(__func__); }
void DebugPrintMainEventQueue(void) { HIToolboxPlaceholder(__func__); }
EventRef FindSpecificEventInQueue(EventQueueRef inQueue, EventComparatorUPP inComparator, void *inCompareData) { HIToolboxPlaceholder(__func__); }
void FlushEvents(EventMask whichMask, EventMask stopMask) { HIToolboxPlaceholder(__func__); }
OSStatus FlushSpecificEventsFromQueue(EventQueueRef inQueue, EventComparatorUPP inComparator, void *inCompareData) { return unimplemented; }
TextEncoding GetApplicationTextEncoding(void) { HIToolboxPlaceholder(__func__); }
UInt32 GetCurrentButtonState(void) { HIToolboxPlaceholder(__func__); }
EventRef GetCurrentEvent(void) { HIToolboxPlaceholder(__func__); }
UInt32 GetCurrentEventButtonState(void) { HIToolboxPlaceholder(__func__); }
UInt32 GetCurrentEventKeyModifiers(void) { HIToolboxPlaceholder(__func__); }
UInt32 GetCurrentKeyModifiers(void) { HIToolboxPlaceholder(__func__); }
void GetKeys(KeyMap theKeys) { HIToolboxPlaceholder(__func__); }
OSStatus GetMenuTrackingData(MenuRef theMenu, MenuTrackingData *outData) { return unimplemented; }
OptionBits GetSymbolicHotKeyMode(void) { HIToolboxPlaceholder(__func__); }
void GetSystemUIMode(SystemUIMode *outMode, SystemUIOptions *outOptions) { HIToolboxPlaceholder(__func__); }
OSStatus GetThemeMenuItemExtra(ThemeMenuItemType inItemType, SInt16 *outHeight, SInt16 *outWidth) { return unimplemented; }
OSStatus GetThemeMenuSeparatorHeight(SInt16 *outHeight) { return unimplemented; }
OSStatus GetThemeMenuTitleExtra(SInt16 *outWidth, Boolean inIsSquished) { return unimplemented; }
OSStatus GetThemeMetric(ThemeMetric inMetric, SInt32 *outMetric) { return unimplemented; }
void HIDictionaryWindowShow(DCSDictionaryRef dictionary, CFTypeRef textString, CFRange selectionRange, CTFontRef textFont, CGPoint textOrigin, Boolean verticalText, const CGAffineTransform *viewTransform) { HIToolboxPlaceholder(__func__); }
HIPoint *HIGetMousePosition(HICoordinateSpace inSpace, void *inObject, HIPoint *outPoint) { HIToolboxPlaceholder(__func__); }
OSStatus HIMouseTrackingGetParameters(OSType inSelector, EventTime *outTime, HISize *outDistance) { return unimplemented; }
OSStatus HIObjectAddDelegate(HIObjectRef inObject, HIObjectRef inDelegate, HIDelegatePosition inPosition) { return unimplemented; }
CFStringRef HIObjectCopyClassID(HIObjectRef inObject) { HIToolboxPlaceholder(__func__); }
OSStatus HIObjectCopyDelegates(HIObjectRef inObject, CFDictionaryRef *outDelegates) { return unimplemented; }
OSStatus HIObjectCreate(CFStringRef inClassID, EventRef inConstructData, HIObjectRef *outObject) { return unimplemented; }
OSStatus HIObjectCreateFromBundle(CFBundleRef inBundle, HIObjectRef *outObject) { return unimplemented; }
void *HIObjectDynamicCast(HIObjectRef inObject, CFStringRef inClassID) { HIToolboxPlaceholder(__func__); }
HIObjectRef HIObjectFromEventTarget(EventTargetRef inTarget) { HIToolboxPlaceholder(__func__); }
HIObjectRef HIObjectGetEventHandlerObject(EventHandlerCallRef inRef) { HIToolboxPlaceholder(__func__); }
EventTargetRef HIObjectGetEventTarget(HIObjectRef inObject) { HIToolboxPlaceholder(__func__); }
Boolean HIObjectIsArchivingIgnored(HIObjectRef inObject) { HIToolboxPlaceholder(__func__); }
Boolean HIObjectIsOfClass(HIObjectRef inObject, CFStringRef inObjectClassID) { HIToolboxPlaceholder(__func__); }
void HIObjectPrintDebugInfo(HIObjectRef inObject) { HIToolboxPlaceholder(__func__); }
OSStatus HIObjectRegisterSubclass(CFStringRef inClassID, CFStringRef inBaseClassID, OptionBits inOptions, EventHandlerUPP inConstructProc, ItemCount inNumEvents, const EventTypeSpec *inEventList, void *inConstructData, HIObjectClassRef *outClassRef) { return unimplemented; }
OSStatus HIObjectRemoveDelegate(HIObjectRef inObject, HIObjectRef inDelegate, HIDelegatePosition inPosition) { return unimplemented; }
OSStatus HIObjectUnregisterClass(HIObjectClassRef inClassRef) { return unimplemented; }
void HIPointConvert(HIPoint *ioPoint, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) { HIToolboxPlaceholder(__func__); }
void HIRectConvert(HIRect *ioRect, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) { HIToolboxPlaceholder(__func__); }
OSStatus HISearchWindowShow(CFStringRef inSearchString, OptionBits inFlags) { return unimplemented; }
void HISizeConvert(HISize *ioSize, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) { HIToolboxPlaceholder(__func__); }
OSStatus HIThemeApplyBackground(const HIRect *inBounds, const HIThemeBackgroundDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeBeginFocus(CGContextRef inContext, HIThemeFocusRing inRing, void *inReserved) { return unimplemented; }
OSStatus HIThemeBrushCreateCGColor(ThemeBrush inBrush, CGColorRef *outColor) { return unimplemented; }
OSStatus HIThemeDrawBackground(const HIRect *inBounds, const HIThemeBackgroundDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawButton(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) { return unimplemented; }
OSStatus HIThemeDrawChasingArrows(const HIRect *inBounds, const HIThemeChasingArrowsDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawFocusRect(const HIRect *inRect, Boolean inHasFocus, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawFrame(const HIRect *inRect, const HIThemeFrameDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawGenericWell(const HIRect *inRect, const HIThemeButtonDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawGrabber(const HIRect *inRect, const HIThemeGrabberDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawGroupBox(const HIRect *inRect, const HIThemeGroupBoxDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawGrowBox(const HIPoint *inOrigin, const HIThemeGrowBoxDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawHeader(const HIRect *inRect, const HIThemeHeaderDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawMenuBackground(const HIRect *inMenuRect, const HIThemeMenuDrawInfo *inMenuDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawMenuBarBackground(const HIRect *inBounds, const HIThemeMenuBarDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawMenuItem(const HIRect *inMenuRect, const HIRect *inItemRect, const HIThemeMenuItemDrawInfo *inItemDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outContentRect) { return unimplemented; }
OSStatus HIThemeDrawMenuSeparator(const HIRect *inMenuRect, const HIRect *inItemRect, const HIThemeMenuItemDrawInfo *inItemDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawMenuTitle(const HIRect *inMenuBarRect, const HIRect *inTitleRect, const HIThemeMenuTitleDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) { return unimplemented; }
OSStatus HIThemeDrawPaneSplitter(const HIRect *inRect, const HIThemeSplitterDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawPlacard(const HIRect *inRect, const HIThemePlacardDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawPopupArrow(const HIRect *inBounds, const HIThemePopupArrowDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawScrollBarDelimiters(const HIRect *inContRect, const HIThemeScrollBarDelimitersDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawSegment(const HIRect *inBounds, const HIThemeSegmentDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawSeparator(const HIRect *inRect, const HIThemeSeparatorDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTab(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) { return unimplemented; }
OSStatus HIThemeDrawTabPane(const HIRect *inRect, const HIThemeTabPaneDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTextBox(CFTypeRef inString, const HIRect *inBounds, HIThemeTextInfo *inTextInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTickMark(const HIRect *inBounds, const HIThemeTickMarkDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTitleBarWidget(const HIRect *inContRect, const HIThemeWindowWidgetDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTrack(const HIThemeTrackDrawInfo *inDrawInfo, const HIRect *inGhostRect, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawTrackTickMarks(const HIThemeTrackDrawInfo *inDrawInfo, ItemCount inNumTicks, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeDrawWindowFrame(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outTitleRect) { return unimplemented; }
OSStatus HIThemeEndFocus(CGContextRef inContext) { return unimplemented; }
OSStatus HIThemeGetButtonBackgroundBounds(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIRect *outBounds) { return unimplemented; }
OSStatus HIThemeGetButtonContentBounds(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIRect *outBounds) { return unimplemented; }
OSStatus HIThemeGetButtonShape(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetGrowBoxBounds(const HIPoint *inOrigin, const HIThemeGrowBoxDrawInfo *inDrawInfo, HIRect *outBounds) { return unimplemented; }
OSStatus HIThemeGetMenuBackgroundShape(const HIRect *inMenuRect, const HIThemeMenuDrawInfo *inMenuDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetScrollBarTrackRect(const HIRect *inBounds, const HIScrollBarTrackInfo *inTrackInfo, Boolean inIsHoriz, HIRect *outTrackBounds) { return unimplemented; }
OSStatus HIThemeGetTabDrawShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabPaneContentShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabPaneDrawShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTextColorForThemeBrush(ThemeBrush inBrush, Boolean inWindowIsActive, ThemeTextColor *outColor) { return unimplemented; }
OSStatus HIThemeGetTextDimensions(CFTypeRef inString, CGFloat inWidth, HIThemeTextInfo *inTextInfo, CGFloat *outWidth, CGFloat *outHeight, CGFloat *outBaseline) { return unimplemented; }
OSStatus HIThemeGetTrackBounds(const HIThemeTrackDrawInfo *inDrawInfo, HIRect *outBounds) { return unimplemented; }
OSStatus HIThemeGetTrackDragRect(const HIThemeTrackDrawInfo *inDrawInfo, HIRect *outDragRect) { return unimplemented; }
OSStatus HIThemeGetTrackLiveValue(const HIThemeTrackDrawInfo *inDrawInfo, CGFloat inRelativePosition, SInt32 *outValue) { return unimplemented; }
OSStatus HIThemeGetTrackPartBounds(const HIThemeTrackDrawInfo *inDrawInfo, ControlPartCode inPartCode, HIRect *outPartBounds) { return unimplemented; }
OSStatus HIThemeGetTrackParts(const HIThemeTrackDrawInfo *inDrawInfo, UInt32 *outNumberOfParts, UInt32 inMaxParts, ControlPartCode *ioPartsBuffer) { return unimplemented; }
OSStatus HIThemeGetTrackThumbPositionFromBounds(const HIThemeTrackDrawInfo *inDrawInfo, const HIRect *inThumbBounds, CGFloat *outRelativePosition) { return unimplemented; }
OSStatus HIThemeGetTrackThumbPositionFromOffset(const HIThemeTrackDrawInfo *inDrawInfo, const HIPoint *inThumbOffset, CGFloat *outRelativePosition) { return unimplemented; }
OSStatus HIThemeGetTrackThumbShape(const HIThemeTrackDrawInfo *inDrawInfo, HIShapeRef *outThumbShape) { return unimplemented; }
CTFontUIFontType HIThemeGetUIFontType(ThemeFontID inFontID) { HIToolboxPlaceholder(__func__); }
Boolean HIThemeGetWindowRegionHit(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, const HIPoint *inPoint, WindowRegionCode *outRegionHit) { HIToolboxPlaceholder(__func__); }
OSStatus HIThemeGetWindowShape(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, WindowRegionCode inWinRegion, HIShapeRef *outShape) { return unimplemented; }
Boolean HIThemeHitTestScrollBarArrows(const HIRect *inScrollBarBounds, const HIScrollBarTrackInfo *inTrackInfo, Boolean inIsHoriz, const HIPoint *inPtHit, HIRect *outTrackBounds, ControlPartCode *outPartCode) { HIToolboxPlaceholder(__func__); }
Boolean HIThemeHitTestTrack(const HIThemeTrackDrawInfo *inDrawInfo, const HIPoint *inMousePoint, ControlPartCode *outPartHit) { HIToolboxPlaceholder(__func__); }
OSStatus HIThemeSetFill(ThemeBrush inBrush, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeSetStroke(ThemeBrush inBrush, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
OSStatus HIThemeSetTextFill(ThemeTextColor inColor, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) { return unimplemented; }
Boolean IsCmdChar(const EventRecord *event, short test) { HIToolboxPlaceholder(__func__); }
Boolean IsUserCancelEventRef(EventRef event) { HIToolboxPlaceholder(__func__); }
PhysicalKeyboardLayoutType KBGetLayoutType(SInt16 iKeyboardType) { HIToolboxPlaceholder(__func__); }
UInt8 LMGetKbdLast(void) { HIToolboxPlaceholder(__func__); }
UInt8 LMGetKbdType(void) { HIToolboxPlaceholder(__func__); }
SInt16 LMGetKeyRepThresh(void) { HIToolboxPlaceholder(__func__); }
SInt16 LMGetKeyThresh(void) { HIToolboxPlaceholder(__func__); }
void PopSymbolicHotKeyMode(void *inToken) { HIToolboxPlaceholder(__func__); }
OSStatus ProcessHICommand(const HICommand *inCommand) { return unimplemented; }
void *PushSymbolicHotKeyMode(OptionBits inOptions) { HIToolboxPlaceholder(__func__); }
OSStatus RegisterEventHotKey(UInt32 inHotKeyCode, UInt32 inHotKeyModifiers, EventHotKeyID inHotKeyID, EventTargetRef inTarget, OptionBits inOptions, EventHotKeyRef *outRef) { return unimplemented; }
OSStatus SetSystemUIMode(SystemUIMode inMode, SystemUIOptions inOptions) { return unimplemented; }
TSMDocumentID TSMGetActiveDocument(void) { HIToolboxPlaceholder(__func__); }
OSStatus TSMGetDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag, UInt32 bufferSize, UInt32 *actualSize, void *propertyBuffer) { return unimplemented; }
OSStatus TSMRemoveDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag) { return unimplemented; }
OSStatus TSMSetDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag, UInt32 propertySize, void *propertyData) { return unimplemented; }
OSStatus UnregisterEventHotKey(EventHotKeyRef inHotKey) { return unimplemented; }

#if !defined(__APPLE__)
// Written for Apple platforms only so far.
TISInputSourceRef TISCopyCurrentASCIICapableKeyboardInputSource(void) { HIToolboxPlaceholder(__func__); }
TISInputSourceRef TISCopyCurrentASCIICapableKeyboardLayoutInputSource(void) { HIToolboxPlaceholder(__func__); }
TISInputSourceRef TISCopyCurrentKeyboardInputSource(void) { HIToolboxPlaceholder(__func__); }
TISInputSourceRef TISCopyCurrentKeyboardLayoutInputSource(void) { HIToolboxPlaceholder(__func__); }
TISInputSourceRef TISCopyInputMethodKeyboardLayoutOverride(void) { HIToolboxPlaceholder(__func__); }
TISInputSourceRef TISCopyInputSourceForLanguage(CFStringRef language) { HIToolboxPlaceholder(__func__); }
CFArrayRef TISCreateASCIICapableInputSourceList(void) { HIToolboxPlaceholder(__func__); }
CFArrayRef TISCreateInputSourceList(CFDictionaryRef properties, Boolean includeAllInstalled) { HIToolboxPlaceholder(__func__); }
OSStatus TISDeselectInputSource(TISInputSourceRef inputSource) { return unimplemented; }
OSStatus TISDisableInputSource(TISInputSourceRef inputSource) { return unimplemented; }
OSStatus TISEnableInputSource(TISInputSourceRef inputSource) { return unimplemented; }
void *TISGetInputSourceProperty(TISInputSourceRef inputSource, CFStringRef propertyKey) { HIToolboxPlaceholder(__func__); }
CFTypeID TISInputSourceGetTypeID(void) { HIToolboxPlaceholder(__func__); }
OSStatus TISRegisterInputSource(CFURLRef location) { return unimplemented; }
OSStatus TISSelectInputSource(TISInputSourceRef inputSource) { return unimplemented; }
OSStatus TISSetInputMethodKeyboardLayoutOverride(TISInputSourceRef keyboardLayout) { return unimplemented; }
#endif
#endif
