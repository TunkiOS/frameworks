#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CarbonCore/OSUtils.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFUUID.h>
#include <sys/types.h>
#include <sys/fcntl.h>
#include <sys/acl.h>
#include <DiskArbitration/DADisk.h>
#include <hfs/hfs_unistr.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    fsCurPerm = 0,
    fsRdPerm = 1,
    fsWrPerm = 2,
    fsRdWrPerm = 3,
    fsRdWrShPerm = 4
};

enum {
    fsRdAccessPerm = 1,
    fsWrAccessPerm = 2,
    fsRdDenyPerm = 16,
    fsWrDenyPerm = 32
};

enum {
    fsRtParID = 1,
    fsRtDirID = 2
};

enum {
    fsAtMark = 0,
    fsFromStart = 1,
    fsFromLEOF = 2,
    fsFromMark = 3
};

enum {
    kFSAllowConcurrentAsyncIOBit = 3,
    kFSAllowConcurrentAsyncIOMask = 8,
    kFSPleaseCacheBit = 4,
    kFSPleaseCacheMask = 16,
    kFSNoCacheBit = 5,
    kFSNoCacheMask = 32,
    kFSRdVerifyBit = 6,
    kFSRdVerifyMask = 64,
    kFSForceReadBit = 6,
    kFSForceReadMask = 64,
    kFSNewLineBit = 7,
    kFSNewLineMask = 128,
    kFSNewLineCharMask = 65280
};

enum {
    fsSBPartialName = 1,
    fsSBFullName = 2,
    fsSBFlAttrib = 4,
    fsSBFlFndrInfo = 8,
    fsSBFlLgLen = 32,
    fsSBFlPyLen = 64,
    fsSBFlRLgLen = 128,
    fsSBFlRPyLen = 256,
    fsSBFlCrDat = 512,
    fsSBFlMdDat = 1024,
    fsSBFlBkDat = 2048,
    fsSBFlXFndrInfo = 4096,
    fsSBFlParID = 8192,
    fsSBNegate = 16384,
    fsSBDrUsrWds = 8,
    fsSBDrNmFls = 16,
    fsSBDrCrDat = 512,
    fsSBDrMdDat = 1024,
    fsSBDrBkDat = 2048,
    fsSBDrFndrInfo = 4096,
    fsSBDrParID = 8192,
    fsSBNodeID = 32768,
    fsSBAttributeModDate = 65536,
    fsSBAccessDate = 131072,
    fsSBPermissions = 262144,
    fsSBSkipPackageContents = 524288,
    fsSBSkipHiddenItems = 1048576,
    fsSBUserID = 2097152,
    fsSBGroupID = 4194304
};

enum {
    fsSBPartialNameBit = 0,
    fsSBFullNameBit = 1,
    fsSBFlAttribBit = 2,
    fsSBFlFndrInfoBit = 3,
    fsSBFlLgLenBit = 5,
    fsSBFlPyLenBit = 6,
    fsSBFlRLgLenBit = 7,
    fsSBFlRPyLenBit = 8,
    fsSBFlCrDatBit = 9,
    fsSBFlMdDatBit = 10,
    fsSBFlBkDatBit = 11,
    fsSBFlXFndrInfoBit = 12,
    fsSBFlParIDBit = 13,
    fsSBNegateBit = 14,
    fsSBDrUsrWdsBit = 3,
    fsSBDrNmFlsBit = 4,
    fsSBDrCrDatBit = 9,
    fsSBDrMdDatBit = 10,
    fsSBDrBkDatBit = 11,
    fsSBDrFndrInfoBit = 12,
    fsSBDrParIDBit = 13,
    fsSBNodeIDBit = 15,
    fsSBAttributeModDateBit = 16,
    fsSBAccessDateBit = 17,
    fsSBPermissionsBit = 18,
    fsSBSkipPackageContentsBit = 19,
    fsSBSkipHiddenItemsBit = 20,
    fsSBUserIDBit = 21,
    fsSBGroupIDBit = 22
};

enum {
    bLimitFCBs = 31,
    bLocalWList = 30,
    bNoMiniFndr = 29,
    bNoVNEdit = 28,
    bNoLclSync = 27,
    bTrshOffLine = 26,
    bNoSwitchTo = 25,
    bNoDeskItems = 20,
    bNoBootBlks = 19,
    bAccessCntl = 18,
    bNoSysDir = 17,
    bHasExtFSVol = 16,
    bHasOpenDeny = 15,
    bHasCopyFile = 14,
    bHasMoveRename = 13,
    bHasDesktopMgr = 12,
    bHasShortName = 11,
    bHasFolderLock = 10,
    bHasPersonalAccessPrivileges = 9,
    bHasUserGroupList = 8,
    bHasCatSearch = 7,
    bHasFileIDs = 6,
    bHasBTreeMgr = 5,
    bHasBlankAccessPrivileges = 4,
    bSupportsAsyncRequests = 3,
    bSupportsTrashVolumeCache = 2
};

enum {
    bHasDirectIO = 1
};

enum {
    bIsEjectable = 0,
    bSupportsHFSPlusAPIs = 1,
    bSupportsFSCatalogSearch = 2,
    bSupportsFSExchangeObjects = 3,
    bSupports2TBFiles = 4,
    bSupportsLongNames = 5,
    bSupportsMultiScriptNames = 6,
    bSupportsNamedForks = 7,
    bSupportsSubtreeIterators = 8,
    bL2PCanMapFileBlocks = 9,
    bParentModDateChanges = 10,
    bAncestorModDateChanges = 11,
    bSupportsSymbolicLinks = 13,
    bIsAutoMounted = 14,
    bAllowCDiDataHandler = 17,
    bSupportsExclusiveLocks = 18,
    bSupportsJournaling = 19,
    bNoVolumeSizes = 20,
    bIsOnInternalBus = 21,
    bIsCaseSensitive = 22,
    bIsCasePreserving = 23,
    bDoNotDisplay = 24,
    bIsRemovable = 25,
    bNoRootTimes = 26,
    bIsOnExternalBus = 27,
    bSupportsExtendedFileSecurity = 28
};

enum {
    kWidePosOffsetBit = 8,
    kUseWidePositioning = (1 << kWidePosOffsetBit),
    kMaximumBlocksIn4GB = 8388607
};

enum {
    fsUnixPriv = 1
};

enum {
    kNoUserAuthentication = 1,
    kPassword = 2,
    kEncryptPassword = 3,
    kTwoWayEncryptPassword = 6
};

