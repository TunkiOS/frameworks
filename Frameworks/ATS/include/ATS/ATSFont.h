#pragma once
#include <os/availability.h>
#include <ATS/SFNTTypes.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATSOptionFlagsDefault = kNilOptions,
    kATSOptionFlagsComposeFontPostScriptName = 1 << 0,
    kATSOptionFlagsUseDataForkAsResourceFork = 1 << 8,
    kATSOptionFlagsUseResourceFork = 2 << 8,
    kATSOptionFlagsUseDataFork = 3 << 8
};

enum {
    kATSIterationCompleted = -980L,
    kATSInvalidFontFamilyAccess = -981L,
    kATSInvalidFontAccess = -982L,
    kATSIterationScopeModified = -983L,
    kATSInvalidFontTableAccess = -984L,
    kATSInvalidFontContainerAccess = -985L,
    kATSInvalidGlyphAccess = -986L
};
typedef UInt32 ATSFontContext;

enum {
    kATSFontContextUnspecified = 0,
    kATSFontContextGlobal = 1,
    kATSFontContextLocal = 2
};

enum {
    kATSOptionFlagsActivateDisabled = 1 << 5,
    kATSOptionFlagsProcessSubdirectories = 1 << 6,
    kATSOptionFlagsDoNotNotify = 1 << 7,
    kATSOptionFlagsRecordPersistently = 1 << 18
};

enum {
    kATSOptionFlagsIterateByPrecedenceMask = 1 << 5,
    kATSOptionFlagsIncludeDisabledMask = 1 << 7,
    kATSOptionFlagsIterationScopeMask = 7 << 12,
    kATSOptionFlagsDefaultScope = 0 << 12,
    kATSOptionFlagsUnRestrictedScope = 1 << 12,
    kATSOptionFlagsRestrictedScope = 2 << 12
};
typedef OSStatus (*ATSFontFamilyApplierFunction)(ATSFontFamilyRef, void *);
typedef OSStatus (*ATSFontApplierFunction)(ATSFontRef, void *);
struct ATSFontFamilyIterator_;
typedef struct ATSFontFamilyIterator_ *ATSFontFamilyIterator;
struct ATSFontIterator_;
typedef struct ATSFontIterator_ *ATSFontIterator;

enum {
    kATSFontFilterCurrentVersion = 0
};

enum ATSFontFilterSelector {
    kATSFontFilterSelectorUnspecified = 0,
    kATSFontFilterSelectorGeneration = 3,
    kATSFontFilterSelectorFontFamily = 7,
    kATSFontFilterSelectorFontFamilyApplierFunction = 8,
    kATSFontFilterSelectorFontApplierFunction = 9,
    kATSFileReferenceFilterSelector = 10
};
typedef enum ATSFontFilterSelector ATSFontFilterSelector;

#pragma pack(push, 2)
struct ATSFontFilter {
    UInt32 version;
    ATSFontFilterSelector filterSelector;
    union {
        ATSGeneration generationFilter;
        ATSFontFamilyRef fontFamilyFilter;
        ATSFontFamilyApplierFunction fontFamilyApplierFunctionFilter;
        ATSFontApplierFunction fontApplierFunctionFilter;
    } filter;
};
#pragma pack(pop)
typedef struct ATSFontFilter ATSFontFilter;
struct ATSFontNotificationRef_;
typedef struct ATSFontNotificationRef_ *ATSFontNotificationRef;
struct ATSFontNotificationInfoRef_;
typedef struct ATSFontNotificationInfoRef_ *ATSFontNotificationInfoRef;

enum ATSFontNotifyOption {
    kATSFontNotifyOptionDefault = 0,
    kATSFontNotifyOptionReceiveWhileSuspended = 1L << 0
};
typedef enum ATSFontNotifyOption ATSFontNotifyOption;

