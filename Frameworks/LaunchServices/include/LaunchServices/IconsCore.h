#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CarbonCore/CarbonCore.h>
#include <OSServices/OSServices.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kGenericDocumentIconResource = -4000,
    kGenericStationeryIconResource = -3985,
    kGenericEditionFileIconResource = -3989,
    kGenericApplicationIconResource = -3996,
    kGenericDeskAccessoryIconResource = -3991,
    kGenericFolderIconResource = -3999,
    kPrivateFolderIconResource = -3994,
    kFloppyIconResource = -3998,
    kTrashIconResource = -3993,
    kGenericRAMDiskIconResource = -3988,
    kGenericCDROMIconResource = -3987
};

enum {
    kDesktopIconResource = -3992,
    kOpenFolderIconResource = -3997,
    kGenericHardDiskIconResource = -3995,
    kGenericFileServerIconResource = -3972,
    kGenericSuitcaseIconResource = -3970,
    kGenericMoverObjectIconResource = -3969
};

enum {
    kGenericPreferencesIconResource = -3971,
    kGenericQueryDocumentIconResource = -16506,
    kGenericExtensionIconResource = -16415,
    kSystemFolderIconResource = -3983,
    kHelpIconResource = -20271,
    kAppleMenuFolderIconResource = -3982
};

enum {
    genericDocumentIconResource = kGenericDocumentIconResource,
    genericStationeryIconResource = kGenericStationeryIconResource,
    genericEditionFileIconResource = kGenericEditionFileIconResource,
    genericApplicationIconResource = kGenericApplicationIconResource,
    genericDeskAccessoryIconResource = kGenericDeskAccessoryIconResource,
    genericFolderIconResource = kGenericFolderIconResource,
    privateFolderIconResource = kPrivateFolderIconResource,
    floppyIconResource = kFloppyIconResource,
    trashIconResource = kTrashIconResource,
    genericRAMDiskIconResource = kGenericRAMDiskIconResource,
    genericCDROMIconResource = kGenericCDROMIconResource,
    desktopIconResource = kDesktopIconResource,
    openFolderIconResource = kOpenFolderIconResource,
    genericHardDiskIconResource = kGenericHardDiskIconResource,
    genericFileServerIconResource = kGenericFileServerIconResource,
    genericSuitcaseIconResource = kGenericSuitcaseIconResource,
    genericMoverObjectIconResource = kGenericMoverObjectIconResource,
    genericPreferencesIconResource = kGenericPreferencesIconResource,
    genericQueryDocumentIconResource = kGenericQueryDocumentIconResource,
    genericExtensionIconResource = kGenericExtensionIconResource,
    systemFolderIconResource = kSystemFolderIconResource,
    appleMenuFolderIconResource = kAppleMenuFolderIconResource
};

enum {
    kStartupFolderIconResource = -3981,
    kOwnedFolderIconResource = -3980,
    kDropFolderIconResource = -3979,
    kSharedFolderIconResource = -3978,
    kMountedFolderIconResource = -3977,
    kControlPanelFolderIconResource = -3976,
    kPrintMonitorFolderIconResource = -3975,
    kPreferencesFolderIconResource = -3974,
    kExtensionsFolderIconResource = -3973,
    kFontsFolderIconResource = -3968,
    kFullTrashIconResource = -3984
};

enum {
    startupFolderIconResource = kStartupFolderIconResource,
    ownedFolderIconResource = kOwnedFolderIconResource,
    dropFolderIconResource = kDropFolderIconResource,
    sharedFolderIconResource = kSharedFolderIconResource,
    mountedFolderIconResource = kMountedFolderIconResource,
    controlPanelFolderIconResource = kControlPanelFolderIconResource,
    printMonitorFolderIconResource = kPrintMonitorFolderIconResource,
    preferencesFolderIconResource = kPreferencesFolderIconResource,
    extensionsFolderIconResource = kExtensionsFolderIconResource,
    fontsFolderIconResource = kFontsFolderIconResource,
    fullTrashIconResource = kFullTrashIconResource
};
struct OpaqueIconRef;
typedef struct OpaqueIconRef *IconRef;

enum {
    kSystemIconsCreator = 'macs'
};