enum {
    knoUser = 0,
    kadministratorUser = 1
};

enum {
    knoGroup = 0
};
typedef SInt16 FSVolumeRefNum;
typedef int FSIORefNum;

enum {
    kFSInvalidVolumeRefNum = 0
};

struct FSRef {
    UInt8 hidden[80];
};
typedef struct FSRef FSRef;
typedef FSRef *FSRefPtr;
struct __FSFileSecurity;
typedef struct __FSFileSecurity *FSFileSecurityRef;

#pragma pack(push, 2)
struct CatPositionRec {
    SInt32 initialize;
    SInt16 priv[6];
};
#pragma pack(pop)
typedef struct CatPositionRec CatPositionRec;

struct FSSpec {
    UInt8 hidden[70];
};
typedef struct FSSpec FSSpec;
typedef FSSpec *FSSpecPtr;
typedef FSSpecPtr *FSSpecHandle;
typedef FSSpecPtr FSSpecArrayPtr;
typedef const FSSpec *ConstFSSpecPtr;
union ParamBlockRec;
typedef union ParamBlockRec ParamBlockRec;
typedef void *ParmBlkPtr;
typedef void (*IOCompletionProcPtr)(ParmBlkPtr);
typedef IOCompletionProcPtr IOCompletionUPP;

#pragma pack(push, 2)
struct FSPermissionInfo {
    UInt32 userID;
    UInt32 groupID;
    UInt8 reserved1;
    UInt8 userAccess;
    UInt16 mode;
    FSFileSecurityRef fileSec;
};
#pragma pack(pop)
typedef struct FSPermissionInfo FSPermissionInfo;
typedef UInt32 FSCatalogInfoBitmap;

enum {
    kFSCatInfoNone = 0,
    kFSCatInfoTextEncoding = 1,
    kFSCatInfoNodeFlags = 2,
    kFSCatInfoVolume = 4,
    kFSCatInfoParentDirID = 8,
    kFSCatInfoNodeID = 16,
    kFSCatInfoCreateDate = 32,
    kFSCatInfoContentMod = 64,
    kFSCatInfoAttrMod = 128,
    kFSCatInfoAccessDate = 256,
    kFSCatInfoBackupDate = 512,
    kFSCatInfoPermissions = 1024,
    kFSCatInfoFinderInfo = 2048,
    kFSCatInfoFinderXInfo = 4096,
    kFSCatInfoValence = 8192,
    kFSCatInfoDataSizes = 16384,
    kFSCatInfoRsrcSizes = 32768,
    kFSCatInfoSharingFlags = 65536,
    kFSCatInfoUserPrivs = 131072,
    kFSCatInfoUserAccess = 524288,
    kFSCatInfoSetOwnership = 1048576,
    kFSCatInfoFSFileSecurityRef = 4194304,
    kFSCatInfoAllDates = 992,
    kFSCatInfoGettableInfo = 262143,
    kFSCatInfoSettableInfo = 8163,
    kFSCatInfoReserved = (int)4294705152U
};

enum {
    kFSNodeLockedBit = 0,
    kFSNodeLockedMask = 1,
    kFSNodeResOpenBit = 2,
    kFSNodeResOpenMask = 4,
    kFSNodeDataOpenBit = 3,
    kFSNodeDataOpenMask = 8,
    kFSNodeIsDirectoryBit = 4,
    kFSNodeIsDirectoryMask = 16,
    kFSNodeCopyProtectBit = 6,
    kFSNodeCopyProtectMask = 64,
    kFSNodeForkOpenBit = 7,
    kFSNodeForkOpenMask = 128,
    kFSNodeHardLinkBit = 8,
    kFSNodeHardLinkMask = 256
};

enum {
    kFSNodeInSharedBit = 2,
    kFSNodeInSharedMask = 4,
    kFSNodeIsMountedBit = 3,
    kFSNodeIsMountedMask = 8,
    kFSNodeIsSharePointBit = 5,
    kFSNodeIsSharePointMask = 32
};

#pragma pack(push, 2)
struct FSCatalogInfo {
    UInt16 nodeFlags;
    FSVolumeRefNum volume;
    UInt32 parentDirID;
    UInt32 nodeID;
    UInt8 sharingFlags;
    UInt8 userPrivileges;
    UInt8 reserved1;
    UInt8 reserved2;
    UTCDateTime createDate;
    UTCDateTime contentModDate;
    UTCDateTime attributeModDate;
    UTCDateTime accessDate;
    UTCDateTime backupDate;
    FSPermissionInfo permissions;
    UInt8 finderInfo[16];
    UInt8 extFinderInfo[16];
    UInt64 dataLogicalSize;
    UInt64 dataPhysicalSize;
    UInt64 rsrcLogicalSize;
    UInt64 rsrcPhysicalSize;
    UInt32 valence;
    TextEncoding textEncodingHint;
};
#pragma pack(pop)
typedef struct FSCatalogInfo FSCatalogInfo;
typedef FSCatalogInfo *FSCatalogInfoPtr;

#pragma pack(push, 2)
struct FSRefParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    ConstStringPtr ioNamePtr;
    FSVolumeRefNum ioVRefNum;
    SInt16 reserved1;
    UInt8 reserved2;
    UInt8 reserved3;
    const FSRef *ref;
    FSCatalogInfoBitmap whichInfo;
    FSCatalogInfo *catInfo;
    UniCharCount nameLength;
    const UniChar *name;
    UInt32 ioDirID;
    FSSpecPtr spec;
    FSRef *parentRef;
    FSRef *newRef;
    TextEncoding textEncodingHint;
    HFSUniStr255 *outName;
};
#pragma pack(pop)
typedef struct FSRefParam FSRefParam;
typedef FSRefParam *FSRefParamPtr;

#pragma pack(push, 2)
struct FSRefForkIOParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    const FSRef *parentRef;
    UniCharCount nameLength;
    const UniChar *name;
    FSCatalogInfoBitmap whichInfo;
    const FSCatalogInfo *catInfo;
    UniCharCount forkNameLength;
    const UniChar *forkName;
    SInt8 permissions;
    UInt8 reserved1;
    FSIORefNum forkRefNum;
    FSRef *newRef;
};
#pragma pack(pop)
typedef struct FSRefForkIOParam FSRefForkIOParam;
typedef FSRefForkIOParam *FSRefForkIOParamPtr;
struct OpaqueFSIterator;
typedef struct OpaqueFSIterator *FSIterator;

