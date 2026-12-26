/*
 * HFS and HFS Plus volumes as they are on a disk. Apple's Technical Note
 * TN1150 describes HFS Plus, and Inside Macintosh: Files the older HFS. All
 * numbers on the disk are big-endian, and nothing is between the fields.
 */
#ifndef _SYSROOT_HFS_HFS_FORMAT_H
#define _SYSROOT_HFS_HFS_FORMAT_H

#include <hfs/hfs_unistr.h>
#include <sys/types.h>
#include <uuid/uuid.h>

#define _SYSROOT_HFS_LAYOUT __attribute__((__aligned__(2), __packed__))

/* What a volume starts with: 'BD', 'H+' or 'HX'; the version of its format;
 * and who had it mounted last: '10.0', 'HFSJ', or 'FSK!' for fsck. */
enum {
    kHFSSigWord = 0x4244,
    kHFSPlusSigWord = 0x482b,
    kHFSXSigWord = 0x4858,
    kHFSPlusVersion = 4,
    kHFSXVersion = 5,
    kHFSPlusMountVersion = 0x31302e30,
    kHFSJMountVersion = 0x4846534a,
    kFSKMountVersion = 0x46534b21
};

/* The Finder types and creators of links: 'hlnk' of 'hfs+', and 'slnk' of
 * 'rhap'. */
enum {
    kHardLinkFileType = 0x686c6e6b,
    kHFSPlusCreator = 0x6866732b,
    kSymLinkFileType = 0x736c6e6b,
    kSymLinkCreator = 0x72686170
};

/* The longest names. */
enum {
    kHFSMaxVolumeNameChars = 27,
    kHFSMaxFileNameChars = 31,
    kHFSPlusMaxFileNameChars = 255,
    kHFSMaxAttrNameLen = 127
};

/* The hidden folders that what hard links stand for is in, and how the names
 * in them start. The first name has four U+2400 before it, and the second a
 * return after it. */
#define HFSPLUSMETADATAFOLDER "\xe2\x90\x80\xe2\x90\x80\xe2\x90\x80\xe2\x90\x80HFS+ Private Data"
#define HFSPLUS_DIR_METADATA_FOLDER ".HFS+ Private Directory Data\xd"
#define HFS_INODE_PREFIX "iNode"
#define HFS_DIRINODE_PREFIX "dir_"
#define HFS_DELETE_PREFIX "temp"
#define FIRST_LINK_XATTR_NAME "com.apple.system.hfs.firstlink"

/* Extents: runs of blocks. A file's first are in its catalog record, and the
 * others in a B-tree, under these keys. */