enum {
    kClipboardIcon = 'CLIP',
    kClippingUnknownTypeIcon = 'clpu',
    kClippingPictureTypeIcon = 'clpp',
    kClippingTextTypeIcon = 'clpt',
    kClippingSoundTypeIcon = 'clps',
    kDesktopIcon = 'desk',
    kFinderIcon = 'FNDR',
    kComputerIcon = 'root',
    kFontSuitcaseIcon = 'FFIL',
    kFullTrashIcon = 'ftrh',
    kGenericApplicationIcon = 'APPL',
    kGenericCDROMIcon = 'cddr',
    kGenericControlPanelIcon = 'APPC',
    kGenericControlStripModuleIcon = 'sdev',
    kGenericComponentIcon = 'thng',
    kGenericDeskAccessoryIcon = 'APPD',
    kGenericDocumentIcon = 'docu',
    kGenericEditionFileIcon = 'edtf',
    kGenericExtensionIcon = 'INIT',
    kGenericFileServerIcon = 'srvr',
    kGenericFontIcon = 'ffil',
    kGenericFontScalerIcon = 'sclr',
    kGenericFloppyIcon = 'flpy',
    kGenericHardDiskIcon = 'hdsk',
    kGenericIDiskIcon = 'idsk',
    kGenericRemovableMediaIcon = 'rmov',
    kGenericMoverObjectIcon = 'movr',
    kGenericPCCardIcon = 'pcmc',
    kGenericPreferencesIcon = 'pref',
    kGenericQueryDocumentIcon = 'qery',
    kGenericRAMDiskIcon = 'ramd',
    kGenericSharedLibaryIcon = 'shlb',
    kGenericStationeryIcon = 'sdoc',
    kGenericSuitcaseIcon = 'suit',
    kGenericURLIcon = 'gurl',
    kGenericWORMIcon = 'worm',
    kInternationalResourcesIcon = 'ifil',
    kKeyboardLayoutIcon = 'kfil',
    kSoundFileIcon = 'sfil',
    kSystemSuitcaseIcon = 'zsys',
    kTrashIcon = 'trsh',
    kTrueTypeFontIcon = 'tfil',
    kTrueTypeFlatFontIcon = 'sfnt',
    kTrueTypeMultiFlatFontIcon = 'ttcf',
    kUserIDiskIcon = 'udsk',
    kUnknownFSObjectIcon = 'unfs',
    kInternationResourcesIcon = kInternationalResourcesIcon
};

enum {
    kInternetLocationHTTPIcon = 'ilht',
    kInternetLocationFTPIcon = 'ilft',
    kInternetLocationAppleShareIcon = 'ilaf',
    kInternetLocationAppleTalkZoneIcon = 'ilat',
    kInternetLocationFileIcon = 'ilfi',
    kInternetLocationMailIcon = 'ilma',
    kInternetLocationNewsIcon = 'ilnw',
    kInternetLocationNSLNeighborhoodIcon = 'ilns',
    kInternetLocationGenericIcon = 'ilge'
};

enum {
    kGenericFolderIcon = 'fldr',
    kDropFolderIcon = 'dbox',
    kMountedFolderIcon = 'mntd',
    kOpenFolderIcon = 'ofld',
    kOwnedFolderIcon = 'ownd',
    kPrivateFolderIcon = 'prvf',
    kSharedFolderIcon = 'shfl'
};

enum {
    kSharingPrivsNotApplicableIcon = 'shna',
    kSharingPrivsReadOnlyIcon = 'shro',
    kSharingPrivsReadWriteIcon = 'shrw',
    kSharingPrivsUnknownIcon = 'shuk',
    kSharingPrivsWritableIcon = 'writ'
};

enum {
    kUserFolderIcon = 'ufld',
    kWorkgroupFolderIcon = 'wfld',
    kGuestUserIcon = 'gusr',
    kUserIcon = 'user',
    kOwnerIcon = 'susr',
    kGroupIcon = 'grup'
};