enum {
    kFSIterateFlat = 0,
    kFSIterateSubtree = 1,
    kFSIterateDelete = 2,
    kFSIterateReserved = (int)4294967292U
};
typedef OptionBits FSIteratorFlags;

#pragma pack(push, 2)
struct FSSearchParams {
    Duration searchTime;
    OptionBits searchBits;
    UniCharCount searchNameLength;
    const UniChar *searchName;
    FSCatalogInfo *searchInfo1;
    FSCatalogInfo *searchInfo2;
};
#pragma pack(pop)
typedef struct FSSearchParams FSSearchParams;
typedef FSSearchParams *FSSearchParamsPtr;

#pragma pack(push, 2)
struct FSCatalogBulkParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    Boolean containerChanged;
    UInt8 reserved;
    FSIteratorFlags iteratorFlags;
    FSIterator iterator;
    const FSRef *container;
    ItemCount maximumItems;
    ItemCount actualItems;
    FSCatalogInfoBitmap whichInfo;
    FSCatalogInfo *catalogInfo;
    FSRef *refs;
    FSSpecPtr specs;
    HFSUniStr255 *names;
    const FSSearchParams *searchParams;
};
#pragma pack(pop)
typedef struct FSCatalogBulkParam FSCatalogBulkParam;
typedef FSCatalogBulkParam *FSCatalogBulkParamPtr;
typedef UInt16 FSAllocationFlags;

enum {
    kFSAllocDefaultFlags = 0,
    kFSAllocAllOrNothingMask = 1,
    kFSAllocContiguousMask = 2,
    kFSAllocNoRoundUpMask = 4,
    kFSAllocReservedMask = 65528
};

#pragma pack(push, 2)
struct FSForkIOParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    void *reserved1;
    SInt16 reserved2;
    FSIORefNum forkRefNum;
    UInt8 reserved3;
    SInt8 permissions;
    const FSRef *ref;
    Ptr buffer;
    UInt32 requestCount;
    UInt32 actualCount;
    UInt16 positionMode;
    SInt64 positionOffset;
    FSAllocationFlags allocationFlags;
    UInt64 allocationAmount;
    UniCharCount forkNameLength;
    const UniChar *forkName;
    CatPositionRec forkIterator;
    HFSUniStr255 *outForkName;
};
#pragma pack(pop)
typedef struct FSForkIOParam FSForkIOParam;
typedef FSForkIOParam *FSForkIOParamPtr;
typedef UInt8 FSForkInfoFlags;

#pragma pack(push, 2)
struct FSForkInfo {
    FSForkInfoFlags flags;
    SInt8 permissions;
    FSVolumeRefNum volume;
    UInt32 reserved2;
    UInt32 nodeID;
    UInt32 forkID;
    UInt64 currentPosition;
    UInt64 logicalEOF;
    UInt64 physicalEOF;
    UInt64 process;
};
#pragma pack(pop)
typedef struct FSForkInfo FSForkInfo;
typedef FSForkInfo *FSForkInfoPtr;

#pragma pack(push, 2)
struct FSForkCBInfoParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    FSIORefNum desiredRefNum;
    FSVolumeRefNum volumeRefNum;
    FSIORefNum iterator;
    FSVolumeRefNum actualRefNum;
    FSRef *ref;
    FSForkInfo *forkInfo;
    HFSUniStr255 *forkName;
};
#pragma pack(pop)
typedef struct FSForkCBInfoParam FSForkCBInfoParam;
typedef FSForkCBInfoParam *FSForkCBInfoParamPtr;

#pragma pack(push, 2)
struct FSRangeLockParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    FSIORefNum forkRefNum;
    UInt64 requestCount;
    UInt16 positionMode;
    SInt64 positionOffset;
    UInt64 rangeStart;
};
#pragma pack(pop)
typedef struct FSRangeLockParam FSRangeLockParam;
typedef FSRangeLockParam *FSRangeLockParamPtr;
typedef UInt32 FSVolumeInfoBitmap;

enum {
    kFSVolInfoNone = 0,
    kFSVolInfoCreateDate = 1,
    kFSVolInfoModDate = 2,
    kFSVolInfoBackupDate = 4,
    kFSVolInfoCheckedDate = 8,
    kFSVolInfoFileCount = 16,
    kFSVolInfoDirCount = 32,
    kFSVolInfoSizes = 64,
    kFSVolInfoBlocks = 128,
    kFSVolInfoNextAlloc = 256,
    kFSVolInfoRsrcClump = 512,
    kFSVolInfoDataClump = 1024,
    kFSVolInfoNextID = 2048,
    kFSVolInfoFinderInfo = 4096,
    kFSVolInfoFlags = 8192,
    kFSVolInfoFSInfo = 16384,
    kFSVolInfoDriveInfo = 32768,
    kFSVolInfoGettableInfo = 65535,
    kFSVolInfoSettableInfo = 12292
};

enum {
    kFSVolFlagDefaultVolumeBit = 5,
    kFSVolFlagDefaultVolumeMask = 32,
    kFSVolFlagFilesOpenBit = 6,
    kFSVolFlagFilesOpenMask = 64,
    kFSVolFlagHardwareLockedBit = 7,
    kFSVolFlagHardwareLockedMask = 128,
    kFSVolFlagJournalingActiveBit = 14,
    kFSVolFlagJournalingActiveMask = 16384,
    kFSVolFlagSoftwareLockedBit = 15,
    kFSVolFlagSoftwareLockedMask = 32768
};

#pragma pack(push, 2)
struct FSVolumeInfo {
    UTCDateTime createDate;
    UTCDateTime modifyDate;
    UTCDateTime backupDate;
    UTCDateTime checkedDate;
    UInt32 fileCount;
    UInt32 folderCount;
    UInt64 totalBytes;
    UInt64 freeBytes;
    UInt32 blockSize;
    UInt32 totalBlocks;
    UInt32 freeBlocks;
    UInt32 nextAllocation;
    UInt32 rsrcClumpSize;
    UInt32 dataClumpSize;
    UInt32 nextCatalogID;
    UInt8 finderInfo[32];
    UInt16 flags;
    UInt16 filesystemID;
    UInt16 signature;
    UInt16 driveNumber;
    FSIORefNum driverRefNum;
};
#pragma pack(pop)
typedef struct FSVolumeInfo FSVolumeInfo;
typedef FSVolumeInfo *FSVolumeInfoPtr;