enum {
    kHFSExtentDensity = 3,
    kHFSPlusExtentDensity = 8
};
struct HFSExtentDescriptor {
    u_int16_t startBlock;
    u_int16_t blockCount;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSExtentDescriptor HFSExtentDescriptor;
typedef HFSExtentDescriptor HFSExtentRecord[kHFSExtentDensity];
struct HFSPlusExtentDescriptor {
    u_int32_t startBlock;
    u_int32_t blockCount;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusExtentDescriptor HFSPlusExtentDescriptor;
typedef HFSPlusExtentDescriptor HFSPlusExtentRecord[kHFSPlusExtentDensity];
struct HFSExtentKey {
    u_int8_t keyLength;
    u_int8_t forkType;
    u_int32_t fileID;
    u_int16_t startBlock;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSExtentKey HFSExtentKey;
struct HFSPlusExtentKey {
    u_int16_t keyLength;
    u_int8_t forkType;
    u_int8_t pad;
    u_int32_t fileID;
    u_int32_t startBlock;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusExtentKey HFSPlusExtentKey;

/* A fork: how long, and where. */
struct HFSPlusForkData {
    u_int64_t logicalSize;
    u_int32_t clumpSize;
    u_int32_t totalBlocks;
    HFSPlusExtentRecord extents;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusForkData HFSPlusForkData;

/* What the Finder keeps of a file and of a folder. */
struct FndrFileInfo {
    u_int32_t fdType;
    u_int32_t fdCreator;
    u_int16_t fdFlags;
    struct {
        int16_t v;
        int16_t h;
    } fdLocation;
    int16_t opaque;
} _SYSROOT_HFS_LAYOUT;
typedef struct FndrFileInfo FndrFileInfo;
struct FndrDirInfo {
    struct {
        int16_t top;
        int16_t left;
        int16_t bottom;
        int16_t right;
    } frRect;
    unsigned short frFlags;
    struct {
        u_int16_t v;
        u_int16_t h;
    } frLocation;
    int16_t opaque;
} _SYSROOT_HFS_LAYOUT;
typedef struct FndrDirInfo FndrDirInfo;
struct FndrOpaqueInfo {
    int8_t opaque[16];
} _SYSROOT_HFS_LAYOUT;
typedef struct FndrOpaqueInfo FndrOpaqueInfo;
struct FndrExtendedFileInfo {
    u_int32_t document_id;
    u_int32_t date_added;
    u_int16_t extended_flags;
    u_int16_t reserved2;
    u_int32_t write_gen_counter;
} _SYSROOT_HFS_LAYOUT;
struct FndrExtendedDirInfo {
    u_int32_t document_id;
    u_int32_t date_added;
    u_int16_t extended_flags;
    u_int16_t reserved3;
    u_int32_t write_gen_counter;
} _SYSROOT_HFS_LAYOUT;

/* The owner, the flags and the mode of a file, and what depends on its kind. */
struct HFSPlusBSDInfo {
    u_int32_t ownerID;
    u_int32_t groupID;
    u_int8_t adminFlags;
    u_int8_t ownerFlags;
    u_int16_t fileMode;
    union {
        u_int32_t iNodeNum;
        u_int32_t linkCount;
        u_int32_t rawDevice;
    } special;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusBSDInfo HFSPlusBSDInfo;

/* Numbers of the volume's own files and folders. */
enum {
    kHFSRootParentID = 1,
    kHFSRootFolderID = 2,
    kHFSExtentsFileID = 3,
    kHFSCatalogFileID = 4,
    kHFSBadBlockFileID = 5,
    kHFSAllocationFileID = 6,
    kHFSStartupFileID = 7,
    kHFSAttributesFileID = 8,
    kHFSAttributeDataFileID = 13,
    kHFSRepairCatalogFileID = 14,
    kHFSBogusExtentFileID = 15,
    kHFSFirstUserCatalogNodeID = 16
};

/* The catalog: every file and folder, by its folder's number and its name. */
struct HFSCatalogKey {
    u_int8_t keyLength;
    u_int8_t reserved;
    u_int32_t parentID;
    u_int8_t nodeName[kHFSMaxFileNameChars + 1];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSCatalogKey HFSCatalogKey;
struct HFSPlusCatalogKey {
    u_int16_t keyLength;
    u_int32_t parentID;
    HFSUniStr255 nodeName;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusCatalogKey HFSPlusCatalogKey;

/* Kinds of record: a folder, a file, and what leads from the number of
 * either to its key. */
enum {
    kHFSFolderRecord = 0x100,
    kHFSFileRecord = 0x200,
    kHFSFolderThreadRecord = 0x300,
    kHFSFileThreadRecord = 0x400,
    kHFSPlusFolderRecord = 1,
    kHFSPlusFileRecord = 2,
    kHFSPlusFolderThreadRecord = 3,
    kHFSPlusFileThreadRecord = 4
};

/* Bits of a record's flags. */
enum {
    kHFSFileLockedBit = 0,
    kHFSThreadExistsBit = 1,
    kHFSHasAttributesBit = 2,
    kHFSHasSecurityBit = 3,
    kHFSHasFolderCountBit = 4,
    kHFSHasLinkChainBit = 5,
    kHFSHasChildLinkBit = 6,
    kHFSHasDateAddedBit = 7,
    kHFSFastDevPinnedBit = 8,
    kHFSDoNotFastDevPinBit = 9,
    kHFSFastDevCandidateBit = 10,
    kHFSAutoCandidateBit = 11,
    kHFSCatExpandedTimesBit = 12,

