#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kOnSystemDisk = -32768L,
    kOnAppropriateDisk = -32767,
    kSystemDomain = -32766,
    kLocalDomain = -32765,
    kNetworkDomain = -32764,
    kUserDomain = -32763,
    kFolderManagerLastDomain = -32760
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kClassicDomain = -32762
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kLastDomainConstant = -32760
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCreateFolder = 1,
    kDontCreateFolder = 0
};
extern OSErr FindFolder(FSVolumeRefNum vRefNum, OSType folderType, Boolean createFolder, FSVolumeRefNum *foundVRefNum, SInt32 *foundDirID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr ReleaseFolder(FSVolumeRefNum vRefNum, OSType folderType) API_DEPRECATED("No longer supported.", macos(10.0, 10.3));
extern OSErr FSFindFolder(FSVolumeRefNum vRefNum, OSType folderType, Boolean createFolder, FSRef *foundRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kDesktopFolderType = 'desk',
    kTrashFolderType = 'trsh',
    kWhereToEmptyTrashFolderType = 'empt',
    kFontsFolderType = 'font',
    kPreferencesFolderType = 'pref',
    kSystemPreferencesFolderType = 'sprf',
    kTemporaryFolderType = 'temp',
    kChewableItemsFolderType = 'flnt',
    kTemporaryItemsInCacheDataFolderType = 'vtmp',
    kApplicationsFolderType = 'apps',
    kVolumeRootFolderType = 'root',
    kDomainTopLevelFolderType = 'dtop',
    kDomainLibraryFolderType = 'dlib',
    kUsersFolderType = 'usrs',
    kCurrentUserFolderType = 'cusr',
    kSharedUserDataFolderType = 'sdat'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kDocumentsFolderType = 'docs',
    kPictureDocumentsFolderType = 'pdoc',
    kMovieDocumentsFolderType = 'mdoc',
    kMusicDocumentsFolderType = 3043258211U,
    kInternetSitesFolderType = 'site',
    kPublicFolderType = 'pubb'
};

enum API_DEPRECATED("No longer supported.", macos(10.7, 10.8)) {
    kDropBoxFolderType = 'drop'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kSharedLibrariesFolderType = 3295439202U,
    kVoicesFolderType = 'fvoc',
    kUtilitiesFolderType = 1970563524,
    kThemesFolderType = 'thme',
    kFavoritesFolderType = 'favs',
    kInternetSearchSitesFolderType = 'issf',
    kInstallerLogsFolderType = 'ilgf',
    kScriptsFolderType = 1935897284,
    kFolderActionsFolderType = 'fasf',
    kSpeakableItemsFolderType = 'spki',
    kKeychainFolderType = 'kchn'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kColorSyncFolderType = 'sync',
    kColorSyncCMMFolderType = 'ccmm',
    kColorSyncScriptingFolderType = 'cscr',
    kPrintersFolderType = 'impr',
    kSpeechFolderType = 'spch',
    kCarbonLibraryFolderType = 'carb',
    kDocumentationFolderType = 'info',
    kISSDownloadsFolderType = 'issd',
    kUserSpecificTmpFolderType = 'utmp',
    kCachedDataFolderType = 'cach',
    kFrameworksFolderType = 'fram',
    kPrivateFrameworksFolderType = 'pfrm',
    kClassicDesktopFolderType = 'sdsk',
    kSystemSoundsFolderType = 'ssnd',
    kComponentsFolderType = 'cmpd',
    kQuickTimeComponentsFolderType = 'wcmp',
    kCoreServicesFolderType = 'csrv',
    kAudioSupportFolderType = 'adio',
    kAudioPresetsFolderType = 'apst',
    kAudioSoundsFolderType = 'asnd',
    kAudioSoundBanksFolderType = 'bank',
    kAudioAlertSoundsFolderType = 'alrt',
    kAudioPlugInsFolderType = 'aplg',
    kAudioComponentsFolderType = 'acmp',
    kKernelExtensionsFolderType = 'kext',
    kDirectoryServicesFolderType = 'dsrv',
    kDirectoryServicesPlugInsFolderType = 'dplg',
    kInstallerReceiptsFolderType = 'rcpt',
    kFileSystemSupportFolderType = 'fsys',
    kAppleShareSupportFolderType = 'shar',
    kAppleShareAuthenticationFolderType = 'auth',
    kMIDIDriversFolderType = 'midi',
    kKeyboardLayoutsFolderType = 'klay',
    kIndexFilesFolderType = 'indx',
    kFindByContentIndexesFolderType = 'fbcx',
    kManagedItemsFolderType = 'mang',
    kBootTimeStartupItemsFolderType = 'empz',
    kAutomatorWorkflowsFolderType = 'flow',
    kAutosaveInformationFolderType = 'asav',
    kSpotlightSavedSearchesFolderType = 'spot',
    kSpotlightImportersFolderType = 'simp',
    kSpotlightMetadataCacheFolderType = 'scch',
    kInputManagersFolderType = 'inpt',
    kInputMethodsFolderType = 'inpf',
    kLibraryAssistantsFolderType = 'astl',
    kAudioDigidesignFolderType = 'adig',
    kAudioVSTFolderType = 'avst',
    kColorPickersFolderType = 'cpkr',
    kCompositionsFolderType = 'cmps',
    kFontCollectionsFolderType = 'fncl',
    kiMovieFolderType = 'imov',
    kiMoviePlugInsFolderType = 'impi',
    kiMovieSoundEffectsFolderType = 'imse',
    kDownloadsFolderType = 'down'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kColorSyncProfilesFolderType = 'prof',
    kApplicationSupportFolderType = 'asup',
    kTextEncodingsFolderType = 3295962488U,
    kPrinterDescriptionFolderType = 'ppdf',
    kPrinterDriverFolderType = 3295703652U,
    kScriptingAdditionsFolderType = 3295896434U
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kClassicPreferencesFolderType = 'cprf'
};

enum API_DEPRECATED("No longer supported.", macos(10.6, 10.8)) {
    kQuickLookFolderType = 'qlck'
};

enum API_DEPRECATED("No longer supported.", macos(10.7, 10.8)) {
    kServicesFolderType = 'svcs'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kSystemFolderType = 'macs',
    kSystemDesktopFolderType = 'sdsk',
    kSystemTrashFolderType = 'strs',
    kPrintMonitorDocsFolderType = 'prnt',
    kALMModulesFolderType = 'walk',
    kALMPreferencesFolderType = 'trip',
    kALMLocationsFolderType = 'fall',
    kAppleExtrasFolderType = 1634040004,
    kContextualMenuItemsFolderType = 'cmnu',
    kMacOSReadMesFolderType = 1836020420,
    kStartupFolderType = 'strt',
    kShutdownFolderType = 'shdf',
    kAppleMenuFolderType = 'amnu',
    kControlPanelFolderType = 'ctrl',
    kSystemControlPanelFolderType = 'sctl',
    kExtensionFolderType = 'extn',
    kExtensionDisabledFolderType = 'extD',
    kControlPanelDisabledFolderType = 'ctrD',
    kSystemExtensionDisabledFolderType = 'macD',
    kStartupItemsDisabledFolderType = 'strD',
    kShutdownItemsDisabledFolderType = 'shdD',
    kAssistantsFolderType = 1634956484,
    kStationeryFolderType = 'odst',
    kOpenDocFolderType = 'odod',
    kOpenDocShellPlugInsFolderType = 'odsp',
    kEditorsFolderType = 'oded',
    kOpenDocEditorsFolderType = 3295634534U,
    kOpenDocLibrariesFolderType = 'odlb',
    kGenEditorsFolderType = 3294979177U,
    kHelpFolderType = 3295177840U,
    kInternetPlugInFolderType = 3295569268U,
    kModemScriptsFolderType = 3295506276U,
    kControlStripModulesFolderType = 'sdev',
    kInternetFolderType = 1768846532,
    kAppearanceFolderType = 'appr',
    kSoundSetsFolderType = 'snds',
    kDesktopPicturesFolderType = 1685352644,
    kFindSupportFolderType = 'fnds',
    kRecentApplicationsFolderType = 'rapp',
    kRecentDocumentsFolderType = 'rdoc',
    kRecentServersFolderType = 'rsvr',
    kLauncherItemsFolderType = 'laun',
    kQuickTimeExtensionsFolderType = 'qtex',
    kDisplayExtensionsFolderType = 'dspl',
    kMultiprocessingFolderType = 'mpxf',
    kPrintingPlugInsFolderType = 'pplg',
    kAppleshareAutomountServerAliasesFolderType = 1936881348,
    kVolumeSettingsFolderType = 'vsfd',
    kPreMacOS91ApplicationsFolderType = 2356179059U,
    kPreMacOS91InstallerLogsFolderType = 2490132326U,
    kPreMacOS91AssistantsFolderType = 2356376772U,
    kPreMacOS91UtilitiesFolderType = 2675206596U,
    kPreMacOS91AppleExtrasFolderType = 2355460292U,
    kPreMacOS91MacOSReadMesFolderType = 3043979972U,
    kPreMacOS91InternetFolderType = 2490266820U,
    kPreMacOS91AutomountedServersFolderType = 2809296580U,
    kPreMacOS91StationeryFolderType = 3211031412U,
    kLocalesFolderType = 3295440739U,
    kFindByContentPluginsFolderType = 'fbcp',
    kFindByContentFolderType = 'fbcf'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.1)) {
    kMagicTemporaryItemsFolderType = 'mtmp',
    kTemporaryItemsInUserDomainFolderType = 'temq',
    kCurrentUserRemoteFolderLocation = 'rusf',
    kCurrentUserRemoteFolderType = 'rusr'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kDeveloperDocsFolderType = 'ddoc',
    kDeveloperHelpFolderType = 'devh',
    kDeveloperFolderType = 'devf',
    kDeveloperApplicationsFolderType = 'dapp'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCreateFolderAtBoot = 2,
    kCreateFolderAtBootBit = 1,
    kFolderCreatedInvisible = 4,
    kFolderCreatedInvisibleBit = 2,
    kFolderCreatedNameLocked = 8,
    kFolderCreatedNameLockedBit = 3,
    kFolderCreatedAdminPrivs = 16,
    kFolderCreatedAdminPrivsBit = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kFolderInUserFolder = 32,
    kFolderInUserFolderBit = 5,
    kFolderTrackedByAlias = 64,
    kFolderTrackedByAliasBit = 6,
    kFolderInRemoteUserFolderIfAvailable = 128,
    kFolderInRemoteUserFolderIfAvailableBit = 7,
    kFolderNeverMatchedInIdentifyFolder = 256,
    kFolderNeverMatchedInIdentifyFolderBit = 8,
    kFolderMustStayOnSameVolume = 512,
    kFolderMustStayOnSameVolumeBit = 9,
    kFolderManagerFolderInMacOS9FolderIfMacOSXIsInstalledMask = 1024,
    kFolderManagerFolderInMacOS9FolderIfMacOSXIsInstalledBit = 10,
    kFolderInLocalOrRemoteUserFolder = kFolderInUserFolder | kFolderInRemoteUserFolderIfAvailable,
    kFolderManagerNotCreatedOnRemoteVolumesBit = 11,
    kFolderManagerNotCreatedOnRemoteVolumesMask = (1 << kFolderManagerNotCreatedOnRemoteVolumesBit),
    kFolderManagerNewlyCreatedFolderIsLocalizedBit = 12,
    kFolderManagerNewlyCreatedFolderShouldHaveDotLocalizedCreatedWithinMask = (1 << kFolderManagerNewlyCreatedFolderIsLocalizedBit)
};
typedef UInt32 FolderDescFlags;