#pragma pack(push, 2)
struct FSVolumeInfoParam {
    QElemPtr qLink;
    SInt16 qType;
    SInt16 ioTrap;
    Ptr ioCmdAddr;
    IOCompletionUPP ioCompletion;
    volatile OSErr ioResult;
    StringPtr ioNamePtr;
    FSVolumeRefNum ioVRefNum;
    UInt32 volumeIndex;
    FSVolumeInfoBitmap whichInfo;
    FSVolumeInfo *volumeInfo;
    HFSUniStr255 *volumeName;
    FSRef *ref;
};
#pragma pack(pop)
typedef struct FSVolumeInfoParam FSVolumeInfoParam;
typedef FSVolumeInfoParam *FSVolumeInfoParamPtr;

#pragma pack(push, 2)
struct GetVolParmsInfoBuffer {
    SInt16 vMVersion;
    SInt32 vMAttrib;
    Handle vMLocalHand;
    SInt32 vMServerAdr;
    SInt32 vMVolumeGrade;
    SInt16 vMForeignPrivID;
    SInt32 vMExtendedAttributes;
    void *vMDeviceID;
    UniCharCount vMMaxNameLength;
};
#pragma pack(pop)
typedef struct GetVolParmsInfoBuffer GetVolParmsInfoBuffer;
typedef OSType VolumeType;

enum {
    AppleShareMediaType = 'afpm'
};

#pragma pack(push, 2)
struct VolMountInfoHeader {
    SInt16 length;
    VolumeType media;
};
#pragma pack(pop)
typedef struct VolMountInfoHeader VolMountInfoHeader;
typedef VolMountInfoHeader *VolMountInfoPtr;

#pragma pack(push, 2)
struct VolumeMountInfoHeader {
    SInt16 length;
    VolumeType media;
    SInt16 flags;
};
#pragma pack(pop)
typedef struct VolumeMountInfoHeader VolumeMountInfoHeader;
typedef VolumeMountInfoHeader *VolumeMountInfoHeaderPtr;

enum {
    volMountNoLoginMsgFlagBit = 0,
    volMountNoLoginMsgFlagMask = 1,
    volMountExtendedFlagsBit = 7,
    volMountExtendedFlagsMask = 128,
    volMountInteractBit = 15,
    volMountInteractMask = 32768,
    volMountChangedBit = 14,
    volMountChangedMask = 16384,
    volMountFSReservedMask = 255,
    volMountSysReservedMask = 65280
};

#pragma pack(push, 2)
struct AFPVolMountInfo {
    SInt16 length;
    VolumeType media;
    SInt16 flags;
    SInt8 nbpInterval;
    SInt8 nbpCount;
    SInt16 uamType;
    SInt16 zoneNameOffset;
    SInt16 serverNameOffset;
    SInt16 volNameOffset;
    SInt16 userNameOffset;
    SInt16 userPasswordOffset;
    SInt16 volPasswordOffset;
    char AFPData[144];
};
#pragma pack(pop)
typedef struct AFPVolMountInfo AFPVolMountInfo;
typedef AFPVolMountInfo *AFPVolMountInfoPtr;

#pragma pack(push, 2)
struct AFPXVolMountInfo {
    SInt16 length;
    VolumeType media;
    SInt16 flags;
    SInt8 nbpInterval;
    SInt8 nbpCount;
    SInt16 uamType;
    SInt16 zoneNameOffset;
    SInt16 serverNameOffset;
    SInt16 volNameOffset;
    SInt16 userNameOffset;
    SInt16 userPasswordOffset;
    SInt16 volPasswordOffset;
    SInt16 extendedFlags;
    SInt16 uamNameOffset;
    SInt16 alternateAddressOffset;
    char AFPData[176];
};
#pragma pack(pop)
typedef struct AFPXVolMountInfo AFPXVolMountInfo;
typedef AFPXVolMountInfo *AFPXVolMountInfoPtr;

enum {
    kAFPExtendedFlagsAlternateAddressMask = 1
};

enum {
    kAFPTagTypeIP = 1,
    kAFPTagTypeIPPort = 2,
    kAFPTagTypeDDP = 3,
    kAFPTagTypeDNS = 4
};

enum {
    kAFPTagLengthIP = 6,
    kAFPTagLengthIPPort = 8,
    kAFPTagLengthDDP = 6
};

struct AFPTagData {
    UInt8 fLength;
    UInt8 fType;
    UInt8 fData[1];
};
typedef struct AFPTagData AFPTagData;

struct AFPAlternateAddress {
    UInt8 fVersion;
    UInt8 fAddressCount;
    UInt8 fAddressList[1];
};
typedef struct AFPAlternateAddress AFPAlternateAddress;

