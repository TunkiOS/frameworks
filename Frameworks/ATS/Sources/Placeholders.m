// Placeholder bodies for what ATS declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ATS/ATS.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"CoreText\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ATS: %s is not implemented\n", name);
    abort();
}

CFRunLoopSourceRef ATSCreateFontQueryRunLoopSource(CFIndex queryOrder, CFIndex sourceOrder, ATSFontQueryCallback callout, const ATSFontQuerySourceContext *context) { Stop(__func__); }
OSStatus ATSFontActivateFromMemory(LogicalAddress iData, ByteCount iLength, ATSFontContext iContext, ATSFontFormat iFormat, void *iReserved, ATSOptionFlags iOptions, ATSFontContainerRef *oContainer) { Stop(__func__); }
OSStatus ATSFontApplyFunction(ATSFontApplierFunction iFunction, void *iRefCon) { Stop(__func__); }
OSStatus ATSFontDeactivate(ATSFontContainerRef iContainer, void *iRefCon, ATSOptionFlags iOptions) { Stop(__func__); }
OSStatus ATSFontFamilyApplyFunction(ATSFontFamilyApplierFunction iFunction, void *iRefCon) { Stop(__func__); }
ATSFontFamilyRef ATSFontFamilyFindFromName(CFStringRef iName, ATSOptionFlags iOptions) { Stop(__func__); }
ATSFontFamilyRef ATSFontFamilyFindFromQuickDrawName(ConstStr255Param iName) { Stop(__func__); }
ATSGeneration ATSFontFamilyGetGeneration(ATSFontFamilyRef iFamily) { Stop(__func__); }
OSStatus ATSFontFamilyGetName(ATSFontFamilyRef iFamily, ATSOptionFlags iOptions, CFStringRef *oName) { Stop(__func__); }
OSStatus ATSFontFamilyGetQuickDrawName(ATSFontFamilyRef iFamily, Str255 oName) { Stop(__func__); }
OSStatus ATSFontFamilyIteratorCreate(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontFamilyIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontFamilyIteratorNext(ATSFontFamilyIterator iIterator, ATSFontFamilyRef *oFamily) { Stop(__func__); }
OSStatus ATSFontFamilyIteratorRelease(ATSFontFamilyIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontFamilyIteratorReset(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontFamilyIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontFindFromContainer(ATSFontContainerRef iContainer, ATSOptionFlags iOptions, ItemCount iCount, ATSFontRef ioArray[], ItemCount *oCount) { Stop(__func__); }
ATSFontRef ATSFontFindFromName(CFStringRef iName, ATSOptionFlags iOptions) { Stop(__func__); }
ATSFontRef ATSFontFindFromPostScriptName(CFStringRef iName, ATSOptionFlags iOptions) { Stop(__func__); }
ATSFontAutoActivationSetting ATSFontGetAutoActivationSettingForApplication(CFURLRef iApplicationFileURL) { Stop(__func__); }
OSStatus ATSFontGetContainer(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontContainerRef *oContainer) { Stop(__func__); }
OSStatus ATSFontGetFontFamilyResource(ATSFontRef iFont, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) { Stop(__func__); }
ATSGeneration ATSFontGetGeneration(ATSFontRef iFont) { Stop(__func__); }
ATSFontAutoActivationSetting ATSFontGetGlobalAutoActivationSetting(void) { Stop(__func__); }
OSStatus ATSFontGetHorizontalMetrics(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontMetrics *oMetrics) { Stop(__func__); }
OSStatus ATSFontGetName(ATSFontRef iFont, ATSOptionFlags iOptions, CFStringRef *oName) { Stop(__func__); }
OSStatus ATSFontGetPostScriptName(ATSFontRef iFont, ATSOptionFlags iOptions, CFStringRef *oName) { Stop(__func__); }
OSStatus ATSFontGetTable(ATSFontRef iFont, FourCharCode iTag, ByteOffset iOffset, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) { Stop(__func__); }
OSStatus ATSFontGetTableDirectory(ATSFontRef iFont, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) { Stop(__func__); }
OSStatus ATSFontGetVerticalMetrics(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontMetrics *oMetrics) { Stop(__func__); }
Boolean ATSFontIsEnabled(ATSFontRef iFont) { Stop(__func__); }
OSStatus ATSFontIteratorCreate(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontIteratorNext(ATSFontIterator iIterator, ATSFontRef *oFont) { Stop(__func__); }
OSStatus ATSFontIteratorRelease(ATSFontIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontIteratorReset(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontIterator *ioIterator) { Stop(__func__); }
OSStatus ATSFontNotificationSubscribe(ATSNotificationCallback callback, ATSFontNotifyOption options, void *iRefcon, ATSFontNotificationRef *oNotificationRef) { Stop(__func__); }
OSStatus ATSFontNotificationUnsubscribe(ATSFontNotificationRef notificationRef) { Stop(__func__); }
OSStatus ATSFontNotify(ATSFontNotifyAction action, void *info) { Stop(__func__); }
OSStatus ATSFontSetAutoActivationSettingForApplication(ATSFontAutoActivationSetting iSetting, CFURLRef iApplicationFileURL) { Stop(__func__); }
OSStatus ATSFontSetEnabled(ATSFontRef iFont, ATSOptionFlags iOptions, Boolean iEnabled) { Stop(__func__); }
OSStatus ATSFontSetGlobalAutoActivationSetting(ATSFontAutoActivationSetting iSetting) { Stop(__func__); }
ATSGeneration ATSGetGeneration(void) { Stop(__func__); }
