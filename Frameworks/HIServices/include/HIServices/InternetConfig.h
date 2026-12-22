#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    icPrefNotFoundErr = -666,
    icPermErr = -667,
    icPrefDataErr = -668,
    icInternalErr = -669,
    icTruncatedErr = -670,
    icNoMoreWritersErr = -671,
    icNothingToOverrideErr = -672,
    icNoURLErr = -673,
    icConfigNotFoundErr = -674,
    icConfigInappropriateErr = -675,
    icProfileNotFoundErr = -676,
    icTooManyProfilesErr = -677
};

enum {
    kICComponentInterfaceVersion0 = 0,
    kICComponentInterfaceVersion1 = 65536,
    kICComponentInterfaceVersion2 = 131072,
    kICComponentInterfaceVersion3 = 196608,
    kICComponentInterfaceVersion4 = 262144,
    kICComponentInterfaceVersion = kICComponentInterfaceVersion4
};
struct OpaqueICInstance;
typedef struct OpaqueICInstance *ICInstance;
typedef UInt32 ICAttr;

enum {
    kICAttrLockedBit = 0,
    kICAttrVolatileBit = 1
};

enum {
    kICAttrNoChange = (UInt32)4294967295U,
    kICAttrLockedMask = 1,
    kICAttrVolatileMask = 2
};
typedef UInt8 ICPerm;

enum {
    icNoPerm = 0,
    icReadOnlyPerm = 1,
    icReadWritePerm = 2
};
typedef SInt32 ICProfileID;
typedef ICProfileID *ICProfileIDPtr;

enum {
    kICNilProfileID = 0
};

enum {
    kICNoUserInteractionBit = 0
};

enum {
    kICNoUserInteractionMask = 1
};

enum {
    kICFileType = 'ICAp',
    kICCreator = 'ICAp'
};

enum {
    kInternetEventClass = 'GURL',
    kAEGetURL = 'GURL',
    kAEFetchURL = 'FURL',
    keyAEAttaching = 'Atch'
};

enum {
    kICEditPreferenceEventClass = 'ICAp',
    kICEditPreferenceEvent = 'ICAp',
    keyICEditPreferenceDestination = 'dest'
};

enum {
    kICComponentVersion = 0,
    kICNumVersion = 1
};

struct ICFontRecord {
    SInt16 size;
    Style face;
    char pad;
    Str255 font;
};
typedef struct ICFontRecord ICFontRecord;
typedef ICFontRecord *ICFontRecordPtr;
typedef ICFontRecordPtr *ICFontRecordHandle;

struct ICCharTable {
    unsigned char netToMac[256];
    unsigned char macToNet[256];
};
typedef struct ICCharTable ICCharTable;
typedef ICCharTable *ICCharTablePtr;
typedef ICCharTablePtr *ICCharTableHandle;

#pragma pack(push, 2)
struct ICAppSpec {
    OSType fCreator;
    Str63 name;
};
#pragma pack(pop)
typedef struct ICAppSpec ICAppSpec;
typedef ICAppSpec *ICAppSpecPtr;
typedef ICAppSpecPtr *ICAppSpecHandle;

#pragma pack(push, 2)
struct ICAppSpecList {
    SInt16 numberOfItems;
    ICAppSpec appSpecs[1];
};
#pragma pack(pop)
typedef struct ICAppSpecList ICAppSpecList;
typedef ICAppSpecList *ICAppSpecListPtr;
typedef ICAppSpecListPtr *ICAppSpecListHandle;

#pragma pack(push, 2)
struct ICFileSpec {
    Str31 volName;
    SInt32 volCreationDate;
    FSSpec fss;
    AliasRecord alias;
};
#pragma pack(pop)
typedef struct ICFileSpec ICFileSpec;
typedef ICFileSpec *ICFileSpecPtr;
typedef ICFileSpecPtr *ICFileSpecHandle;

enum {
    kICFileSpecHeaderSize = sizeof(ICFileSpec) - sizeof(AliasRecord)
};
typedef SInt32 ICMapEntryFlags;
typedef SInt16 ICFixedLength;

#pragma pack(push, 2)
struct ICMapEntry {
    SInt16 totalLength;
    ICFixedLength fixedLength;
    SInt16 version;
    OSType fileType;
    OSType fileCreator;
    OSType postCreator;
    ICMapEntryFlags flags;
    Str255 extension;
    Str255 creatorAppName;
    Str255 postAppName;
    Str255 MIMEType;
    Str255 entryName;
};
#pragma pack(pop)
typedef struct ICMapEntry ICMapEntry;
typedef ICMapEntry *ICMapEntryPtr;
typedef ICMapEntryPtr *ICMapEntryHandle;