    kHFSFileLockedMask = 1 << kHFSFileLockedBit,
    kHFSThreadExistsMask = 1 << kHFSThreadExistsBit,
    kHFSHasAttributesMask = 1 << kHFSHasAttributesBit,
    kHFSHasSecurityMask = 1 << kHFSHasSecurityBit,
    kHFSHasFolderCountMask = 1 << kHFSHasFolderCountBit,
    kHFSHasLinkChainMask = 1 << kHFSHasLinkChainBit,
    kHFSHasChildLinkMask = 1 << kHFSHasChildLinkBit,
    kHFSHasDateAddedMask = 1 << kHFSHasDateAddedBit,
    kHFSFastDevPinnedMask = 1 << kHFSFastDevPinnedBit,
    kHFSDoNotFastDevPinMask = 1 << kHFSDoNotFastDevPinBit,
    kHFSFastDevCandidateMask = 1 << kHFSFastDevCandidateBit,
    kHFSAutoCandidateMask = 1 << kHFSAutoCandidateBit,
    kHFSCatExpandedTimesMask = 1 << kHFSCatExpandedTimesBit
};

struct HFSCatalogFolder {
    int16_t recordType;
    u_int16_t flags;
    u_int16_t valence;
    u_int32_t folderID;
    u_int32_t createDate;
    u_int32_t modifyDate;
    u_int32_t backupDate;
    FndrDirInfo userInfo;
    FndrOpaqueInfo finderInfo;
    u_int32_t reserved[4];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSCatalogFolder HFSCatalogFolder;
struct HFSPlusCatalogFolder {
    int16_t recordType;
    u_int16_t flags;
    u_int32_t valence;
    u_int32_t folderID;
    u_int32_t createDate;
    u_int32_t contentModDate;
    u_int32_t attributeModDate;
    u_int32_t accessDate;
    u_int32_t backupDate;
    HFSPlusBSDInfo bsdInfo;
    FndrDirInfo userInfo;
    FndrOpaqueInfo finderInfo;
    u_int32_t textEncoding;
    u_int32_t folderCount;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusCatalogFolder HFSPlusCatalogFolder;
struct HFSCatalogFile {
    int16_t recordType;
    u_int8_t flags;
    int8_t fileType;
    FndrFileInfo userInfo;
    u_int32_t fileID;
    u_int16_t dataStartBlock;
    int32_t dataLogicalSize;
    int32_t dataPhysicalSize;
    u_int16_t rsrcStartBlock;
    int32_t rsrcLogicalSize;
    int32_t rsrcPhysicalSize;
    u_int32_t createDate;
    u_int32_t modifyDate;
    u_int32_t backupDate;
    FndrOpaqueInfo finderInfo;
    u_int16_t clumpSize;
    HFSExtentRecord dataExtents;
    HFSExtentRecord rsrcExtents;
    u_int32_t reserved;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSCatalogFile HFSCatalogFile;
struct HFSPlusCatalogFile {
    int16_t recordType;
    u_int16_t flags;
    u_int32_t reserved1;
    u_int32_t fileID;
    u_int32_t createDate;
    u_int32_t contentModDate;
    u_int32_t attributeModDate;
    u_int32_t accessDate;
    u_int32_t backupDate;
    HFSPlusBSDInfo bsdInfo;
    FndrFileInfo userInfo;
    FndrOpaqueInfo finderInfo;
    u_int32_t textEncoding;
    u_int32_t reserved2;
    HFSPlusForkData dataFork;
    HFSPlusForkData resourceFork;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusCatalogFile HFSPlusCatalogFile;
struct HFSCatalogThread {
    int16_t recordType;
    int32_t reserved[2];
    u_int32_t parentID;
    u_int8_t nodeName[kHFSMaxFileNameChars + 1];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSCatalogThread HFSCatalogThread;
struct HFSPlusCatalogThread {
    int16_t recordType;
    int16_t reserved;
    u_int32_t parentID;
    HFSUniStr255 nodeName;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusCatalogThread HFSPlusCatalogThread;

/* Extended attributes: in the record itself, or in blocks of their own. */
enum {
    kHFSPlusAttrInlineData = 0x10,
    kHFSPlusAttrForkData = 0x20,
    kHFSPlusAttrExtents = 0x30
};
struct HFSPlusAttrForkData {
    u_int32_t recordType;
    u_int32_t reserved;
    HFSPlusForkData theFork;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusAttrForkData HFSPlusAttrForkData;
struct HFSPlusAttrExtents {
    u_int32_t recordType;
    u_int32_t reserved;
    HFSPlusExtentRecord extents;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusAttrExtents HFSPlusAttrExtents;
struct HFSPlusAttrData {
    u_int32_t recordType;
    u_int32_t reserved[2];
    u_int32_t attrSize;
    u_int8_t attrData[2];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusAttrData HFSPlusAttrData;
struct HFSPlusAttrInlineData {
    u_int32_t recordType;
    u_int32_t reserved;
    u_int32_t logicalSize;
    u_int8_t userData[2];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusAttrInlineData HFSPlusAttrInlineData;
union HFSPlusAttrRecord {
    u_int32_t recordType;
    HFSPlusAttrInlineData inlineData;
    HFSPlusAttrData attrData;
    HFSPlusAttrForkData forkData;
    HFSPlusAttrExtents overflowExtents;
};
typedef union HFSPlusAttrRecord HFSPlusAttrRecord;
struct HFSPlusAttrKey {
    u_int16_t keyLength;
    u_int16_t pad;
    u_int32_t fileID;
    u_int32_t startBlock;
    u_int16_t attrNameLen;
    u_int16_t attrName[kHFSMaxAttrNameLen];
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusAttrKey HFSPlusAttrKey;

/* The lengths of keys, without the length itself, and the least sizes of the
 * trees' nodes. */
enum {
    kHFSPlusExtentKeyMaximumLength = 10,
    kHFSExtentKeyMaximumLength = 7,
    kHFSPlusCatalogKeyMaximumLength = 516,
    kHFSPlusCatalogKeyMinimumLength = 6,
    kHFSCatalogKeyMaximumLength = 37,
    kHFSCatalogKeyMinimumLength = 6,
    kHFSPlusCatalogMinNodeSize = 4096,
    kHFSPlusExtentMinNodeSize = 512,
    kHFSPlusAttrMinNodeSize = 4096
};
#define kHFSPlusAttrKeyMaximumLength ((size_t)266)
#define kHFSPlusAttrKeyMinimumLength ((size_t)12)

/* Bits of a volume's attributes. */
enum {
    kHFSVolumeHardwareLockBit = 7,
    kHFSVolumeUnmountedBit = 8,
    kHFSVolumeSparedBlocksBit = 9,
    kHFSVolumeNoCacheRequiredBit = 10,
    kHFSBootVolumeInconsistentBit = 11,
    kHFSCatalogNodeIDsReusedBit = 12,
    kHFSVolumeJournaledBit = 13,
    kHFSVolumeInconsistentBit = 14,
    kHFSVolumeSoftwareLockBit = 15,
    kHFSExpandedTimesBit = 29,
    kHFSContentProtectionBit = 30,
    kHFSUnusedNodeFixBit = 31,