enum {
    kRelativeFolder = 'relf',
    kRedirectedRelativeFolder = 'rrel',
    kSpecialFolder = 'spcf'
};
typedef OSType FolderClass;

enum {
    kBlessedFolder = 'blsf',
    kRootFolder = 'rotf'
};

enum {
    kCurrentUserFolderLocation = 'cusf'
};

enum {
    kDictionariesFolderType = 'dict',
    kLogsFolderType = 'logs',
    kPreferencePanesFolderType = 'ppan'
};

enum {
    kWidgetsFolderType = 'wdgt',
    kScreenSaversFolderType = 'scrn'
};
typedef OSType FolderType;
typedef OSType FolderLocation;

#pragma pack(push, 2)
struct FolderDesc {
    Size descSize;
    FolderType foldType;
    FolderDescFlags flags;
    FolderClass foldClass;
    FolderType foldLocation;
    OSType badgeSignature;
    OSType badgeType;
    UInt32 reserved;
    StrFileName name;
};
#pragma pack(pop)
typedef struct FolderDesc FolderDesc;
typedef FolderDesc *FolderDescPtr;
typedef UInt32 RoutingFlags;

#pragma pack(push, 2)
struct FolderRouting {
    Size descSize;
    OSType fileType;
    FolderType routeFromFolder;
    FolderType routeToFolder;
    RoutingFlags flags;
};
#pragma pack(pop)
typedef struct FolderRouting FolderRouting;
typedef FolderRouting *FolderRoutingPtr;
extern OSErr AddFolderDescriptor(FolderType foldType, FolderDescFlags flags, FolderClass foldClass, FolderLocation foldLocation, OSType badgeSignature, OSType badgeType, ConstStrFileNameParam name, Boolean replaceFlag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetFolderTypes(UInt32 requestedTypeCount, UInt32 *totalTypeCount, FolderType *theTypes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr RemoveFolderDescriptor(FolderType foldType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus GetFolderNameUnicode(FSVolumeRefNum vRefNum, OSType foldType, FSVolumeRefNum *foundVRefNum, HFSUniStr255 *name) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSErr InvalidateFolderDescriptorCache(FSVolumeRefNum vRefNum, SInt32 dirID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr IdentifyFolder(FSVolumeRefNum vRefNum, SInt32 dirID, FolderType *foldType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSDetermineIfRefIsEnclosedByFolder(FSVolumeRefNum domainOrVRefNum, OSType folderType, const FSRef *inRef, Boolean *outResult) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
extern OSErr DetermineIfPathIsEnclosedByFolder(FSVolumeRefNum domainOrVRefNum, OSType folderType, const UInt8 *utf8Path, Boolean pathIsRealPath, Boolean *outResult) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
typedef OSStatus (*FolderManagerNotificationProcPtr)(OSType, void *, void *);
typedef FolderManagerNotificationProcPtr FolderManagerNotificationUPP;
extern FolderManagerNotificationUPP NewFolderManagerNotificationUPP(FolderManagerNotificationProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeFolderManagerNotificationUPP(FolderManagerNotificationUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus InvokeFolderManagerNotificationUPP(OSType message, void *arg, void *userRefCon, FolderManagerNotificationUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