enum {
    kLargeIconSize = 256,
    kLarge4BitIconSize = 512,
    kLarge8BitIconSize = 1024,
    kSmallIconSize = 64,
    kSmall4BitIconSize = 128,
    kSmall8BitIconSize = 256
};
extern IOCompletionUPP NewIOCompletionUPP(IOCompletionProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeIOCompletionUPP(IOCompletionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeIOCompletionUPP(ParmBlkPtr paramBlock, IOCompletionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSMakeFSRefUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, TextEncoding textEncodingHint, FSRef *newRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBMakeFSRefUnicodeSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBMakeFSRefUnicodeAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCompareFSRefs(const FSRef *ref1, const FSRef *ref2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCompareFSRefsSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCompareFSRefsAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCreateFileUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCreateFileUnicodeSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCreateFileUnicodeAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCreateDirectoryUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec, UInt32 *newDirID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCreateDirectoryUnicodeSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCreateDirectoryUnicodeAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSDeleteObject(const FSRef *ref) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBDeleteObjectSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBDeleteObjectAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSUnlinkObject(const FSRef *ref) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSErr PBUnlinkObjectSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern void PBUnlinkObjectAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSErr FSMoveObject(const FSRef *ref, const FSRef *destDirectory, FSRef *newRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBMoveObjectSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBMoveObjectAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSExchangeObjects(const FSRef *ref, const FSRef *destRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBExchangeObjectsSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBExchangeObjectsAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum {
    kFSReplaceObjectDefaultOptions = 0,
    kFSReplaceObjectReplaceMetadata = 1,
    kFSReplaceObjectSaveOriginalAsABackup = 2,
    kFSReplaceObjectReplacePermissionInfo = 4,
    kFSReplaceObjectPreservePermissionInfo = 8,
    kFSReplaceObjectDoNotCheckObjectWriteAccess = 16
};
extern OSStatus FSReplaceObject(const FSRef *originalObject, const FSRef *replacementObject, CFStringRef newName, CFStringRef temporaryName, const FSRef *temporaryDirectory, OptionBits flags, FSRef *resultObject) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSPathReplaceObject(const char *originalObjectPath, const char *replacementObjectPath, CFStringRef newName, CFStringRef temporaryName, const char *temporaryDirectoryPath, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSGetTemporaryDirectoryForReplaceObject(const FSRef *originalObject, FSRef *temporaryDirectory, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSPathGetTemporaryDirectoryForReplaceObject(const char *originalObjectPath, char *temporaryDirectoryPath, UInt32 maxPathSize, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSErr FSRenameUnicode(const FSRef *ref, UniCharCount nameLength, const UniChar *name, TextEncoding textEncodingHint, FSRef *newRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBRenameUnicodeSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBRenameUnicodeAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetCatalogInfo(const FSRef *ref, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfo, HFSUniStr255 *outName, FSSpecPtr fsSpec, FSRef *parentRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetCatalogInfoSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetCatalogInfoAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSSetCatalogInfo(const FSRef *ref, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBSetCatalogInfoSync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBSetCatalogInfoAsync(FSRefParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSOpenIterator(const FSRef *container, FSIteratorFlags iteratorFlags, FSIterator *iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBOpenIteratorSync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBOpenIteratorAsync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCloseIterator(FSIterator iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCloseIteratorSync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCloseIteratorAsync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetCatalogInfoBulk(FSIterator iterator, ItemCount maximumObjects, ItemCount *actualObjects, Boolean *containerChanged, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfos, FSRef *refs, FSSpecPtr specs, HFSUniStr255 *names) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetCatalogInfoBulkSync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetCatalogInfoBulkAsync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCatalogSearch(FSIterator iterator, const FSSearchParams *searchCriteria, ItemCount maximumObjects, ItemCount *actualObjects, Boolean *containerChanged, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfos, FSRef *refs, FSSpecPtr specs, HFSUniStr255 *names) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCatalogSearchSync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCatalogSearchAsync(FSCatalogBulkParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FSCreateFileAndOpenForkUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, FSIORefNum *forkRefNum, FSRef *newRef) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus PBCreateFileAndOpenForkUnicodeSync(FSRefForkIOParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern void PBCreateFileAndOpenForkUnicodeAsync(FSRefForkIOParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSErr FSCreateFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCreateForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCreateForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSDeleteFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBDeleteForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBDeleteForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSIterateForks(const FSRef *ref, CatPositionRec *forkIterator, HFSUniStr255 *forkName, SInt64 *forkSize, UInt64 *forkPhysicalSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBIterateForksSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBIterateForksAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSOpenFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, FSIORefNum *forkRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBOpenForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBOpenForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSReadFork(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, ByteCount requestCount, void *buffer, ByteCount *actualCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBReadForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBReadForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSWriteFork(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, ByteCount requestCount, const void *buffer, ByteCount *actualCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBWriteForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBWriteForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetForkPosition(FSIORefNum forkRefNum, SInt64 *position) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetForkPositionSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetForkPositionAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSSetForkPosition(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBSetForkPositionSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBSetForkPositionAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetForkSize(FSIORefNum forkRefNum, SInt64 *forkSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetForkSizeSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetForkSizeAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSSetForkSize(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBSetForkSizeSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBSetForkSizeAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSAllocateFork(FSIORefNum forkRefNum, FSAllocationFlags flags, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *actualCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBAllocateForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBAllocateForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSFlushFork(FSIORefNum forkRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBFlushForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBFlushForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCloseFork(FSIORefNum forkRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBCloseForkSync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBCloseForkAsync(FSForkIOParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetForkCBInfo(FSIORefNum desiredRefNum, FSVolumeRefNum volume, short *iterator, FSIORefNum *actualRefNum, FSForkInfo *forkInfo, FSRef *ref, HFSUniStr255 *outForkName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetForkCBInfoSync(FSForkCBInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetForkCBInfoAsync(FSForkCBInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FSLockRange(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *rangeStart) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus PBXLockRangeSync(FSRangeLockParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus PBXLockRangeAsync(FSRangeLockParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSUnlockRange(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *rangeStart) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus PBXUnlockRangeSync(FSRangeLockParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus PBXUnlockRangeAsync(FSRangeLockParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSErr FSGetVolumeInfo(FSVolumeRefNum volume, ItemCount volumeIndex, FSVolumeRefNum *actualVolume, FSVolumeInfoBitmap whichInfo, FSVolumeInfo *info, HFSUniStr255 *volumeName, FSRef *rootDirectory) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBGetVolumeInfoSync(FSVolumeInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBGetVolumeInfoAsync(FSVolumeInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSSetVolumeInfo(FSVolumeRefNum volume, FSVolumeInfoBitmap whichInfo, const FSVolumeInfo *info) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PBSetVolumeInfoSync(FSVolumeInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PBSetVolumeInfoAsync(FSVolumeInfoParam *paramBlock) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetDataForkName(HFSUniStr255 *dataForkName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSGetResourceForkName(HFSUniStr255 *resourceForkName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FSRefMakePath(const FSRef *ref, UInt8 *path, UInt32 pathBufferSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FSPathMakeRef(const UInt8 *path, FSRef *ref, Boolean *isDirectory) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum {
    kFSPathMakeRefDefaultOptions = 0,
    kFSPathMakeRefDoNotFollowLeafSymlink = 1
};
extern OSStatus FSPathMakeRefWithOptions(const UInt8 *path, OptionBits options, FSRef *ref, Boolean *isDirectory) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern Boolean FSIsFSRefValid(const FSRef *ref) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
typedef UInt32 FNMessage;

enum {
    kFNDirectoryModifiedMessage = 1
};
extern OSStatus FNNotify(const FSRef *ref, FNMessage message, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FNNotifyByPath(const UInt8 *path, FNMessage message, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus FNNotifyAll(FNMessage message, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
struct OpaqueFNSubscriptionRef;
typedef struct OpaqueFNSubscriptionRef *FNSubscriptionRef;

enum {
    kFNNoImplicitAllSubscription = (1 << 0),
    kFNNotifyInBackground = (1 << 1)
};
typedef void (*FNSubscriptionProcPtr)(FNMessage, OptionBits, void *, FNSubscriptionRef);
typedef FNSubscriptionProcPtr FNSubscriptionUPP;
extern FNSubscriptionUPP NewFNSubscriptionUPP(FNSubscriptionProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern void DisposeFNSubscriptionUPP(FNSubscriptionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern void InvokeFNSubscriptionUPP(FNMessage message, OptionBits flags, void *refcon, FNSubscriptionRef subscription, FNSubscriptionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern OSStatus FNSubscribe(const FSRef *directoryRef, FNSubscriptionUPP callback, void *refcon, OptionBits flags, FNSubscriptionRef *subscription) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern OSStatus FNSubscribeByPath(const UInt8 *directoryPath, FNSubscriptionUPP callback, void *refcon, OptionBits flags, FNSubscriptionRef *subscription) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern OSStatus FNUnsubscribe(FNSubscriptionRef subscription) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern OSStatus FNGetDirectoryForSubscription(FNSubscriptionRef subscription, FSRef *ref) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));

enum {
    kAsyncMountInProgress = 1,
    kAsyncMountComplete = 2,
    kAsyncUnmountInProgress = 3,
    kAsyncUnmountComplete = 4,
    kAsyncEjectInProgress = 5,
    kAsyncEjectComplete = 6
};
typedef UInt32 FSMountStatus;
typedef UInt32 FSEjectStatus;
typedef UInt32 FSUnmountStatus;
struct OpaqueFSVolumeOperation;
typedef struct OpaqueFSVolumeOperation *FSVolumeOperation;
typedef void (*FSVolumeMountProcPtr)(FSVolumeOperation, void *, OSStatus, FSVolumeRefNum);
typedef void (*FSVolumeUnmountProcPtr)(FSVolumeOperation, void *, OSStatus, FSVolumeRefNum, pid_t);
typedef void (*FSVolumeEjectProcPtr)(FSVolumeOperation, void *, OSStatus, FSVolumeRefNum, pid_t);
typedef FSVolumeMountProcPtr FSVolumeMountUPP;
typedef FSVolumeUnmountProcPtr FSVolumeUnmountUPP;
typedef FSVolumeEjectProcPtr FSVolumeEjectUPP;
extern FSVolumeMountUPP NewFSVolumeMountUPP(FSVolumeMountProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern FSVolumeUnmountUPP NewFSVolumeUnmountUPP(FSVolumeUnmountProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern FSVolumeEjectUPP NewFSVolumeEjectUPP(FSVolumeEjectProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void DisposeFSVolumeMountUPP(FSVolumeMountUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void DisposeFSVolumeUnmountUPP(FSVolumeUnmountUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void DisposeFSVolumeEjectUPP(FSVolumeEjectUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void InvokeFSVolumeMountUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum mountedVolumeRefNum, FSVolumeMountUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void InvokeFSVolumeUnmountUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum volumeRefNum, pid_t dissenter, FSVolumeUnmountUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern void InvokeFSVolumeEjectUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum volumeRefNum, pid_t dissenter, FSVolumeEjectUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));

enum {
    kFSMountServerMarkDoNotDisplay = (1 << 0),
    kFSMountServerMountOnMountDir = (1 << 2),
    kFSMountServerSuppressConnectionUI = (1 << 6)
};

enum {
    kFSMountServerMountWithoutNotification = (1 << 1)
};

enum {
    kFSEjectVolumeForceEject = (1 << 0)
};

enum {
    kFSUnmountVolumeForceUnmount = (1 << 0)
};
extern OSStatus FSCreateVolumeOperation(FSVolumeOperation *volumeOp) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSDisposeVolumeOperation(FSVolumeOperation volumeOp) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSMountLocalVolumeSync(CFStringRef diskID, CFURLRef mountDir, FSVolumeRefNum *mountedVolumeRefNum, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSMountLocalVolumeAsync(CFStringRef diskID, CFURLRef mountDir, FSVolumeOperation volumeOp, void *clientData, OptionBits flags, FSVolumeMountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSMountServerVolumeSync(CFURLRef url, CFURLRef mountDir, CFStringRef user, CFStringRef password, FSVolumeRefNum *mountedVolumeRefNum, OptionBits flags) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSMountServerVolumeAsync(CFURLRef url, CFURLRef mountDir, CFStringRef user, CFStringRef password, FSVolumeOperation volumeOp, void *clientData, OptionBits flags, FSVolumeMountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSGetAsyncMountStatus(FSVolumeOperation volumeOp, FSMountStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *mountedVolumeRefNum, void **clientData) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSUnmountVolumeSync(FSVolumeRefNum vRefNum, OptionBits flags, pid_t *dissenter) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSUnmountVolumeAsync(FSVolumeRefNum vRefNum, OptionBits flags, FSVolumeOperation volumeOp, void *clientData, FSVolumeUnmountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSGetAsyncUnmountStatus(FSVolumeOperation volumeOp, FSUnmountStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *volumeRefNum, pid_t *dissenter, void **clientData) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSCancelVolumeOperation(FSVolumeOperation volumeOp) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSEjectVolumeSync(FSVolumeRefNum vRefNum, OptionBits flags, pid_t *dissenter) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSEjectVolumeAsync(FSVolumeRefNum vRefNum, OptionBits flags, FSVolumeOperation volumeOp, void *clientData, FSVolumeEjectUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSGetAsyncEjectStatus(FSVolumeOperation volumeOp, FSEjectStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *volumeRefNum, pid_t *dissenter, void **clientData) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSCopyDiskIDForVolume(FSVolumeRefNum vRefNum, CFStringRef *diskID) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSStatus FSCopyURLForVolume(FSVolumeRefNum vRefNum, CFURLRef *url) API_DEPRECATED("No longer supported.", macos(10.3, 10.8), ios(27.0, 27.0));
extern OSStatus FSGetVolumeForDiskID(CFStringRef diskID, FSVolumeRefNum *vRefNum) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSCopyDADiskForVolume(FSVolumeRefNum vRefNum, DADiskRef *disk) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSGetVolumeForDADisk(DADiskRef disk, FSVolumeRefNum *vRefNum) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
struct __FSFileOperation;
typedef struct __FSFileOperation *FSFileOperationRef;
typedef UInt32 FSFileOperationStage;

#pragma pack(push, 2)
struct FSFileOperationClientContext {
    CFIndex version;
    void *info;
    CFAllocatorRetainCallBack retain;
    CFAllocatorReleaseCallBack release;
    CFAllocatorCopyDescriptionCallBack copyDescription;
};
#pragma pack(pop)
typedef struct FSFileOperationClientContext FSFileOperationClientContext;
typedef void (*FSFileOperationStatusProcPtr)(FSFileOperationRef, const FSRef *, FSFileOperationStage, OSStatus, CFDictionaryRef, void *);
typedef void (*FSPathFileOperationStatusProcPtr)(FSFileOperationRef, const char *, FSFileOperationStage, OSStatus, CFDictionaryRef, void *);

enum {
    kFSFileOperationDefaultOptions = 0,
    kFSFileOperationOverwrite = 1,
    kFSFileOperationSkipSourcePermissionErrors = 2,
    kFSFileOperationDoNotMoveAcrossVolumes = 4,
    kFSFileOperationSkipPreflight = 8
};

enum {
    kFSOperationStageUndefined = 0,
    kFSOperationStagePreflighting = 1,
    kFSOperationStageRunning = 2,
    kFSOperationStageComplete = 3
};
extern const CFStringRef kFSOperationTotalBytesKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationBytesCompleteKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationBytesRemainingKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationTotalObjectsKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationObjectsCompleteKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationObjectsRemainingKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationTotalUserVisibleObjectsKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationUserVisibleObjectsCompleteKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationUserVisibleObjectsRemainingKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern const CFStringRef kFSOperationThroughputKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSCopyObjectSync(const FSRef *source, const FSRef *destDir, CFStringRef destName, FSRef *target, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSMoveObjectSync(const FSRef *source, const FSRef *destDir, CFStringRef destName, FSRef *target, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSMoveObjectToTrashSync(const FSRef *source, FSRef *target, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSPathCopyObjectSync(const char *sourcePath, const char *destDirPath, CFStringRef destName, char **targetPath, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSPathMoveObjectSync(const char *sourcePath, const char *destDirPath, CFStringRef destName, char **targetPath, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSPathMoveObjectToTrashSync(const char *sourcePath, char **targetPath, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern CFTypeID FSFileOperationGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern FSFileOperationRef FSFileOperationCreate(CFAllocatorRef alloc) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileOperationScheduleWithRunLoop(FSFileOperationRef fileOp, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileOperationUnscheduleFromRunLoop(FSFileOperationRef fileOp, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSCopyObjectAsync(FSFileOperationRef fileOp, const FSRef *source, const FSRef *destDir, CFStringRef destName, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSMoveObjectAsync(FSFileOperationRef fileOp, const FSRef *source, const FSRef *destDir, CFStringRef destName, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSMoveObjectToTrashAsync(FSFileOperationRef fileOp, const FSRef *source, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSPathCopyObjectAsync(FSFileOperationRef fileOp, const char *sourcePath, const char *destDirPath, CFStringRef destName, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSPathMoveObjectAsync(FSFileOperationRef fileOp, const char *sourcePath, const char *destDirPath, CFStringRef destName, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSPathMoveObjectToTrashAsync(FSFileOperationRef fileOp, const char *sourcePath, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSFileOperationCancel(FSFileOperationRef fileOp) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileOperationCopyStatus(FSFileOperationRef fileOp, FSRef *currentItem, FSFileOperationStage *stage, OSStatus *error, CFDictionaryRef *statusDictionary, void **info) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSPathFileOperationCopyStatus(FSFileOperationRef fileOp, char **currentItem, FSFileOperationStage *stage, OSStatus *error, CFDictionaryRef *statusDictionary, void **info) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern CFStringRef FSCreateStringFromHFSUniStr(CFAllocatorRef alloc, const HFSUniStr255 *uniStr) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSGetHFSUniStrFromString(CFStringRef theString, HFSUniStr255 *uniStr) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern CFTypeID FSFileSecurityGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern FSFileSecurityRef FSFileSecurityCreate(CFAllocatorRef alloc) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern FSFileSecurityRef FSFileSecurityCreateWithFSPermissionInfo(CFAllocatorRef alloc, const FSPermissionInfo *permissions) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern FSFileSecurityRef FSFileSecurityRefCreateCopy(CFAllocatorRef alloc, FSFileSecurityRef fileSec) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityGetOwnerUUID(FSFileSecurityRef fileSec, CFUUIDBytes *owner) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetOwnerUUID(FSFileSecurityRef fileSec, const CFUUIDBytes *owner) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityGetGroupUUID(FSFileSecurityRef fileSec, CFUUIDBytes *group) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetGroupUUID(FSFileSecurityRef fileSec, const CFUUIDBytes *group) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityCopyAccessControlList(FSFileSecurityRef fileSec, acl_t *accessControlList) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetAccessControlList(FSFileSecurityRef fileSec, acl_t accessControlList) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityGetOwner(FSFileSecurityRef fileSec, UInt32 *owner) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetOwner(FSFileSecurityRef fileSec, UInt32 owner) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityGetGroup(FSFileSecurityRef fileSec, UInt32 *group) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetGroup(FSFileSecurityRef fileSec, UInt32 group) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecurityGetMode(FSFileSecurityRef fileSec, UInt16 *mode) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSStatus FSFileSecuritySetMode(FSFileSecurityRef fileSec, UInt16 mode) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));

enum {
    pleaseCacheBit = 4,
    pleaseCacheMask = 16,
    noCacheBit = 5,
    noCacheMask = 32,
    rdVerifyBit = 6,
    rdVerifyMask = 64,
    rdVerify = 64,
    forceReadBit = 6,
    forceReadMask = 64,
    newLineBit = 7,
    newLineMask = 128,
    newLineCharMask = 65280
};

enum {
    kOwnerID2Name = 1,
    kGroupID2Name = 2,
    kOwnerName2ID = 3,
    kGroupName2ID = 4,
    kReturnNextUser = 1,
    kReturnNextGroup = 2,
    kReturnNextUG = 3
};

enum {
    kVCBFlagsIdleFlushBit = 3,
    kVCBFlagsIdleFlushMask = 8,
    kVCBFlagsHFSPlusAPIsBit = 4,
    kVCBFlagsHFSPlusAPIsMask = 16,
    kVCBFlagsHardwareGoneBit = 5,
    kVCBFlagsHardwareGoneMask = 32,
    kVCBFlagsVolumeDirtyBit = 15,
    kVCBFlagsVolumeDirtyMask = 32768
};

enum {
    kioVAtrbDefaultVolumeBit = 5,
    kioVAtrbDefaultVolumeMask = 32,
    kioVAtrbFilesOpenBit = 6,
    kioVAtrbFilesOpenMask = 64,
    kioVAtrbHardwareLockedBit = 7,
    kioVAtrbHardwareLockedMask = 128,
    kioVAtrbSoftwareLockedBit = 15,
    kioVAtrbSoftwareLockedMask = 32768
};

enum {
    kioFlAttribLockedBit = 0,
    kioFlAttribLockedMask = 1,
    kioFlAttribResOpenBit = 2,
    kioFlAttribResOpenMask = 4,
    kioFlAttribDataOpenBit = 3,
    kioFlAttribDataOpenMask = 8,
    kioFlAttribDirBit = 4,
    kioFlAttribDirMask = 16,
    ioDirFlg = 4,
    ioDirMask = 16,
    kioFlAttribCopyProtBit = 6,
    kioFlAttribCopyProtMask = 64,
    kioFlAttribFileOpenBit = 7,
    kioFlAttribFileOpenMask = 128,
    kioFlAttribInSharedBit = 2,
    kioFlAttribInSharedMask = 4,
    kioFlAttribMountedBit = 3,
    kioFlAttribMountedMask = 8,
    kioFlAttribSharePointBit = 5,
    kioFlAttribSharePointMask = 32
};

enum {
    kioFCBWriteBit = 8,
    kioFCBWriteMask = 256,
    kioFCBResourceBit = 9,
    kioFCBResourceMask = 512,
    kioFCBWriteLockedBit = 10,
    kioFCBWriteLockedMask = 1024,
    kioFCBLargeFileBit = 11,
    kioFCBLargeFileMask = 2048,
    kioFCBSharedWriteBit = 12,
    kioFCBSharedWriteMask = 4096,
    kioFCBFileLockedBit = 13,
    kioFCBFileLockedMask = 8192,
    kioFCBOwnClumpBit = 14,
    kioFCBOwnClumpMask = 16384,
    kioFCBModifiedBit = 15,
    kioFCBModifiedMask = 32768
};

enum {
    kForkInfoFlagsWriteBit = (kioFCBWriteBit - 8),
    kForkInfoFlagsWriteMask = (1 << kForkInfoFlagsWriteBit),
    kForkInfoFlagsResourceBit = (kioFCBResourceBit - 8),
    kForkInfoFlagsResourceMask = (1 << kForkInfoFlagsResourceBit),
    kForkInfoFlagsWriteLockedBit = (kioFCBWriteLockedBit - 8),
    kForkInfoFlagsWriteLockedMask = (1 << kForkInfoFlagsWriteLockedBit),
    kForkInfoFlagsLargeFileBit = (kioFCBLargeFileBit - 8),
    kForkInfoFlagsLargeFileMask = (1 << kForkInfoFlagsLargeFileBit),
    kForkInfoFlagsSharedWriteBit = (kioFCBSharedWriteBit - 8),
    kForkInfoFlagsSharedWriteMask = (1 << kForkInfoFlagsSharedWriteBit),
    kForkInfoFlagsFileLockedBit = (kioFCBFileLockedBit - 8),
    kForkInfoFlagsFileLockedMask = (1 << kForkInfoFlagsFileLockedBit),
    kForkInfoFlagsOwnClumpBit = (kioFCBOwnClumpBit - 8),
    kForkInfoFlagsOwnClumpMask = (1 << kForkInfoFlagsOwnClumpBit),
    kForkInfoFlagsModifiedBit = (kioFCBModifiedBit - 8),
    kForkInfoFlagsModifiedMask = (1 << kForkInfoFlagsModifiedBit)
};

enum {
    kioACUserNoSeeFolderBit = 0,
    kioACUserNoSeeFolderMask = 1,
    kioACUserNoSeeFilesBit = 1,
    kioACUserNoSeeFilesMask = 2,
    kioACUserNoMakeChangesBit = 2,
    kioACUserNoMakeChangesMask = 4,
    kioACUserNotOwnerBit = 7,
    kioACUserNotOwnerMask = 128
};

enum {
    kioACAccessOwnerBit = 31,
    kioACAccessOwnerMask = (int)2147483648U,
    kioACAccessBlankAccessBit = 28,
    kioACAccessBlankAccessMask = 268435456,
    kioACAccessUserWriteBit = 26,
    kioACAccessUserWriteMask = 67108864,
    kioACAccessUserReadBit = 25,
    kioACAccessUserReadMask = 33554432,
    kioACAccessUserSearchBit = 24,
    kioACAccessUserSearchMask = 16777216,
    kioACAccessEveryoneWriteBit = 18,
    kioACAccessEveryoneWriteMask = 262144,
    kioACAccessEveryoneReadBit = 17,
    kioACAccessEveryoneReadMask = 131072,
    kioACAccessEveryoneSearchBit = 16,
    kioACAccessEveryoneSearchMask = 65536,
    kioACAccessGroupWriteBit = 10,
    kioACAccessGroupWriteMask = 1024,
    kioACAccessGroupReadBit = 9,
    kioACAccessGroupReadMask = 512,
    kioACAccessGroupSearchBit = 8,
    kioACAccessGroupSearchMask = 256,
    kioACAccessOwnerWriteBit = 2,
    kioACAccessOwnerWriteMask = 4,
    kioACAccessOwnerReadBit = 1,
    kioACAccessOwnerReadMask = 2,
    kioACAccessOwnerSearchBit = 0,
    kioACAccessOwnerSearchMask = 1,
    kfullPrivileges = 458759,
    kownerPrivileges = 7
};
extern OSStatus FSGetVolumeParms(FSVolumeRefNum volume, GetVolParmsInfoBuffer *buffer, ByteCount bufferSize) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSGetVolumeMountInfoSize(FSVolumeRefNum volume, ByteCount *size) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSGetVolumeMountInfo(FSVolumeRefNum volume, BytePtr buffer, ByteCount bufferSize, ByteCount *actualSize) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSVolumeMount(BytePtr buffer, FSVolumeRefNum *mountedVolume) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSFlushVolume(FSVolumeRefNum vRefNum) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFlushVolumeSync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFlushVolumeAsync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFSCopyFileSync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFSCopyFileAsync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus FSResolveNodeID(FSVolumeRefNum volume, UInt32 nodeID, FSRefPtr newRef) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFSResolveNodeIDSync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSStatus PBFSResolveNodeIDAsync(FSRefParamPtr paramBlock) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

#ifdef __cplusplus
}
#endif