enum {
    kICMapFixedLength = 22
};

enum {
    kICMapBinaryBit = 0,
    kICMapResourceForkBit = 1,
    kICMapDataForkBit = 2,
    kICMapPostBit = 3,
    kICMapNotIncomingBit = 4,
    kICMapNotOutgoingBit = 5
};

enum {
    kICMapBinaryMask = 1,
    kICMapResourceForkMask = 2,
    kICMapDataForkMask = 4,
    kICMapPostMask = 8,
    kICMapNotIncomingMask = 16,
    kICMapNotOutgoingMask = 32
};
typedef SInt16 ICServiceEntryFlags;

struct ICServiceEntry {
    Str255 name;
    SInt16 port;
    ICServiceEntryFlags flags;
};
typedef struct ICServiceEntry ICServiceEntry;
typedef ICServiceEntry *ICServiceEntryPtr;
typedef ICServiceEntryPtr *ICServiceEntryHandle;

enum {
    kICServicesTCPBit = 0,
    kICServicesUDPBit = 1
};

enum {
    kICServicesTCPMask = 1,
    kICServicesUDPMask = 2
};

struct ICServices {
    SInt16 count;
    ICServiceEntry services[1];
};
typedef struct ICServices ICServices;
typedef ICServices *ICServicesPtr;
typedef ICServicesPtr *ICServicesHandle;

#define kICReservedKey "\pkICReservedKey"
#define kICArchieAll "\pArchieAll"
#define kICArchiePreferred "\pArchiePreferred"
#define kICCharacterSet "\pCharacterSet"
#define kICDocumentFont "\pDocumentFont"
#define kICDownloadFolder "\pDownloadFolder"
#define kICEmail "\pEmail"
#define kICFTPHost "\pFTPHost"
#define kICFTPProxyAccount "\pFTPProxyAccount"
#define kICFTPProxyHost "\pFTPProxyHost"
#define kICFTPProxyPassword "\pFTPProxyPassword"
#define kICFTPProxyUser "\pFTPProxyUser"
#define kICFingerHost "\pFingerHost"
#define kICGopherHost "\pGopherHost"
#define kICGopherProxy "\pGopherProxy"
#define kICHTTPProxyHost "\pHTTPProxyHost"
#define kICHelper "\pHelper\xA5"
#define kICHelperDesc "\pHelperDesc\xA5"
#define kICHelperList "\pHelperList\xA5"
#define kICIRCHost "\pIRCHost"
#define kICInfoMacAll "\pInfoMacAll"
#define kICInfoMacPreferred "\pInfoMacPreferred"
#define kICLDAPSearchbase "\pLDAPSearchbase"
#define kICLDAPServer "\pLDAPServer"
#define kICListFont "\pListFont"
#define kICMacSearchHost "\pMacSearchHost"
#define kICMailAccount "\pMailAccount"
#define kICMailHeaders "\pMailHeaders"
#define kICMailPassword "\pMailPassword"
#define kICMapping "\pMapping"
#define kICNNTPHost "\pNNTPHost"
#define kICNTPHost "\pNTPHost"
#define kICNewMailDialog "\pNewMailDialog"
#define kICNewMailFlashIcon "\pNewMailFlashIcon"
#define kICNewMailPlaySound "\pNewMailPlaySound"
#define kICNewMailSoundName "\pNewMailSoundName"
#define kICNewsAuthPassword "\pNewsAuthPassword"
#define kICNewsAuthUsername "\pNewsAuthUsername"
#define kICNewsHeaders "\pNewsHeaders"
#define kICNoProxyDomains "\pNoProxyDomains"
#define kICOrganization "\pOrganization"
#define kICPhHost "\pPhHost"
#define kICPlan "\pPlan"
#define kICPrinterFont "\pPrinterFont"
#define kICQuotingString "\pQuotingString"
#define kICRealName "\pRealName"
#define kICRTSPProxyHost "\pRTSPProxyHost"
#define kICSMTPHost "\pSMTPHost"
#define kICScreenFont "\pScreenFont"
#define kICServices "\pServices"
#define kICSignature "\pSignature"
#define kICSnailMailAddress "\pSnailMailAddress"
#define kICSocksHost "\pSocksHost"
#define kICTelnetHost "\pTelnetHost"
#define kICUMichAll "\pUMichAll"
#define kICUMichPreferred "\pUMichPreferred"
#define kICUseFTPProxy "\pUseFTPProxy"
#define kICUseGopherProxy "\pUseGopherProxy"
#define kICUseHTTPProxy "\pUseHTTPProxy"
#define kICUsePassiveFTP "\pUsePassiveFTP"
#define kICUseRTSPProxy "\pUseRTSPProxy"
#define kICUseSocks "\pUseSocks"
#define kICWAISGateway "\pWAISGateway"
#define kICWWWHomePage "\pWWWHomePage"
#define kICWebBackgroundColour "\pWebBackgroundColour"
#define kICWebReadColor "\p646F6777\xA5WebReadColor"
#define kICWebSearchPagePrefs "\pWebSearchPagePrefs"
#define kICWebTextColor "\pWebTextColor"
#define kICWebUnderlineLinks "\p646F6777\xA5WebUnderlineLinks"
#define kICWebUnreadColor "\p646F6777\xA5WebUnreadColor"
#define kICWhoisHost "\pWhoisHost"