    kHFSVolumeHardwareLockMask = 1 << kHFSVolumeHardwareLockBit,
    kHFSVolumeUnmountedMask = 1 << kHFSVolumeUnmountedBit,
    kHFSVolumeSparedBlocksMask = 1 << kHFSVolumeSparedBlocksBit,
    kHFSVolumeNoCacheRequiredMask = 1 << kHFSVolumeNoCacheRequiredBit,
    kHFSBootVolumeInconsistentMask = 1 << kHFSBootVolumeInconsistentBit,
    kHFSCatalogNodeIDsReusedMask = 1 << kHFSCatalogNodeIDsReusedBit,
    kHFSVolumeJournaledMask = 1 << kHFSVolumeJournaledBit,
    kHFSVolumeInconsistentMask = 1 << kHFSVolumeInconsistentBit,
    kHFSVolumeSoftwareLockMask = 1 << kHFSVolumeSoftwareLockBit,
    kHFSExpandedTimesMask = 1 << kHFSExpandedTimesBit,
    kHFSContentProtectionMask = 1 << kHFSContentProtectionBit,
    kHFSUnusedNodeFixMask = 0x80000000,

    /* Those that the older format has room for. */
    kHFSMDBAttributesMask = 0x8380
};

/* When the system began to clear the nodes it no longer uses: in the
 * seconds since 1904 of a volume, and in those since 1970. */
enum {
    kHFSUnusedNodesFixDate = 0xc5ef2480,
    kHFSUnusedNodesFixExpandedDate = 0x49c97400
};

/* The older format's volume, in its third block of 512 bytes. */
struct HFSMasterDirectoryBlock {
    u_int16_t drSigWord;
    u_int32_t drCrDate;
    u_int32_t drLsMod;
    u_int16_t drAtrb;
    u_int16_t drNmFls;
    u_int16_t drVBMSt;
    u_int16_t drAllocPtr;
    u_int16_t drNmAlBlks;
    u_int32_t drAlBlkSiz;
    u_int32_t drClpSiz;
    u_int16_t drAlBlSt;
    u_int32_t drNxtCNID;
    u_int16_t drFreeBks;
    u_int8_t drVN[kHFSMaxVolumeNameChars + 1];
    u_int32_t drVolBkUp;
    u_int16_t drVSeqNum;
    u_int32_t drWrCnt;
    u_int32_t drXTClpSiz;
    u_int32_t drCTClpSiz;
    u_int16_t drNmRtDirs;
    u_int32_t drFilCnt;
    u_int32_t drDirCnt;
    u_int32_t drFndrInfo[8];
    u_int16_t drEmbedSigWord;
    HFSExtentDescriptor drEmbedExtent;
    u_int32_t drXTFlSize;
    HFSExtentRecord drXTExtRec;
    u_int32_t drCTFlSize;
    HFSExtentRecord drCTExtRec;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSMasterDirectoryBlock HFSMasterDirectoryBlock;

/* The current one's, in the same place. */
struct HFSPlusVolumeHeader {
    u_int16_t signature;
    u_int16_t version;
    u_int32_t attributes;
    u_int32_t lastMountedVersion;
    u_int32_t journalInfoBlock;
    u_int32_t createDate;
    u_int32_t modifyDate;
    u_int32_t backupDate;
    u_int32_t checkedDate;
    u_int32_t fileCount;
    u_int32_t folderCount;
    u_int32_t blockSize;
    u_int32_t totalBlocks;
    u_int32_t freeBlocks;
    u_int32_t nextAllocation;
    u_int32_t rsrcClumpSize;
    u_int32_t dataClumpSize;
    u_int32_t nextCatalogID;
    u_int32_t writeCount;
    u_int64_t encodingsBitmap;
    u_int8_t finderInfo[32];
    HFSPlusForkData allocationFile;
    HFSPlusForkData extentsFile;
    HFSPlusForkData catalogFile;
    HFSPlusForkData attributesFile;
    HFSPlusForkData startupFile;
} _SYSROOT_HFS_LAYOUT;
typedef struct HFSPlusVolumeHeader HFSPlusVolumeHeader;

/* B-trees: a key, what each node starts with, and the header in the first. */
enum BTreeKeyLimits {
    kMaxKeyLength = 520
};
union BTreeKey {
    u_int8_t length8;
    u_int16_t length16;
    u_int8_t rawData[kMaxKeyLength + 2];
};
typedef union BTreeKey BTreeKey;
enum {
    kBTLeafNode = -1,
    kBTIndexNode = 0,
    kBTHeaderNode = 1,
    kBTMapNode = 2
};
struct BTNodeDescriptor {
    u_int32_t fLink;
    u_int32_t bLink;
    int8_t kind;
    u_int8_t height;
    u_int16_t numRecords;
    u_int16_t reserved;
} _SYSROOT_HFS_LAYOUT;
typedef struct BTNodeDescriptor BTNodeDescriptor;
struct BTHeaderRec {
    u_int16_t treeDepth;
    u_int32_t rootNode;
    u_int32_t leafRecords;
    u_int32_t firstLeafNode;
    u_int32_t lastLeafNode;
    u_int16_t nodeSize;
    u_int16_t maxKeyLength;
    u_int32_t totalNodes;
    u_int32_t freeNodes;
    u_int16_t reserved1;
    u_int32_t clumpSize;
    u_int8_t btreeType;
    u_int8_t keyCompareType;
    u_int32_t attributes;
    u_int32_t reserved3[16];
} _SYSROOT_HFS_LAYOUT;
typedef struct BTHeaderRec BTHeaderRec;

/* A tree's attributes, and how names are compared: without case or with. */
enum {
    kBTBadCloseMask = 0x1,
    kBTBigKeysMask = 0x2,
    kBTVariableIndexKeysMask = 0x4
};
enum {
    kHFSCaseFolding = 0xcf,
    kHFSBinaryCompare = 0xbc
};

/* Where the journal is. */
#define EXTJNL_CONTENT_TYPE_UUID "4A6F7572-6E61-11AA-AA11-00306543ECAC"
#define JIB_RESERVED_SIZE ((size_t)43)
enum {
    kJIJournalInFSMask = 0x1,
    kJIJournalOnOtherDeviceMask = 0x2,
    kJIJournalNeedInitMask = 0x4
};
struct JournalInfoBlock {
    u_int32_t flags;
    u_int32_t device_signature[8];
    u_int64_t offset;
    u_int64_t size;
    uuid_string_t ext_jnl_uuid;
    char machine_serial_num[48];
    char reserved[JIB_RESERVED_SIZE];
} _SYSROOT_HFS_LAYOUT;
typedef struct JournalInfoBlock JournalInfoBlock;

/* The older format's names have an encoding of their own; a folder's Finder
 * information can say which, with 'enc' above it. -1 if it does not. */
#define SET_HFS_TEXT_ENCODING(encoding) (0x656e6300 | ((encoding) & 0xff))
#define GET_HFS_TEXT_ENCODING(hint) (((hint) & 0xffffff00) == 0x656e6300 ? (hint) & 0xff : 0xffffffffU)

#endif