enum {
    kAppearanceFolderIcon = 'appr',
    kAppleExtrasFolderIcon = 1634040004,
    kAppleMenuFolderIcon = 'amnu',
    kApplicationsFolderIcon = 'apps',
    kApplicationSupportFolderIcon = 'asup',
    kAssistantsFolderIcon = 1634956484,
    kColorSyncFolderIcon = 'prof',
    kContextualMenuItemsFolderIcon = 'cmnu',
    kControlPanelDisabledFolderIcon = 'ctrD',
    kControlPanelFolderIcon = 'ctrl',
    kControlStripModulesFolderIcon = 1935963844,
    kDocumentsFolderIcon = 'docs',
    kExtensionsDisabledFolderIcon = 'extD',
    kExtensionsFolderIcon = 'extn',
    kFavoritesFolderIcon = 'favs',
    kFontsFolderIcon = 'font',
    kHelpFolderIcon = (int)3295177840U,
    kInternetFolderIcon = 1768846532,
    kInternetPlugInFolderIcon = (int)3295569268U,
    kInternetSearchSitesFolderIcon = 'issf',
    kLocalesFolderIcon = (int)3295440739U,
    kMacOSReadMeFolderIcon = 1836020420,
    kPublicFolderIcon = 'pubf',
    kPreferencesFolderIcon = 1886545604,
    kPrinterDescriptionFolderIcon = 'ppdf',
    kPrinterDriverFolderIcon = (int)3295703652U,
    kPrintMonitorFolderIcon = 'prnt',
    kRecentApplicationsFolderIcon = 'rapp',
    kRecentDocumentsFolderIcon = 'rdoc',
    kRecentServersFolderIcon = 'rsrv',
    kScriptingAdditionsFolderIcon = (int)3295896434U,
    kSharedLibrariesFolderIcon = (int)3295439202U,
    kScriptsFolderIcon = 1935897284,
    kShutdownItemsDisabledFolderIcon = 'shdD',
    kShutdownItemsFolderIcon = 'shdf',
    kSpeakableItemsFolder = 'spki',
    kStartupItemsDisabledFolderIcon = 'strD',
    kStartupItemsFolderIcon = 'strt',
    kSystemExtensionDisabledFolderIcon = 'macD',
    kSystemFolderIcon = 'macs',
    kTextEncodingsFolderIcon = (int)3295962488U,
    kUsersFolderIcon = 1970500292,
    kUtilitiesFolderIcon = 1970563524,
    kVoicesFolderIcon = 'fvoc'
};

enum {
    kAppleScriptBadgeIcon = 'scrp',
    kLockedBadgeIcon = 'lbdg',
    kMountedBadgeIcon = 'mbdg',
    kSharedBadgeIcon = 'sbdg',
    kAliasBadgeIcon = 'abdg',
    kAlertCautionBadgeIcon = 'cbdg'
};

enum {
    kAlertNoteIcon = 'note',
    kAlertCautionIcon = 'caut',
    kAlertStopIcon = 'stop'
};

enum {
    kAppleTalkIcon = 'atlk',
    kAppleTalkZoneIcon = 'atzn',
    kAFPServerIcon = 'afps',
    kFTPServerIcon = 'ftps',
    kHTTPServerIcon = 'htps',
    kGenericNetworkIcon = 'gnet',
    kIPFileServerIcon = 'isrv'
};

enum {
    kToolbarCustomizeIcon = 'tcus',
    kToolbarDeleteIcon = 'tdel',
    kToolbarFavoritesIcon = 'tfav',
    kToolbarHomeIcon = 'thom',
    kToolbarAdvancedIcon = 'tbav',
    kToolbarInfoIcon = 'tbin',
    kToolbarLabelsIcon = 'tblb',
    kToolbarApplicationsFolderIcon = 'tAps',
    kToolbarDocumentsFolderIcon = 'tDoc',
    kToolbarMovieFolderIcon = 'tMov',
    kToolbarMusicFolderIcon = 'tMus',
    kToolbarPicturesFolderIcon = 'tPic',
    kToolbarPublicFolderIcon = 'tPub',
    kToolbarDesktopFolderIcon = 'tDsk',
    kToolbarDownloadsFolderIcon = 'tDwn',
    kToolbarLibraryFolderIcon = 'tLib',
    kToolbarUtilitiesFolderIcon = 'tUtl',
    kToolbarSitesFolderIcon = 'tSts'
};

