#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

typedef UInt32 FSAliasInfoBitmap;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kFSAliasInfoNone = 0,
    kFSAliasInfoVolumeCreateDate = 1,
    kFSAliasInfoTargetCreateDate = 2,
    kFSAliasInfoFinderInfo = 4,
    kFSAliasInfoIsDirectory = 8,
    kFSAliasInfoIDs = 16,
    kFSAliasInfoFSInfo = 32,
    kFSAliasInfoVolumeFlags = 64
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    rAliasType = 'alis'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kARMMountVol = 1,
    kARMNoUI = 2,
    kARMMultVols = 8,
    kARMSearch = 256,
    kARMSearchMore = 512,
    kARMSearchRelFirst = 1024,
    kARMTryFileIDFirst = 2048
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    asiZoneName = -3,
    asiServerName = -2,
    asiVolumeName = -1,
    asiAliasName = 0,
    asiParentName = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kResolveAliasFileNoUI = 1,
    kResolveAliasTryFileIDFirst = 2
};

#define __AL_USE_OPAQUE_RECORD__ 1

struct AliasRecord {
    UInt8 hidden[6];
};
typedef struct AliasRecord AliasRecord;
typedef AliasRecord *AliasPtr;
typedef AliasPtr *AliasHandle;

#pragma pack(push, 2)
struct FSAliasInfo {
    UTCDateTime volumeCreateDate;
    UTCDateTime targetCreateDate;
    OSType fileType;
    OSType fileCreator;
    UInt32 parentDirID;
    UInt32 nodeID;
    UInt16 filesystemID;
    UInt16 signature;
    Boolean volumeIsBootVolume;
    Boolean volumeIsAutomounted;
    Boolean volumeIsEjectable;
    Boolean volumeHasPersistentFileIDs;
    Boolean isDirectory;
};
#pragma pack(pop)
typedef struct FSAliasInfo FSAliasInfo;
typedef FSAliasInfo *FSAliasInfoPtr;
typedef short AliasInfoType;
typedef Boolean (*FSAliasFilterProcPtr)(const FSRef *, Boolean *, Ptr);
extern OSErr FSNewAlias(const FSRef *fromFile, const FSRef *target, AliasHandle *inAlias) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSNewAliasMinimal(const FSRef *target, AliasHandle *inAlias) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSIsAliasFile(const FSRef *fileRef, Boolean *aliasFileFlag, Boolean *folderFlag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSResolveAliasWithMountFlags(const FSRef *fromFile, AliasHandle inAlias, FSRef *target, Boolean *wasChanged, unsigned long mountFlags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSResolveAlias(const FSRef *fromFile, AliasHandle alias, FSRef *target, Boolean *wasChanged) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSResolveAliasFileWithMountFlags(FSRef *theRef, Boolean resolveAliasChains, Boolean *targetIsFolder, Boolean *wasAliased, unsigned long mountFlags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSResolveAliasFile(FSRef *theRef, Boolean resolveAliasChains, Boolean *targetIsFolder, Boolean *wasAliased) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSFollowFinderAlias(FSRef *fromFile, AliasHandle alias, Boolean logon, FSRef *target, Boolean *wasChanged) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSUpdateAlias(const FSRef *fromFile, const FSRef *target, AliasHandle alias, Boolean *wasChanged) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSNewAliasUnicode(const FSRef *fromFile, const FSRef *targetParentRef, UniCharCount targetNameLength, const UniChar *targetName, AliasHandle *inAlias, Boolean *isDirectory) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSErr FSNewAliasMinimalUnicode(const FSRef *targetParentRef, UniCharCount targetNameLength, const UniChar *targetName, AliasHandle *inAlias, Boolean *isDirectory) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSNewAliasFromPath(const char *fromFilePath, const char *targetPath, OptionBits flags, AliasHandle *inAlias, Boolean *isDirectory) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSMatchAliasBulk(const FSRef *fromFile, unsigned long rulesMask, AliasHandle inAlias, short *aliasCount, FSRef *aliasList, Boolean *needsUpdate, FSAliasFilterProcPtr aliasFilter, void *yourDataPtr) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSCopyAliasInfo(AliasHandle inAlias, HFSUniStr255 *targetName, HFSUniStr255 *volumeName, CFStringRef *pathString, FSAliasInfoBitmap *whichInfo, FSAliasInfo *info) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern Size GetAliasSize(AliasHandle alias) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSType GetAliasUserType(AliasHandle alias) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern void SetAliasUserType(AliasHandle alias, OSType userType) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern Size GetAliasSizeFromPtr(const AliasRecord *alias) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSType GetAliasUserTypeFromPtr(const AliasRecord *alias) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern void SetAliasUserTypeWithPtr(AliasPtr alias, OSType userType) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));

#ifdef __cplusplus
}
#endif