extern OSStatus ICStart(ICInstance *inst, OSType signature) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICStop(ICInstance inst) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetVersion(ICInstance inst, long whichVersion, UInt32 *version) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetConfigName(ICInstance inst, Boolean longname, Str255 name) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetSeed(ICInstance inst, long *seed) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetPerm(ICInstance inst, ICPerm *perm) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICBegin(ICInstance inst, ICPerm perm) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetPref(ICInstance inst, ConstStr255Param key, ICAttr *attr, void *buf, long *size) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSetPref(ICInstance inst, ConstStr255Param key, ICAttr attr, const void *buf, long size) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICFindPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr *attr, Handle prefh) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr *attr, Handle *prefh) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSetPrefHandle(ICInstance inst, ConstStr255Param key, ICAttr attr, Handle prefh) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICCountPref(ICInstance inst, long *count) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetIndPref(ICInstance inst, long index, Str255 key) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICDeletePref(ICInstance inst, ConstStr255Param key) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICEnd(ICInstance inst) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetDefaultPref(ICInstance inst, ConstStr255Param key, Handle prefH) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICEditPreferences(ICInstance inst, ConstStr255Param key) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICLaunchURL(ICInstance inst, ConstStr255Param hint, const void *data, long len, long *selStart, long *selEnd) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICParseURL(ICInstance inst, ConstStr255Param hint, const void *data, long len, long *selStart, long *selEnd, Handle url) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICCreateGURLEvent(ICInstance inst, OSType helperCreator, Handle urlH, AppleEvent *theEvent) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSendGURLEvent(ICInstance inst, AppleEvent *theEvent) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICMapFilename(ICInstance inst, ConstStr255Param filename, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICMapTypeCreator(ICInstance inst, OSType fType, OSType fCreator, ConstStr255Param filename, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICMapEntriesFilename(ICInstance inst, Handle entries, ConstStr255Param filename, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICMapEntriesTypeCreator(ICInstance inst, Handle entries, OSType fType, OSType fCreator, ConstStr255Param filename, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICCountMapEntries(ICInstance inst, Handle entries, long *count) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetIndMapEntry(ICInstance inst, Handle entries, long index, long *pos, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetMapEntry(ICInstance inst, Handle entries, long pos, ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSetMapEntry(ICInstance inst, Handle entries, long pos, const ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICDeleteMapEntry(ICInstance inst, Handle entries, long pos) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICAddMapEntry(ICInstance inst, Handle entries, const ICMapEntry *entry) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetCurrentProfile(ICInstance inst, ICProfileID *currentID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSetCurrentProfile(ICInstance inst, ICProfileID newID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICCountProfiles(ICInstance inst, long *count) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetIndProfile(ICInstance inst, long index, ICProfileID *thisID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICGetProfileName(ICInstance inst, ICProfileID thisID, Str255 name) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICSetProfileName(ICInstance inst, ICProfileID thisID, ConstStr255Param name) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICAddProfile(ICInstance inst, ICProfileID prototypeID, ICProfileID *newID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSStatus ICDeleteProfile(ICInstance inst, ICProfileID thisID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