enum {
    kAppleLogoIcon = 'capl',
    kAppleMenuIcon = 'sapl',
    kBackwardArrowIcon = 'baro',
    kFavoriteItemsIcon = 'favr',
    kForwardArrowIcon = 'faro',
    kGridIcon = 'grid',
    kHelpIcon = 'help',
    kKeepArrangedIcon = 'arng',
    kLockedIcon = 'lock',
    kNoFilesIcon = 'nfil',
    kNoFolderIcon = 'nfld',
    kNoWriteIcon = 'nwrt',
    kProtectedApplicationFolderIcon = 'papp',
    kProtectedSystemFolderIcon = 'psys',
    kRecentItemsIcon = 'rcnt',
    kShortcutIcon = 'shrt',
    kSortAscendingIcon = 'asnd',
    kSortDescendingIcon = 'dsnd',
    kUnlockedIcon = 'ulck',
    kConnectToIcon = 'cnct',
    kGenericWindowIcon = 'gwin',
    kQuestionMarkIcon = 'ques',
    kDeleteAliasIcon = 'dali',
    kEjectMediaIcon = 'ejec',
    kBurningIcon = 'burn',
    kRightContainerArrowIcon = 'rcar'
};
typedef UInt32 IconServicesUsageFlags;

enum {
    kIconServicesNormalUsageFlag = 0,
    kIconServicesNoBadgeFlag = 1,
    kIconServicesUpdateIfNeededFlag = 2
};

enum {
    kIconServicesCatalogInfoMask = (kFSCatInfoNodeID | kFSCatInfoParentDirID | kFSCatInfoVolume | kFSCatInfoNodeFlags | kFSCatInfoFinderInfo | kFSCatInfoFinderXInfo | kFSCatInfoUserAccess | kFSCatInfoPermissions | kFSCatInfoContentMod)
};
extern OSErr GetIconRefOwners(IconRef theIconRef, UInt16 *owners) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AcquireIconRef(IconRef theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr ReleaseIconRef(IconRef theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr GetIconRef(SInt16 vRefNum, OSType creator, OSType iconType, IconRef *theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr GetIconRefFromFolder(SInt16 vRefNum, SInt32 parentFolderID, SInt32 folderID, SInt8 attributes, SInt8 accessPrivileges, IconRef *theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus GetIconRefFromFileInfo(const FSRef *inRef, UniCharCount inFileNameLength, const UniChar *inFileName, FSCatalogInfoBitmap inWhichInfo, const FSCatalogInfo *inCatalogInfo, IconServicesUsageFlags inUsageFlags, IconRef *outIconRef, SInt16 *outLabel) API_DEPRECATED("No longer supported.", macos(10.1, 10.13)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr GetIconRefFromTypeInfo(OSType inCreator, OSType inType, CFStringRef inExtension, CFStringRef inMIMEType, IconServicesUsageFlags inUsageFlags, IconRef *outIconRef) API_DEPRECATED("No longer supported.", macos(10.3, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus GetIconRefFromIconFamilyPtr(const IconFamilyResource *inIconFamilyPtr, Size inSize, IconRef *outIconRef) API_DEPRECATED("No longer supported.", macos(10.3, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus GetIconRefFromComponent(Component inComponent, IconRef *outIconRef) API_DEPRECATED("No longer supported.", macos(10.5, 10.15)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSErr RegisterIconRefFromIconFamily(OSType creator, OSType iconType, IconFamilyHandle iconFamily, IconRef *theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus RegisterIconRefFromFSRef(OSType creator, OSType iconType, const FSRef *iconFile, IconRef *theIconRef) API_DEPRECATED("No longer supported.", macos(10.1, 10.13)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr UnregisterIconRef(OSType creator, OSType iconType) API_DEPRECATED("No longer supported.", macos(10.0, 10.13)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr UpdateIconRef(IconRef theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr OverrideIconRef(IconRef oldIconRef, IconRef newIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr RemoveIconRefOverride(IconRef theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr CompositeIconRef(IconRef backgroundIconRef, IconRef foregroundIconRef, IconRef *compositeIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr IsIconRefComposite(IconRef compositeIconRef, IconRef *backgroundIconRef, IconRef *foregroundIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean IsValidIconRef(IconRef theIconRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean IsDataAvailableInIconRef(OSType inIconKind, IconRef inIconRef) API_DEPRECATED("No longer supported.", macos(10.3, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr SetCustomIconsEnabled(SInt16 vRefNum, Boolean enableCustomIcons) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr GetCustomIconsEnabled(SInt16 vRefNum, Boolean *customIconsEnabled) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus ReadIconFromFSRef(const FSRef *ref, IconFamilyHandle *iconFamily) API_DEPRECATED("No longer supported.", macos(10.1, 10.13)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
