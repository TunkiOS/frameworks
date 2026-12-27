// Placeholder bodies for what Core Graphics declares and this repository has not written yet.
// Written by Scripts/coregraphics-placeholders.py.
#import <CoreGraphics/CoreGraphics.h>

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "CoreGraphics: %s is not implemented\n", name);
    abort();
}

CGContextRef  _Nullable CGBitmapContextCreateAdaptive(size_t width, size_t height, CFDictionaryRef _Nullable options, bool (^ _Nullable resolve)(const CGContentInfo * _Nonnull, CGBitmapParameters * _Nonnull), CGRenderingBufferProviderRef  _Nullable (^ _Nullable allocate)(const CGContentInfo * _Nonnull, const CGBitmapParameters * _Nonnull), void (^ _Nullable release)(CGRenderingBufferProviderRef _Nonnull, const CGContentInfo * _Nonnull, const CGBitmapParameters * _Nonnull), void (^ _Nullable failed)(CFErrorRef _Nonnull, const CGContentInfo * _Nonnull, const CGBitmapParameters * _Nonnull)) { Stop(__func__); }
void CGContextBeginPage(CGContextRef _Nullable c, const CGRect * _Nullable box) { Stop(__func__); }
void CGContextBeginTransparencyLayer(CGContextRef _Nullable c, CFDictionaryRef _Nullable unused) { Stop(__func__); }
void CGContextBeginTransparencyLayerWithRect(CGContextRef _Nullable c, CGRect rect, CFDictionaryRef _Nullable unused) { Stop(__func__); }
void CGContextClipToMask(CGContextRef _Nullable c, CGRect rect, CGImageRef _Nonnull mask) { Stop(__func__); }
void CGContextClipToRects(CGContextRef _Nullable c, const CGRect * _Nonnull rects, size_t count) { Stop(__func__); }
bool CGContextDrawImageApplyingToneMapping(CGContextRef _Nonnull c, CGRect rect, CGImageRef _Nonnull image, CGToneMapping method, CFDictionaryRef _Nullable options) { Stop(__func__); }
void CGContextDrawLayerAtPoint(CGContextRef _Nullable target, CGPoint place, CGLayerRef _Nullable layer) { Stop(__func__); }
void CGContextDrawLayerInRect(CGContextRef _Nullable target, CGRect place, CGLayerRef _Nullable layer) { Stop(__func__); }
void CGContextDrawPDFPage(CGContextRef _Nullable c, CGPDFPageRef _Nonnull page) { Stop(__func__); }
void CGContextDrawTiledImage(CGContextRef _Nullable c, CGRect rect, CGImageRef _Nullable image) { Stop(__func__); }
void CGContextEndPage(CGContextRef _Nullable c) { Stop(__func__); }
void CGContextEndTransparencyLayer(CGContextRef _Nullable c) { Stop(__func__); }
void CGContextFillEllipseInRect(CGContextRef _Nullable c, CGRect rect) { Stop(__func__); }
void CGContextFillRects(CGContextRef _Nullable c, const CGRect * _Nullable rects, size_t count) { Stop(__func__); }
void CGContextFlush(CGContextRef _Nullable c) { Stop(__func__); }
CGContentToneMappingInfo CGContextGetContentToneMappingInfo(CGContextRef _Nonnull c) { Stop(__func__); }
CGInterpolationQuality CGContextGetInterpolationQuality(CGContextRef _Nullable c) { Stop(__func__); }
void CGContextResetClip(CGContextRef _Nonnull c) { Stop(__func__); }
void CGContextSetBlendMode(CGContextRef _Nullable c, CGBlendMode mode) { Stop(__func__); }
void CGContextSetContentToneMappingInfo(CGContextRef _Nonnull c, CGContentToneMappingInfo info) { Stop(__func__); }
void CGContextSetFlatness(CGContextRef _Nullable c, CGFloat distance) { Stop(__func__); }
void CGContextSetInterpolationQuality(CGContextRef _Nullable c, CGInterpolationQuality quality) { Stop(__func__); }
void CGContextSetLineCap(CGContextRef _Nullable c, CGLineCap cap) { Stop(__func__); }
void CGContextSetLineDash(CGContextRef _Nullable c, CGFloat phase, const CGFloat * _Nullable lengths, size_t count) { Stop(__func__); }
void CGContextSetLineJoin(CGContextRef _Nullable c, CGLineJoin join) { Stop(__func__); }
void CGContextSetMiterLimit(CGContextRef _Nullable c, CGFloat limit) { Stop(__func__); }
void CGContextSetPatternPhase(CGContextRef _Nullable c, CGSize offset) { Stop(__func__); }
void CGContextSetRenderingIntent(CGContextRef _Nullable c, CGColorRenderingIntent intent) { Stop(__func__); }
void CGContextSetShadow(CGContextRef _Nullable c, CGSize offset, CGFloat blur) { Stop(__func__); }
void CGContextSetShadowWithColor(CGContextRef _Nullable c, CGSize offset, CGFloat blur, CGColorRef _Nullable color) { Stop(__func__); }
void CGContextStrokeEllipseInRect(CGContextRef _Nullable c, CGRect rect) { Stop(__func__); }
void CGContextStrokeLineSegments(CGContextRef _Nullable c, const CGPoint * _Nullable points, size_t count) { Stop(__func__); }
void CGContextStrokeRectWithWidth(CGContextRef _Nullable c, CGRect rect, CGFloat width) { Stop(__func__); }
void CGContextSynchronize(CGContextRef _Nullable c) { Stop(__func__); }
CGDataConsumerRef  _Nullable CGDataConsumerCreate(void * _Nullable info, const CGDataConsumerCallbacks * _Nonnull callbacks) { Stop(__func__); }
CGDataConsumerRef  _Nullable CGDataConsumerCreateWithCFData(CFMutableDataRef _Nonnull data) { Stop(__func__); }
CGDataConsumerRef  _Nullable CGDataConsumerCreateWithURL(CFURLRef _Nonnull file) { Stop(__func__); }
CFTypeID CGDataConsumerGetTypeID(void) { Stop(__func__); }
void CGDataConsumerRelease(CGDataConsumerRef _Nullable consumer) { Stop(__func__); }
CGDataConsumerRef  _Nullable CGDataConsumerRetain(CGDataConsumerRef _Nullable consumer) { Stop(__func__); }
CGDisplayModeRef  _Nullable CGDisplayCopyDisplayMode(CGDirectDisplayID display) { Stop(__func__); }
CGOpenGLDisplayMask CGDisplayIDToOpenGLDisplayMask(CGDirectDisplayID display) { Stop(__func__); }
size_t CGDisplayModeGetHeight(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
size_t CGDisplayModeGetPixelHeight(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
size_t CGDisplayModeGetPixelWidth(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
double CGDisplayModeGetRefreshRate(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
size_t CGDisplayModeGetWidth(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
void CGDisplayModeRelease(CGDisplayModeRef _Nullable mode) { Stop(__func__); }
CGEventRef  _Nullable CGEventCreate(CGEventSourceRef _Nullable origin) { Stop(__func__); }
CGEventRef  _Nullable CGEventCreateCopy(CGEventRef _Nullable event) { Stop(__func__); }
CFDataRef  _Nullable CGEventCreateData(CFAllocatorRef _Nullable allocator, CGEventRef _Nullable event) { Stop(__func__); }
CGEventRef  _Nullable CGEventCreateKeyboardEvent(CGEventSourceRef _Nullable origin, CGKeyCode key, bool isDown) { Stop(__func__); }
CGEventRef  _Nullable CGEventCreateMouseEvent(CGEventSourceRef _Nullable origin, CGEventType type, CGPoint place, CGMouseButton button) { Stop(__func__); }
double CGEventGetDoubleValueField(CGEventRef _Nullable event, CGEventField field) { Stop(__func__); }
CGEventFlags CGEventGetFlags(CGEventRef _Nullable event) { Stop(__func__); }
int64_t CGEventGetIntegerValueField(CGEventRef _Nullable event, CGEventField field) { Stop(__func__); }
CGPoint CGEventGetLocation(CGEventRef _Nullable event) { Stop(__func__); }
CGEventTimestamp CGEventGetTimestamp(CGEventRef _Nullable event) { Stop(__func__); }
CGEventType CGEventGetType(CGEventRef _Nullable event) { Stop(__func__); }
CFTypeID CGEventGetTypeID(void) { Stop(__func__); }
void CGEventKeyboardGetUnicodeString(CGEventRef _Nullable event, UniCharCount capacity, UniCharCount * _Nullable count, UniChar * _Nullable characters) { Stop(__func__); }
void CGEventPost(CGEventTapLocation place, CGEventRef _Nullable event) { Stop(__func__); }
void CGEventSetFlags(CGEventRef _Nullable event, CGEventFlags flags) { Stop(__func__); }
void CGEventSetLocation(CGEventRef _Nullable event, CGPoint place) { Stop(__func__); }
void CGEventSetTimestamp(CGEventRef _Nullable event, CGEventTimestamp when) { Stop(__func__); }
void CGEventSetType(CGEventRef _Nullable event, CGEventType type) { Stop(__func__); }
bool CGEventSourceButtonState(CGEventSourceStateID state, CGMouseButton button) { Stop(__func__); }
CGEventSourceRef  _Nullable CGEventSourceCreate(CGEventSourceStateID state) { Stop(__func__); }
CGEventFlags CGEventSourceFlagsState(CGEventSourceStateID state) { Stop(__func__); }
CGEventSourceKeyboardType CGEventSourceGetKeyboardType(CGEventSourceRef _Nullable origin) { Stop(__func__); }
void CGEventSourceSetKeyboardType(CGEventSourceRef _Nullable origin, CGEventSourceKeyboardType kind) { Stop(__func__); }
bool CGEventSourceKeyState(CGEventSourceStateID state, CGKeyCode key) { Stop(__func__); }
CGError CGGetActiveDisplayList(uint32_t capacity, CGDirectDisplayID * _Nullable displays, uint32_t * _Nullable count) { Stop(__func__); }
void CGGetLastMouseDelta(int32_t * _Nullable dx, int32_t * _Nullable dy) { Stop(__func__); }
CGError CGGetOnlineDisplayList(uint32_t capacity, CGDirectDisplayID * _Nullable displays, uint32_t * _Nullable count) { Stop(__func__); }
CGLayerRef  _Nullable CGLayerCreateWithContext(CGContextRef _Nonnull target, CGSize extent, CFDictionaryRef _Nullable unused) { Stop(__func__); }
CGContextRef  _Nullable CGLayerGetContext(CGLayerRef _Nullable layer) { Stop(__func__); }
CGSize CGLayerGetSize(CGLayerRef _Nullable layer) { Stop(__func__); }
CGDirectDisplayID CGMainDisplayID(void) { Stop(__func__); }
CGDirectDisplayID CGOpenGLDisplayMaskToDisplayID(CGOpenGLDisplayMask mask) { Stop(__func__); }
size_t CGPDFArrayGetCount(CGPDFArrayRef _Nonnull array) { Stop(__func__); }
bool CGPDFArrayGetDictionary(CGPDFArrayRef _Nonnull array, size_t at, CGPDFDictionaryRef  _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFArrayGetInteger(CGPDFArrayRef _Nonnull array, size_t at, CGPDFInteger * _Nullable result) { Stop(__func__); }
bool CGPDFArrayGetName(CGPDFArrayRef _Nonnull array, size_t at, const char * _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFArrayGetNumber(CGPDFArrayRef _Nonnull array, size_t at, CGPDFReal * _Nullable result) { Stop(__func__); }
bool CGPDFArrayGetObject(CGPDFArrayRef _Nonnull array, size_t at, CGPDFObjectRef  _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFArrayGetString(CGPDFArrayRef _Nonnull array, size_t at, CGPDFStringRef  _Nullable * _Nullable result) { Stop(__func__); }
void CGPDFContextAddDestinationAtPoint(CGContextRef _Nullable context, CFStringRef _Nonnull name, CGPoint place) { Stop(__func__); }
void CGPDFContextBeginPage(CGContextRef _Nullable context, CFDictionaryRef _Nullable about) { Stop(__func__); }
void CGPDFContextClose(CGContextRef _Nullable context) { Stop(__func__); }
CGContextRef  _Nullable CGPDFContextCreate(CGDataConsumerRef _Nonnull destination, const CGRect * _Nullable box, CFDictionaryRef _Nullable about) { Stop(__func__); }
void CGPDFContextEndPage(CGContextRef _Nullable context) { Stop(__func__); }
void CGPDFContextSetDestinationForRect(CGContextRef _Nullable context, CFStringRef _Nonnull name, CGRect part) { Stop(__func__); }
void CGPDFContextSetOutline(CGContextRef _Nonnull context, CFDictionaryRef _Nullable outline) { Stop(__func__); }
void CGPDFContextSetURLForRect(CGContextRef _Nullable context, CFURLRef _Nonnull link, CGRect part) { Stop(__func__); }
void CGPDFDictionaryApplyBlock(CGPDFDictionaryRef _Nonnull dictionary, CGPDFDictionaryApplierBlock _Nonnull block, void * _Nullable context) { Stop(__func__); }
bool CGPDFDictionaryGetArray(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFArrayRef  _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFDictionaryGetDictionary(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFDictionaryRef  _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFDictionaryGetObject(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFObjectRef  _Nullable * _Nullable result) { Stop(__func__); }
bool CGPDFDictionaryGetString(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFStringRef  _Nullable * _Nullable result) { Stop(__func__); }
CGPDFDocumentRef  _Nullable CGPDFDocumentCreateWithProvider(CGDataProviderRef _Nonnull contents) { Stop(__func__); }
CGPDFDocumentRef  _Nullable CGPDFDocumentCreateWithURL(CFURLRef _Nonnull file) { Stop(__func__); }
CGPDFAccessPermissions CGPDFDocumentGetAccessPermissions(CGPDFDocumentRef _Nonnull document) { Stop(__func__); }
CGPDFDictionaryRef  _Nullable CGPDFDocumentGetCatalog(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
CGPDFDictionaryRef  _Nullable CGPDFDocumentGetInfo(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
size_t CGPDFDocumentGetNumberOfPages(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
CGPDFPageRef  _Nullable CGPDFDocumentGetPage(CGPDFDocumentRef _Nullable document, size_t number) { Stop(__func__); }
void CGPDFDocumentGetVersion(CGPDFDocumentRef _Nullable document, int * _Nonnull major, int * _Nonnull minor) { Stop(__func__); }
bool CGPDFDocumentIsEncrypted(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
bool CGPDFDocumentIsUnlocked(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
void CGPDFDocumentRelease(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
CGPDFDocumentRef  _Nullable CGPDFDocumentRetain(CGPDFDocumentRef _Nullable document) { Stop(__func__); }
bool CGPDFDocumentUnlockWithPassword(CGPDFDocumentRef _Nullable document, const char * _Nonnull password) { Stop(__func__); }
CGPDFObjectType CGPDFObjectGetType(CGPDFObjectRef _Nonnull object) { Stop(__func__); }
bool CGPDFObjectGetValue(CGPDFObjectRef _Nonnull object, CGPDFObjectType wanted, void * _Nullable result) { Stop(__func__); }
CGRect CGPDFPageGetBoxRect(CGPDFPageRef _Nullable page, CGPDFBox box) { Stop(__func__); }
CGPDFDictionaryRef  _Nullable CGPDFPageGetDictionary(CGPDFPageRef _Nullable page) { Stop(__func__); }
CGPDFDocumentRef  _Nullable CGPDFPageGetDocument(CGPDFPageRef _Nullable page) { Stop(__func__); }
size_t CGPDFPageGetPageNumber(CGPDFPageRef _Nullable page) { Stop(__func__); }
int CGPDFPageGetRotationAngle(CGPDFPageRef _Nullable page) { Stop(__func__); }
void CGPDFPageRelease(CGPDFPageRef _Nullable page) { Stop(__func__); }
CGPDFPageRef  _Nullable CGPDFPageRetain(CGPDFPageRef _Nullable page) { Stop(__func__); }
CFDateRef  _Nullable CGPDFStringCopyDate(CGPDFStringRef _Nonnull string) { Stop(__func__); }
CFStringRef  _Nullable CGPDFStringCopyTextString(CGPDFStringRef _Nonnull string) { Stop(__func__); }
OSStatus CGPDFStructureElementAddStructureElement(CGPDFStructureElementRef _Nonnull element, CGPDFStructureElementRef _Nonnull child) { Stop(__func__); }
CGPDFStructureElementRef  _Nonnull CGPDFStructureElementCreate(CGPDFTagType type) { Stop(__func__); }
void CGPDFStructureElementSetActualText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text) { Stop(__func__); }
void CGPDFStructureElementSetAlternativeText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text) { Stop(__func__); }
void CGPDFStructureElementSetExpansionText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text) { Stop(__func__); }
void CGPDFStructureElementSetLanguageIdentifier(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull identifier) { Stop(__func__); }
void CGPDFStructureElementSetTitle(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text) { Stop(__func__); }
const char * _Nullable CGPDFTagTypeGetName(CGPDFTagType type) { Stop(__func__); }
CGRenderingBufferProviderRef  _Nullable CGRenderingBufferProviderCreate(void * _Nullable info, size_t size, void * _Nullable (^ _Nonnull lockPointer)(void * _Nullable), void (^ _Nullable unlockPointer)(void * _Nullable, void * _Nonnull), void (^ _Nullable releaseInfo)(void * _Nullable)) { Stop(__func__); }
