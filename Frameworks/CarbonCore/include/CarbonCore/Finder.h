#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kClippingCreator = 'drag',
    kClippingPictureType = 'clpp',
    kClippingTextType = 'clpt',
    kClippingSoundType = 'clps',
    kClippingUnknownType = 'clpu'
};

enum {
    kInternetLocationCreator = 'drag',
    kInternetLocationHTTP = 'ilht',
    kInternetLocationFTP = 'ilft',
    kInternetLocationFile = 'ilfi',
    kInternetLocationMail = 'ilma',
    kInternetLocationNNTP = 'ilnw',
    kInternetLocationAFP = 'ilaf',
    kInternetLocationAppleTalk = 'ilat',
    kInternetLocationNSL = 'ilns',
    kInternetLocationGeneric = 'ilge'
};

enum {
    kCustomIconResource = -16455
};

enum {
    kCustomBadgeResourceType = 'badg',
    kCustomBadgeResourceID = kCustomIconResource,
    kCustomBadgeResourceVersion = 0
};

#pragma pack(push, 2)
struct CustomBadgeResource {
    SInt16 version;
    SInt16 customBadgeResourceID;
    OSType customBadgeType;
    OSType customBadgeCreator;
    OSType windowBadgeType;
    OSType windowBadgeCreator;
    OSType overrideType;
    OSType overrideCreator;
};
#pragma pack(pop)
typedef struct CustomBadgeResource CustomBadgeResource;
typedef CustomBadgeResource *CustomBadgeResourcePtr;
typedef CustomBadgeResourcePtr *CustomBadgeResourceHandle;

enum {
    kRoutingResourceType = 'rout',
    kRoutingResourceID = 0
};

#pragma pack(push, 2)
struct RoutingResourceEntry {
    OSType creator;
    OSType fileType;
    OSType targetFolder;
    OSType destinationFolder;
    OSType reservedField;
};
#pragma pack(pop)
typedef struct RoutingResourceEntry RoutingResourceEntry;
typedef RoutingResourceEntry *RoutingResourcePtr;
typedef RoutingResourcePtr *RoutingResourceHandle;

enum {
    kContainerFolderAliasType = 'fdrp',
    kContainerTrashAliasType = 'trsh',
    kContainerHardDiskAliasType = 'hdsk',
    kContainerFloppyAliasType = 'flpy',
    kContainerServerAliasType = 'srvr',
    kApplicationAliasType = 'adrp',
    kContainerAliasType = 'drop',
    kDesktopPrinterAliasType = 'dtpa',
    kContainerCDROMAliasType = 'cddr',
    kApplicationCPAliasType = 'acdp',
    kApplicationDAAliasType = 'addp',
    kPackageAliasType = 'fpka',
    kAppPackageAliasType = 'fapa'
};

enum {
    kSystemFolderAliasType = 'fasy',
    kAppleMenuFolderAliasType = 'faam',
    kStartupFolderAliasType = 'fast',
    kPrintMonitorDocsFolderAliasType = 'fapn',
    kPreferencesFolderAliasType = 'fapf',
    kControlPanelFolderAliasType = 'fact',
    kExtensionFolderAliasType = 'faex'
};

enum {
    kExportedFolderAliasType = 'faet',
    kDropFolderAliasType = 'fadr',
    kSharedFolderAliasType = 'fash',
    kMountedFolderAliasType = 'famn'
};

enum {
    kIsOnDesk = 1,
    kColor = 14,
    kIsShared = 64,
    kHasNoINITs = 128,
    kHasBeenInited = 256,
    kHasCustomIcon = 1024,
    kIsStationery = 2048,
    kNameLocked = 4096,
    kHasBundle = 8192,
    kIsInvisible = 16384,
    kIsAlias = 32768
};

enum {
    fOnDesk = kIsOnDesk,
    fHasBundle = kHasBundle,
    fInvisible = kIsInvisible
};

enum {
    fTrash = -3,
    fDesktop = -2,
    fDisk = 0
};

enum {
    kExtendedFlagsAreInvalid = 32768,
    kExtendedFlagHasCustomBadge = 256,
    kExtendedFlagObjectIsBusy = 128,
    kExtendedFlagHasRoutingInfo = 4
};

enum {
    kFirstMagicBusyFiletype = 'bzy ',
    kLastMagicBusyFiletype = 0x627a793f
};

enum {
    kMagicBusyCreationDate = 1329266096
};

#pragma pack(push, 2)
struct FileInfo {
    OSType fileType;
    OSType fileCreator;
    UInt16 finderFlags;
    Point location;
    UInt16 reservedField;
};
#pragma pack(pop)
typedef struct FileInfo FileInfo;

struct FolderInfo {
    Rect windowBounds;
    UInt16 finderFlags;
    Point location;
    UInt16 reservedField;
};
typedef struct FolderInfo FolderInfo;

#pragma pack(push, 2)
struct ExtendedFileInfo {
    SInt16 reserved1[4];
    UInt16 extendedFinderFlags;
    SInt16 reserved2;
    SInt32 putAwayFolderID;
};
#pragma pack(pop)
typedef struct ExtendedFileInfo ExtendedFileInfo;

#pragma pack(push, 2)
struct ExtendedFolderInfo {
    Point scrollPosition;
    SInt32 reserved1;
    UInt16 extendedFinderFlags;
    SInt16 reserved2;
    SInt32 putAwayFolderID;
};
#pragma pack(pop)
typedef struct ExtendedFolderInfo ExtendedFolderInfo;

#pragma pack(push, 2)
struct FInfo {
    OSType fdType;
    OSType fdCreator;
    UInt16 fdFlags;
    Point fdLocation;
    SInt16 fdFldr;
};
#pragma pack(pop)
typedef struct FInfo FInfo;

#pragma pack(push, 2)
struct FXInfo {
    SInt16 fdIconID;
    SInt16 fdReserved[3];
    SInt8 fdScript;
    SInt8 fdXFlags;
    SInt16 fdComment;
    SInt32 fdPutAway;
};
#pragma pack(pop)
typedef struct FXInfo FXInfo;

struct DInfo {
    Rect frRect;
    UInt16 frFlags;
    Point frLocation;
    SInt16 frView;
};
typedef struct DInfo DInfo;

#pragma pack(push, 2)
struct DXInfo {
    Point frScroll;
    SInt32 frOpenChain;
    SInt8 frScript;
    SInt8 frXFlags;
    SInt16 frComment;
    SInt32 frPutAway;
};
#pragma pack(pop)
typedef struct DXInfo DXInfo;

#ifdef __cplusplus
}
#endif