enum ATSFontNotifyAction {
    kATSFontNotifyActionFontsChanged = 1,
    kATSFontNotifyActionDirectoriesChanged = 2
};
typedef enum ATSFontNotifyAction ATSFontNotifyAction;
typedef void (*ATSNotificationCallback)(ATSFontNotificationInfoRef, void *);
extern ATSGeneration ATSGetGeneration(void) __attribute__((unavailable));
extern OSStatus ATSFontActivateFromMemory(LogicalAddress iData, ByteCount iLength, ATSFontContext iContext, ATSFontFormat iFormat, void *iReserved, ATSOptionFlags iOptions, ATSFontContainerRef *oContainer) __attribute__((unavailable));
extern OSStatus ATSFontDeactivate(ATSFontContainerRef iContainer, void *iRefCon, ATSOptionFlags iOptions) __attribute__((unavailable));
extern OSStatus ATSFontGetContainer(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontContainerRef *oContainer) __attribute__((unavailable));
extern OSStatus ATSFontSetEnabled(ATSFontRef iFont, ATSOptionFlags iOptions, Boolean iEnabled) __attribute__((unavailable));
extern Boolean ATSFontIsEnabled(ATSFontRef iFont) __attribute__((unavailable));
extern OSStatus ATSFontFamilyApplyFunction(ATSFontFamilyApplierFunction iFunction, void *iRefCon) __attribute__((unavailable));
extern OSStatus ATSFontFamilyIteratorCreate(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontFamilyIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontFamilyIteratorRelease(ATSFontFamilyIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontFamilyIteratorReset(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontFamilyIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontFamilyIteratorNext(ATSFontFamilyIterator iIterator, ATSFontFamilyRef *oFamily) __attribute__((unavailable));
extern ATSFontFamilyRef ATSFontFamilyFindFromName(CFStringRef iName, ATSOptionFlags iOptions) __attribute__((unavailable));
extern ATSGeneration ATSFontFamilyGetGeneration(ATSFontFamilyRef iFamily) __attribute__((unavailable));
extern OSStatus ATSFontFamilyGetName(ATSFontFamilyRef iFamily, ATSOptionFlags iOptions, CFStringRef *oName) __attribute__((unavailable));
extern OSStatus ATSFontApplyFunction(ATSFontApplierFunction iFunction, void *iRefCon) __attribute__((unavailable));
extern OSStatus ATSFontIteratorCreate(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontIteratorRelease(ATSFontIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontIteratorReset(ATSFontContext iContext, const ATSFontFilter *iFilter, void *iRefCon, ATSOptionFlags iOptions, ATSFontIterator *ioIterator) __attribute__((unavailable));
extern OSStatus ATSFontIteratorNext(ATSFontIterator iIterator, ATSFontRef *oFont) __attribute__((unavailable));
extern ATSFontRef ATSFontFindFromName(CFStringRef iName, ATSOptionFlags iOptions) __attribute__((unavailable));
extern ATSFontRef ATSFontFindFromPostScriptName(CFStringRef iName, ATSOptionFlags iOptions) __attribute__((unavailable));
extern OSStatus ATSFontFindFromContainer(ATSFontContainerRef iContainer, ATSOptionFlags iOptions, ItemCount iCount, ATSFontRef ioArray[], ItemCount *oCount) __attribute__((unavailable));
extern ATSGeneration ATSFontGetGeneration(ATSFontRef iFont) __attribute__((unavailable));
extern OSStatus ATSFontGetName(ATSFontRef iFont, ATSOptionFlags iOptions, CFStringRef *oName) __attribute__((unavailable));
extern OSStatus ATSFontGetPostScriptName(ATSFontRef iFont, ATSOptionFlags iOptions, CFStringRef *oName) __attribute__((unavailable));
extern OSStatus ATSFontGetTableDirectory(ATSFontRef iFont, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) __attribute__((unavailable));
extern OSStatus ATSFontGetTable(ATSFontRef iFont, FourCharCode iTag, ByteOffset iOffset, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) __attribute__((unavailable));
extern OSStatus ATSFontGetHorizontalMetrics(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontMetrics *oMetrics) __attribute__((unavailable));
extern OSStatus ATSFontGetVerticalMetrics(ATSFontRef iFont, ATSOptionFlags iOptions, ATSFontMetrics *oMetrics) __attribute__((unavailable));
extern ATSFontFamilyRef ATSFontFamilyFindFromQuickDrawName(ConstStr255Param iName) __attribute__((unavailable));
extern OSStatus ATSFontFamilyGetQuickDrawName(ATSFontFamilyRef iFamily, Str255 oName) __attribute__((unavailable));
extern OSStatus ATSFontGetFontFamilyResource(ATSFontRef iFont, ByteCount iBufferSize, void *ioBuffer, ByteCount *oSize) __attribute__((unavailable));
extern OSStatus ATSFontNotify(ATSFontNotifyAction action, void *info) __attribute__((unavailable));
extern OSStatus ATSFontNotificationSubscribe(ATSNotificationCallback callback, ATSFontNotifyOption options, void *iRefcon, ATSFontNotificationRef *oNotificationRef) __attribute__((unavailable));
extern OSStatus ATSFontNotificationUnsubscribe(ATSFontNotificationRef notificationRef) __attribute__((unavailable));

#pragma pack(push, 2)
struct ATSFontQuerySourceContext {
    UInt32 version;
    void *refCon;
    CFAllocatorRetainCallBack retain;
    CFAllocatorReleaseCallBack release;
};
#pragma pack(pop)
typedef struct ATSFontQuerySourceContext ATSFontQuerySourceContext;

enum ATSFontQueryMessageID {
    kATSQueryActivateFontMessage = 'atsa'
};
typedef enum ATSFontQueryMessageID ATSFontQueryMessageID;
typedef CFPropertyListRef (*ATSFontQueryCallback)(ATSFontQueryMessageID, CFPropertyListRef, void *);
extern CFRunLoopSourceRef ATSCreateFontQueryRunLoopSource(CFIndex queryOrder, CFIndex sourceOrder, ATSFontQueryCallback callout, const ATSFontQuerySourceContext *context) __attribute__((unavailable));

#define kATSQueryClientPID CFSTR("ATS client pid")
#define kATSQueryQDFamilyName CFSTR("font family name")
#define kATSQueryFontName CFSTR("font name")
#define kATSQueryFontPostScriptName CFSTR("font PS name")
#define kATSQueryFontNameTableEntries CFSTR("font name table entries")
#define kATSFontNameTableCode CFSTR("font name code")
#define kATSFontNameTablePlatform CFSTR("font platform code")
#define kATSFontNameTableScript CFSTR("font script code")
#define kATSFontNameTableLanguage CFSTR("font language code")
#define kATSFontNameTableBytes CFSTR("font name table bytes")

enum {
    kATSFontAutoActivationDefault = 0,
    kATSFontAutoActivationDisabled = 1,
    kATSFontAutoActivationEnabled = 2,
    kATSFontAutoActivationAsk = 4
};
typedef UInt32 ATSFontAutoActivationSetting;
extern OSStatus ATSFontSetGlobalAutoActivationSetting(ATSFontAutoActivationSetting iSetting) __attribute__((unavailable));
extern ATSFontAutoActivationSetting ATSFontGetGlobalAutoActivationSetting(void) __attribute__((unavailable));
extern OSStatus ATSFontSetAutoActivationSettingForApplication(ATSFontAutoActivationSetting iSetting, CFURLRef iApplicationFileURL) __attribute__((unavailable));
extern ATSFontAutoActivationSetting ATSFontGetAutoActivationSettingForApplication(CFURLRef iApplicationFileURL) __attribute__((unavailable));

#ifdef __cplusplus
}
#endif
