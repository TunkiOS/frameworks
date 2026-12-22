#pragma once
#include <os/availability.h>
#include <Availability.h>

typedef OSErr (*SelectorFunctionProcPtr)(OSType, SInt32 *);
typedef SelectorFunctionProcPtr SelectorFunctionUPP;

#ifdef __cplusplus
extern "C" {
#endif

extern OSErr Gestalt(OSType selector, SInt32 *response) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr NewGestaltValue(OSType selector, SInt32 newValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr ReplaceGestaltValue(OSType selector, SInt32 replacementValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SetGestaltValue(OSType selector, SInt32 newValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr DeleteGestaltValue(OSType selector) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SelectorFunctionUPP NewSelectorFunctionUPP(SelectorFunctionProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSelectorFunctionUPP(SelectorFunctionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr InvokeSelectorFunctionUPP(OSType selector, SInt32 *response, SelectorFunctionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum {
    gestaltAddressingModeAttr = 'addr',
    gestalt32BitAddressing = 0,
    gestalt32BitSysZone = 1,
    gestalt32BitCapable = 2
};

enum {
    gestaltAFPClient = 'afps',
    gestaltAFPClientVersionMask = 65535,
    gestaltAFPClient3_5 = 1,
    gestaltAFPClient3_6 = 2,
    gestaltAFPClient3_6_1 = 3,
    gestaltAFPClient3_6_2 = 4,
    gestaltAFPClient3_6_3 = 5,
    gestaltAFPClient3_7 = 6,
    gestaltAFPClient3_7_2 = 7,
    gestaltAFPClient3_8 = 8,
    gestaltAFPClient3_8_1 = 9,
    gestaltAFPClient3_8_3 = 10,
    gestaltAFPClient3_8_4 = 11,
    gestaltAFPClientAttributeMask = (int)4294901760U,
    gestaltAFPClientCfgRsrc = 16,
    gestaltAFPClientSupportsIP = 29,
    gestaltAFPClientVMUI = 30,
    gestaltAFPClientMultiReq = 31
};

enum {
    gestaltAliasMgrAttr = 'alis',
    gestaltAliasMgrPresent = 0,
    gestaltAliasMgrSupportsRemoteAppletalk = 1,
    gestaltAliasMgrSupportsAOCEKeychain = 2,
    gestaltAliasMgrResolveAliasFileWithMountOptions = 3,
    gestaltAliasMgrFollowsAliasesWhenResolving = 4,
    gestaltAliasMgrSupportsExtendedCalls = 5,
    gestaltAliasMgrSupportsFSCalls = 6,
    gestaltAliasMgrPrefersPath = 7,
    gestaltAliasMgrRequiresAccessors = 8
};

enum {
    gestaltAppearanceAttr = 'appr',
    gestaltAppearanceExists = 0,
    gestaltAppearanceCompatMode = 1
};

enum {
    gestaltAppearanceVersion = 'apvr'
};

enum {
    gestaltArbitorAttr = 'arb ',
    gestaltSerialArbitrationExists = 0
};

enum {
    gestaltAppleScriptVersion = 'ascv'
};

enum {
    gestaltAppleScriptAttr = 'ascr',
    gestaltAppleScriptPresent = 0,
    gestaltAppleScriptPowerPCSupport = 1
};

enum {
    gestaltATAAttr = 'ata ',
    gestaltATAPresent = 0
};

enum {
    gestaltATalkVersion = 'atkv'
};

enum {
    gestaltAppleTalkVersion = 'atlk'
};

enum {
    gestaltAUXVersion = 'a/ux'
};

enum {
    gestaltMacOSCompatibilityBoxAttr = 'bbox',
    gestaltMacOSCompatibilityBoxPresent = 0,
    gestaltMacOSCompatibilityBoxHasSerial = 1,
    gestaltMacOSCompatibilityBoxless = 2
};

enum {
    gestaltBusClkSpeed = 'bclk'
};

enum {
    gestaltBusClkSpeedMHz = 'bclm'
};

enum {
    gestaltCloseViewAttr = 'BSDa',
    gestaltCloseViewEnabled = 0,
    gestaltCloseViewDisplayMgrFriendly = 1
};

enum {
    gestaltCarbonVersion = 'cbon'
};

enum {
    gestaltCFMAttr = 'cfrg',
    gestaltCFMPresent = 0,
    gestaltCFMPresentMask = 1,
    gestaltCFM99Present = 2,
    gestaltCFM99PresentMask = 4
};

enum {
    gestaltProcessorCacheLineSize = 'csiz'
};

enum {
    gestaltCollectionMgrVersion = 'cltn'
};

enum {
    gestaltColorMatchingAttr = 'cmta',
    gestaltHighLevelMatching = 0,
    gestaltColorMatchingLibLoaded = 1
};

enum {
    gestaltColorMatchingVersion = 'cmtc',
    gestaltColorSync10 = 256,
    gestaltColorSync11 = 272,
    gestaltColorSync104 = 260,
    gestaltColorSync105 = 261,
    gestaltColorSync20 = 512,
    gestaltColorSync21 = 528,
    gestaltColorSync211 = 529,
    gestaltColorSync212 = 530,
    gestaltColorSync213 = 531,
    gestaltColorSync25 = 592,
    gestaltColorSync26 = 608,
    gestaltColorSync261 = 609,
    gestaltColorSync30 = 768
};

enum {
    gestaltControlMgrVersion = 'cmvr'
};

enum {
    gestaltControlMgrAttr = 'cntl',
    gestaltControlMgrPresent = (1L << 0),
    gestaltControlMgrPresentBit = 0,
    gestaltControlMsgPresentMask = (1L << gestaltControlMgrPresentBit)
};

enum {
    gestaltConnMgrAttr = 'conn',
    gestaltConnMgrPresent = 0,
    gestaltConnMgrCMSearchFix = 1,
    gestaltConnMgrErrorString = 2,
    gestaltConnMgrMultiAsyncIO = 3
};

enum {
    gestaltColorPickerVersion = 'cpkr',
    gestaltColorPicker = 'cpkr'
};

enum {
    gestaltComponentMgr = 'cpnt',
    gestaltComponentPlatform = 'copl'
};

enum {
    gestaltNativeCPUtype = 'cput',
    gestaltNativeCPUfamily = 'cpuf',
    gestaltCPU68000 = 0,
    gestaltCPU68010 = 1,
    gestaltCPU68020 = 2,
    gestaltCPU68030 = 3,
    gestaltCPU68040 = 4,
    gestaltCPU601 = 257,
    gestaltCPU603 = 259,
    gestaltCPU604 = 260,
    gestaltCPU603e = 262,
    gestaltCPU603ev = 263,
    gestaltCPU750 = 264,
    gestaltCPU604e = 265,
    gestaltCPU604ev = 266,
    gestaltCPUG4 = 268,
    gestaltCPUG47450 = 272
};

enum {
    gestaltCPUApollo = 273,
    gestaltCPUG47447 = 274,
    gestaltCPU750FX = 288,
    gestaltCPU970 = 313,
    gestaltCPU970FX = 316,
    gestaltCPU970MP = 324
};

enum {
    gestaltCPU486 = 'i486',
    gestaltCPUPentium = 'i586',
    gestaltCPUPentiumPro = 'i5pr',
    gestaltCPUPentiumII = 'i5ii',
    gestaltCPUX86 = 'ixxx',
    gestaltCPUPentium4 = 'i5iv'
};

enum {
    gestaltCPUARMFamily = 'arm ',
    gestaltCPUARM64 = 'ax64'
};

enum {
    gestaltCRMAttr = 'crm ',
    gestaltCRMPresent = 0,
    gestaltCRMPersistentFix = 1,
    gestaltCRMToolRsrcCalls = 2
};

enum {
    gestaltControlStripVersion = 'csvr'
};

enum {
    gestaltCountOfCPUs = 'cpus'
};

enum {
    gestaltCTBVersion = 'ctbv'
};

enum {
    gestaltDBAccessMgrAttr = 'dbac',
    gestaltDBAccessMgrPresent = 0
};

enum {
    gestaltDiskCacheSize = 'dcsz'
};

enum {
    gestaltSDPFindVersion = 'dfnd'
};

enum {
    gestaltDictionaryMgrAttr = 'dict',
    gestaltDictionaryMgrPresent = 0
};

enum {
    gestaltDITLExtAttr = 'ditl',
    gestaltDITLExtPresent = 0,
    gestaltDITLExtSupportsIctb = 1
};

enum {
    gestaltDialogMgrAttr = 'dlog',
    gestaltDialogMgrPresent = (1L << 0),
    gestaltDialogMgrPresentBit = 0,
    gestaltDialogMgrHasAquaAlertBit = 2,
    gestaltDialogMgrPresentMask = (1L << gestaltDialogMgrPresentBit),
    gestaltDialogMgrHasAquaAlertMask = (1L << gestaltDialogMgrHasAquaAlertBit),
    gestaltDialogMsgPresentMask = gestaltDialogMgrPresentMask
};

enum {
    gestaltDesktopPicturesAttr = 'dkpx',
    gestaltDesktopPicturesInstalled = 0,
    gestaltDesktopPicturesDisplayed = 1
};

enum {
    gestaltDisplayMgrVers = 'dplv'
};

enum {
    gestaltDisplayMgrAttr = 'dply',
    gestaltDisplayMgrPresent = 0,
    gestaltDisplayMgrCanSwitchMirrored = 2,
    gestaltDisplayMgrSetDepthNotifies = 3,
    gestaltDisplayMgrCanConfirm = 4,
    gestaltDisplayMgrColorSyncAware = 5,
    gestaltDisplayMgrGeneratesProfiles = 6,
    gestaltDisplayMgrSleepNotifies = 7
};

enum {
    gestaltDragMgrAttr = 'drag',
    gestaltDragMgrPresent = 0,
    gestaltDragMgrFloatingWind = 1,
    gestaltPPCDragLibPresent = 2,
    gestaltDragMgrHasImageSupport = 3,
    gestaltCanStartDragInFloatWindow = 4,
    gestaltSetDragImageUpdates = 5
};

enum {
    gestaltDrawSprocketVersion = 'dspv'
};

enum {
    gestaltDigitalSignatureVersion = 'dsig'
};

enum {
    gestaltDTPFeatures = 'dtpf',
    kDTPThirdPartySupported = 4
};

enum {
    gestaltDTPInfo = 'dtpx'
};

enum {
    gestaltEasyAccessAttr = 'easy',
    gestaltEasyAccessOff = 0,
    gestaltEasyAccessOn = 1,
    gestaltEasyAccessSticky = 2,
    gestaltEasyAccessLocked = 3
};

enum {
    gestaltEditionMgrAttr = 'edtn',
    gestaltEditionMgrPresent = 0,
    gestaltEditionMgrTranslationAware = 1
};

enum {
    gestaltAppleEventsAttr = 'evnt',
    gestaltAppleEventsPresent = 0,
    gestaltScriptingSupport = 1,
    gestaltOSLInSystem = 2,
    gestaltSupportsApplicationURL = 4
};

enum {
    gestaltExtensionTableVersion = 'etbl'
};

enum {
    gestaltFBCIndexingState = 'fbci',
    gestaltFBCindexingSafe = 0,
    gestaltFBCindexingCritical = 1
};

enum {
    gestaltFBCVersion = 'fbcv',
    gestaltFBCCurrentVersion = 17,
    gestaltOSXFBCCurrentVersion = 256
};

enum {
    gestaltFileMappingAttr = 'flmp',
    gestaltFileMappingPresent = 0,
    gestaltFileMappingMultipleFilesFix = 1
};

enum {
    gestaltFloppyAttr = 'flpy',
    gestaltFloppyIsMFMOnly = 0,
    gestaltFloppyIsManualEject = 1,
    gestaltFloppyUsesDiskInPlace = 2
};

enum {
    gestaltFinderAttr = 'fndr',
    gestaltFinderDropEvent = 0,
    gestaltFinderMagicPlacement = 1,
    gestaltFinderCallsAEProcess = 2,
    gestaltOSLCompliantFinder = 3,
    gestaltFinderSupports4GBVolumes = 4,
    gestaltFinderHasClippings = 6,
    gestaltFinderFullDragManagerSupport = 7,
    gestaltFinderFloppyRootComments = 8,
    gestaltFinderLargeAndNotSavedFlavorsOK = 9,
    gestaltFinderUsesExtensibleFolderManager = 10,
    gestaltFinderUnderstandsRedirectedDesktopFolder = 11
};

enum {
    gestaltFindFolderAttr = 'fold',
    gestaltFindFolderPresent = 0,
    gestaltFolderDescSupport = 1,
    gestaltFolderMgrFollowsAliasesWhenResolving = 2,
    gestaltFolderMgrSupportsExtendedCalls = 3,
    gestaltFolderMgrSupportsDomains = 4,
    gestaltFolderMgrSupportsFSCalls = 5
};

enum {
    gestaltFindFolderRedirectionAttr = 'fole'
};

enum {
    gestaltFontMgrAttr = 'font',
    gestaltOutlineFonts = 0
};

enum {
    gestaltFPUType = 'fpu ',
    gestaltNoFPU = 0,
    gestalt68881 = 1,
    gestalt68882 = 2,
    gestalt68040FPU = 3
};

enum {
    gestaltFSAttr = 'fs  ',
    gestaltFullExtFSDispatching = 0,
    gestaltHasFSSpecCalls = 1,
    gestaltHasFileSystemManager = 2,
    gestaltFSMDoesDynamicLoad = 3,
    gestaltFSSupports4GBVols = 4,
    gestaltFSSupports2TBVols = 5,
    gestaltHasExtendedDiskInit = 6,
    gestaltDTMgrSupportsFSM = 7,
    gestaltFSNoMFSVols = 8,
    gestaltFSSupportsHFSPlusVols = 9,
    gestaltFSIncompatibleDFA82 = 10
};

enum {
    gestaltFSSupportsDirectIO = 11
};

enum {
    gestaltHasHFSPlusAPIs = 12,
    gestaltMustUseFCBAccessors = 13,
    gestaltFSUsesPOSIXPathsForConversion = 14,
    gestaltFSSupportsExclusiveLocks = 15,
    gestaltFSSupportsHardLinkDetection = 16,
    gestaltFSAllowsConcurrentAsyncIO = 17
};

enum {
    gestaltAdminFeaturesFlagsAttr = 'fred',
    gestaltFinderUsesSpecialOpenFoldersFile = 0
};

enum {
    gestaltFSMVersion = 'fsm '
};

enum {
    gestaltFXfrMgrAttr = 'fxfr',
    gestaltFXfrMgrPresent = 0,
    gestaltFXfrMgrMultiFile = 1,
    gestaltFXfrMgrErrorString = 2,
    gestaltFXfrMgrAsync = 3
};

enum {
    gestaltGraphicsAttr = 'gfxa',
    gestaltGraphicsIsDebugging = 1,
    gestaltGraphicsIsLoaded = 2,
    gestaltGraphicsIsPowerPC = 4
};

enum {
    gestaltGraphicsVersion = 'grfx',
    gestaltCurrentGraphicsVersion = 66048
};

enum {
    gestaltHardwareAttr = 'hdwr',
    gestaltHasVIA1 = 0,
    gestaltHasVIA2 = 1,
    gestaltHasASC = 3,
    gestaltHasSCC = 4,
    gestaltHasSCSI = 7,
    gestaltHasSoftPowerOff = 19,
    gestaltHasSCSI961 = 21,
    gestaltHasSCSI962 = 22,
    gestaltHasUniversalROM = 24,
    gestaltHasEnhancedLtalk = 30
};

enum {
    gestaltHelpMgrAttr = 'help',
    gestaltHelpMgrPresent = 0,
    gestaltHelpMgrExtensions = 1,
    gestaltAppleGuideIsDebug = 30,
    gestaltAppleGuidePresent = 31
};

enum {
    gestaltHardwareVendorCode = 'hrad',
    gestaltHardwareVendorApple = 'Appl'
};

enum {
    gestaltCompressionMgr = 'icmp'
};

enum {
    gestaltIconUtilitiesAttr = 'icon',
    gestaltIconUtilitiesPresent = 0,
    gestaltIconUtilitiesHas48PixelIcons = 1,
    gestaltIconUtilitiesHas32BitIcons = 2,
    gestaltIconUtilitiesHas8BitDeepMasks = 3,
    gestaltIconUtilitiesHasIconServices = 4
};

enum {
    gestaltInternalDisplay = 'idsp'
};

enum {
    gestaltKeyboardType = 'kbd ',
    gestaltMacKbd = 1,
    gestaltMacAndPad = 2,
    gestaltMacPlusKbd = 3,
    gestaltUnknownThirdPartyKbd = 3,
    gestaltExtADBKbd = 4,
    gestaltStdADBKbd = 5,
    gestaltPrtblADBKbd = 6,
    gestaltPrtblISOKbd = 7,
    gestaltStdISOADBKbd = 8,
    gestaltExtISOADBKbd = 9,
    gestaltADBKbdII = 10,
    gestaltADBISOKbdII = 11,
    gestaltPwrBookADBKbd = 12,
    gestaltPwrBookISOADBKbd = 13,
    gestaltAppleAdjustKeypad = 14,
    gestaltAppleAdjustADBKbd = 15,
    gestaltAppleAdjustISOKbd = 16,
    gestaltJapanAdjustADBKbd = 17,
    gestaltPwrBkExtISOKbd = 20,
    gestaltPwrBkExtJISKbd = 21,
    gestaltPwrBkExtADBKbd = 24,
    gestaltPS2Keyboard = 27,
    gestaltPwrBkSubDomKbd = 28,
    gestaltPwrBkSubISOKbd = 29,
    gestaltPwrBkSubJISKbd = 30,
    gestaltPortableUSBANSIKbd = 37,
    gestaltPortableUSBISOKbd = 38,
    gestaltPortableUSBJISKbd = 39,
    gestaltThirdPartyANSIKbd = 40,
    gestaltThirdPartyISOKbd = 41,
    gestaltThirdPartyJISKbd = 42,
    gestaltPwrBkEKDomKbd = 195,
    gestaltPwrBkEKISOKbd = 196,
    gestaltPwrBkEKJISKbd = 197,
    gestaltUSBCosmoANSIKbd = 198,
    gestaltUSBCosmoISOKbd = 199,
    gestaltUSBCosmoJISKbd = 200,
    gestaltPwrBk99JISKbd = 201,
    gestaltUSBAndyANSIKbd = 204,
    gestaltUSBAndyISOKbd = 205,
    gestaltUSBAndyJISKbd = 206
};

enum {
    gestaltPortable2001ANSIKbd = 202,
    gestaltPortable2001ISOKbd = 203,
    gestaltPortable2001JISKbd = 207
};

enum {
    gestaltUSBProF16ANSIKbd = 34,
    gestaltUSBProF16ISOKbd = 35,
    gestaltUSBProF16JISKbd = 36,
    gestaltProF16ANSIKbd = 31,
    gestaltProF16ISOKbd = 32,
    gestaltProF16JISKbd = 33
};

enum {
    gestaltUDFSupport = 'kudf'
};

enum {
    gestaltLowMemorySize = 'lmem'
};

enum {
    gestaltLogicalRAMSize = 'lram'
};

enum {
    gestaltMachineType = 'mach',
    gestaltClassic = 1,
    gestaltMacXL = 2,
    gestaltMac512KE = 3,
    gestaltMacPlus = 4,
    gestaltMacSE = 5,
    gestaltMacII = 6,
    gestaltMacIIx = 7,
    gestaltMacIIcx = 8,
    gestaltMacSE030 = 9,
    gestaltPortable = 10,
    gestaltMacIIci = 11,
    gestaltPowerMac8100_120 = 12,
    gestaltMacIIfx = 13,
    gestaltMacClassic = 17,
    gestaltMacIIsi = 18,
    gestaltMacLC = 19,
    gestaltMacQuadra900 = 20,
    gestaltPowerBook170 = 21,
    gestaltMacQuadra700 = 22,
    gestaltClassicII = 23,
    gestaltPowerBook100 = 24,
    gestaltPowerBook140 = 25,
    gestaltMacQuadra950 = 26,
    gestaltMacLCIII = 27,
    gestaltPerforma450 = gestaltMacLCIII,
    gestaltPowerBookDuo210 = 29,
    gestaltMacCentris650 = 30,
    gestaltPowerBookDuo230 = 32,
    gestaltPowerBook180 = 33,
    gestaltPowerBook160 = 34,
    gestaltMacQuadra800 = 35,
    gestaltMacQuadra650 = 36,
    gestaltMacLCII = 37,
    gestaltPowerBookDuo250 = 38,
    gestaltAWS9150_80 = 39,
    gestaltPowerMac8100_110 = 40,
    gestaltAWS8150_110 = gestaltPowerMac8100_110,
    gestaltPowerMac5200 = 41,
    gestaltPowerMac5260 = gestaltPowerMac5200,
    gestaltPerforma5300 = gestaltPowerMac5200,
    gestaltPowerMac6200 = 42,
    gestaltPerforma6300 = gestaltPowerMac6200,
    gestaltMacIIvi = 44,
    gestaltMacIIvm = 45,
    gestaltPerforma600 = gestaltMacIIvm,
    gestaltPowerMac7100_80 = 47,
    gestaltMacIIvx = 48,
    gestaltMacColorClassic = 49,
    gestaltPerforma250 = gestaltMacColorClassic,
    gestaltPowerBook165c = 50,
    gestaltMacCentris610 = 52,
    gestaltMacQuadra610 = 53,
    gestaltPowerBook145 = 54,
    gestaltPowerMac8100_100 = 55,
    gestaltMacLC520 = 56,
    gestaltAWS9150_120 = 57,
    gestaltPowerMac6400 = 58,
    gestaltPerforma6400 = gestaltPowerMac6400,
    gestaltPerforma6360 = gestaltPerforma6400,
    gestaltMacCentris660AV = 60,
    gestaltMacQuadra660AV = gestaltMacCentris660AV,
    gestaltPerforma46x = 62,
    gestaltPowerMac8100_80 = 65,
    gestaltAWS8150_80 = gestaltPowerMac8100_80,
    gestaltPowerMac9500 = 67,
    gestaltPowerMac9600 = gestaltPowerMac9500,
    gestaltPowerMac7500 = 68,
    gestaltPowerMac7600 = gestaltPowerMac7500,
    gestaltPowerMac8500 = 69,
    gestaltPowerMac8600 = gestaltPowerMac8500,
    gestaltAWS8550 = gestaltPowerMac7500,
    gestaltPowerBook180c = 71,
    gestaltPowerBook520 = 72,
    gestaltPowerBook520c = gestaltPowerBook520,
    gestaltPowerBook540 = gestaltPowerBook520,
    gestaltPowerBook540c = gestaltPowerBook520,
    gestaltPowerMac5400 = 74,
    gestaltPowerMac6100_60 = 75,
    gestaltAWS6150_60 = gestaltPowerMac6100_60,
    gestaltPowerBookDuo270c = 77,
    gestaltMacQuadra840AV = 78,
    gestaltPerforma550 = 80,
    gestaltPowerBook165 = 84,
    gestaltPowerBook190 = 85,
    gestaltMacTV = 88,
    gestaltMacLC475 = 89,
    gestaltPerforma47x = gestaltMacLC475,
    gestaltMacLC575 = 92,
    gestaltMacQuadra605 = 94,
    gestaltMacQuadra630 = 98,
    gestaltMacLC580 = 99,
    gestaltPerforma580 = gestaltMacLC580,
    gestaltPowerMac6100_66 = 100,
    gestaltAWS6150_66 = gestaltPowerMac6100_66,
    gestaltPowerBookDuo280 = 102,
    gestaltPowerBookDuo280c = 103,
    gestaltPowerMacLC475 = 104,
    gestaltPowerMacPerforma47x = gestaltPowerMacLC475,
    gestaltPowerMacLC575 = 105,
    gestaltPowerMacPerforma57x = gestaltPowerMacLC575,
    gestaltPowerMacQuadra630 = 106,
    gestaltPowerMacLC630 = gestaltPowerMacQuadra630,
    gestaltPowerMacPerforma63x = gestaltPowerMacQuadra630,
    gestaltPowerMac7200 = 108,
    gestaltPowerMac7300 = 109,
    gestaltPowerMac7100_66 = 112,
    gestaltPowerBook150 = 115,
    gestaltPowerMacQuadra700 = 116,
    gestaltPowerMacQuadra900 = 117,
    gestaltPowerMacQuadra950 = 118,
    gestaltPowerMacCentris610 = 119,
    gestaltPowerMacCentris650 = 120,
    gestaltPowerMacQuadra610 = 121,
    gestaltPowerMacQuadra650 = 122,
    gestaltPowerMacQuadra800 = 123,
    gestaltPowerBookDuo2300 = 124,
    gestaltPowerBook500PPCUpgrade = 126,
    gestaltPowerBook5300 = 128,
    gestaltPowerBook1400 = 310,
    gestaltPowerBook3400 = 306,
    gestaltPowerBook2400 = 307,
    gestaltPowerBookG3Series = 312,
    gestaltPowerBookG3 = 313,
    gestaltPowerBookG3Series2 = 314,
    gestaltPowerMacNewWorld = 406,
    gestaltPowerMacG3 = 510,
    gestaltPowerMac5500 = 512,
    gestalt20thAnniversary = gestaltPowerMac5500,
    gestaltPowerMac6500 = 513,
    gestaltPowerMac4400_160 = 514,
    gestaltPowerMac4400 = 515,
    gestaltMacOSCompatibility = 1206
};

enum {
    gestaltQuadra605 = gestaltMacQuadra605,
    gestaltQuadra610 = gestaltMacQuadra610,
    gestaltQuadra630 = gestaltMacQuadra630,
    gestaltQuadra650 = gestaltMacQuadra650,
    gestaltQuadra660AV = gestaltMacQuadra660AV,
    gestaltQuadra700 = gestaltMacQuadra700,
    gestaltQuadra800 = gestaltMacQuadra800,
    gestaltQuadra840AV = gestaltMacQuadra840AV,
    gestaltQuadra900 = gestaltMacQuadra900,
    gestaltQuadra950 = gestaltMacQuadra950
};

enum {
    kMachineNameStrID = -16395
};

enum {
    gestaltSMPMailerVersion = 'malr'
};

enum {
    gestaltMediaBay = 'mbeh',
    gestaltMBLegacy = 0,
    gestaltMBSingleBay = 1,
    gestaltMBMultipleBays = 2
};

enum {
    gestaltMessageMgrVersion = 'mess'
};

enum {
    gestaltMenuMgrAttr = 'menu',
    gestaltMenuMgrPresent = (1L << 0),
    gestaltMenuMgrPresentBit = 0,
    gestaltMenuMgrAquaLayoutBit = 1,
    gestaltMenuMgrMultipleItemsWithCommandIDBit = 2,
    gestaltMenuMgrRetainsIconRefBit = 3,
    gestaltMenuMgrSendsMenuBoundsToDefProcBit = 4,
    gestaltMenuMgrMoreThanFiveMenusDeepBit = 5,
    gestaltMenuMgrCGImageMenuTitleBit = 6,
    gestaltMenuMgrPresentMask = (1L << gestaltMenuMgrPresentBit),
    gestaltMenuMgrAquaLayoutMask = (1L << gestaltMenuMgrAquaLayoutBit),
    gestaltMenuMgrMultipleItemsWithCommandIDMask = (1L << gestaltMenuMgrMultipleItemsWithCommandIDBit),
    gestaltMenuMgrRetainsIconRefMask = (1L << gestaltMenuMgrRetainsIconRefBit),
    gestaltMenuMgrSendsMenuBoundsToDefProcMask = (1L << gestaltMenuMgrSendsMenuBoundsToDefProcBit),
    gestaltMenuMgrMoreThanFiveMenusDeepMask = (1L << gestaltMenuMgrMoreThanFiveMenusDeepBit),
    gestaltMenuMgrCGImageMenuTitleMask = (1L << gestaltMenuMgrCGImageMenuTitleBit)
};

enum {
    gestaltMultipleUsersState = 'mfdr'
};

enum {
    gestaltMachineIcon = 'micn'
};

enum {
    gestaltMiscAttr = 'misc',
    gestaltScrollingThrottle = 0,
    gestaltSquareMenuBar = 2
};

enum {
    gestaltMixedModeVersion = 'mixd'
};

enum {
    gestaltMixedModeAttr = 'mixd',
    gestaltMixedModePowerPC = 0,
    gestaltPowerPCAware = 0,
    gestaltMixedModeCFM68K = 1,
    gestaltMixedModeCFM68KHasTrap = 2,
    gestaltMixedModeCFM68KHasState = 3
};

enum {
    gestaltQuickTimeConferencing = 'mtlk'
};

enum {
    gestaltMemoryMapAttr = 'mmap',
    gestaltMemoryMapSparse = 0
};

enum {
    gestaltMMUType = 'mmu ',
    gestaltNoMMU = 0,
    gestaltAMU = 1,
    gestalt68851 = 2,
    gestalt68030MMU = 3,
    gestalt68040MMU = 4,
    gestaltEMMU1 = 5
};

enum {
    gestaltUserVisibleMachineName = 'mnam'
};

enum {
    gestaltMPCallableAPIsAttr = 'mpsc',
    gestaltMPFileManager = 0,
    gestaltMPDeviceManager = 1,
    gestaltMPTrapCalls = 2
};

enum {
    gestaltStdNBPAttr = 'nlup',
    gestaltStdNBPPresent = 0,
    gestaltStdNBPSupportsAutoPosition = 1
};

enum {
    gestaltNotificationMgrAttr = 'nmgr',
    gestaltNotificationPresent = 0
};

enum {
    gestaltNameRegistryVersion = 'nreg'
};

enum {
    gestaltNuBusSlotCount = 'nubs'
};

enum {
    gestaltOCEToolboxVersion = 'ocet',
    gestaltOCETB = 258,
    gestaltSFServer = 256
};

enum {
    gestaltOCEToolboxAttr = 'oceu',
    gestaltOCETBPresent = 1,
    gestaltOCETBAvailable = 2,
    gestaltOCESFServerAvailable = 4,
    gestaltOCETBNativeGlueAvailable = 16
};

enum {
    gestaltOpenFirmwareInfo = 'opfw'
};

enum {
    gestaltOSAttr = 'os  ',
    gestaltSysZoneGrowable = 0,
    gestaltLaunchCanReturn = 1,
    gestaltLaunchFullFileSpec = 2,
    gestaltLaunchControl = 3,
    gestaltTempMemSupport = 4,
    gestaltRealTempMemory = 5,
    gestaltTempMemTracked = 6,
    gestaltIPCSupport = 7,
    gestaltSysDebuggerSupport = 8,
    gestaltNativeProcessMgrBit = 19,
    gestaltAltivecRegistersSwappedCorrectlyBit = 20
};

enum {
    gestaltOSTable = 'ostt'
};

enum {
    gestaltOpenTptNetworkSetup = 'otcf',
    gestaltOpenTptNetworkSetupLegacyImport = 0,
    gestaltOpenTptNetworkSetupLegacyExport = 1,
    gestaltOpenTptNetworkSetupSupportsMultihoming = 2
};

enum {
    gestaltOpenTptNetworkSetupVersion = 'otcv'
};

enum {
    gestaltOpenTptRemoteAccess = 'otra',
    gestaltOpenTptRemoteAccessPresent = 0,
    gestaltOpenTptRemoteAccessLoaded = 1,
    gestaltOpenTptRemoteAccessClientOnly = 2,
    gestaltOpenTptRemoteAccessPServer = 3,
    gestaltOpenTptRemoteAccessMPServer = 4,
    gestaltOpenTptPPPPresent = 5,
    gestaltOpenTptARAPPresent = 6
};

enum {
    gestaltOpenTptRemoteAccessVersion = 'otrv'
};

enum {
    gestaltOpenTptVersions = 'otvr'
};

enum {
    gestaltOpenTpt = 'otan',
    gestaltOpenTptPresentMask = 1,
    gestaltOpenTptLoadedMask = 2,
    gestaltOpenTptAppleTalkPresentMask = 4,
    gestaltOpenTptAppleTalkLoadedMask = 8,
    gestaltOpenTptTCPPresentMask = 16,
    gestaltOpenTptTCPLoadedMask = 32,
    gestaltOpenTptIPXSPXPresentMask = 64,
    gestaltOpenTptIPXSPXLoadedMask = 128,
    gestaltOpenTptPresentBit = 0,
    gestaltOpenTptLoadedBit = 1,
    gestaltOpenTptAppleTalkPresentBit = 2,
    gestaltOpenTptAppleTalkLoadedBit = 3,
    gestaltOpenTptTCPPresentBit = 4,
    gestaltOpenTptTCPLoadedBit = 5,
    gestaltOpenTptIPXSPXPresentBit = 6,
    gestaltOpenTptIPXSPXLoadedBit = 7
};

enum {
    gestaltPCCard = 'pccd',
    gestaltCardServicesPresent = 0,
    gestaltPCCardFamilyPresent = 1,
    gestaltPCCardHasPowerControl = 2,
    gestaltPCCardSupportsCardBus = 3
};

enum {
    gestaltProcClkSpeed = 'pclk'
};

enum {
    gestaltProcClkSpeedMHz = 'mclk'
};

enum {
    gestaltPCXAttr = 'pcxg',
    gestaltPCXHas8and16BitFAT = 0,
    gestaltPCXHasProDOS = 1,
    gestaltPCXNewUI = 2,
    gestaltPCXUseICMapping = 3
};

enum {
    gestaltLogicalPageSize = 'pgsz'
};

enum {
    gestaltScreenCaptureMain = 'pic1',
    gestaltScreenCaptureDir = 'pic2'
};

enum {
    gestaltGXPrintingMgrVersion = 'pmgr'
};

enum {
    gestaltPopupAttr = 'pop!',
    gestaltPopupPresent = 0
};

enum {
    gestaltPowerMgrAttr = 'powr',
    gestaltPMgrExists = 0,
    gestaltPMgrCPUIdle = 1,
    gestaltPMgrSCC = 2,
    gestaltPMgrSound = 3,
    gestaltPMgrDispatchExists = 4,
    gestaltPMgrSupportsAVPowerStateAtSleepWake = 5
};

enum {
    gestaltPowerMgrVers = 'pwrv'
};

enum {
    gestaltPPCToolboxAttr = 'ppc ',
    gestaltPPCToolboxPresent = 0,
    gestaltPPCSupportsRealTime = 4096,
    gestaltPPCSupportsIncoming = 1,
    gestaltPPCSupportsOutGoing = 2,
    gestaltPPCSupportsTCP_IP = 4,
    gestaltPPCSupportsIncomingAppleTalk = 16,
    gestaltPPCSupportsIncomingTCP_IP = 32,
    gestaltPPCSupportsOutgoingAppleTalk = 256,
    gestaltPPCSupportsOutgoingTCP_IP = 512
};

enum {
    gestaltPowerPCProcessorFeatures = 'ppcf',
    gestaltPowerPCHasGraphicsInstructions = 0,
    gestaltPowerPCHasSTFIWXInstruction = 1,
    gestaltPowerPCHasSquareRootInstructions = 2,
    gestaltPowerPCHasDCBAInstruction = 3,
    gestaltPowerPCHasVectorInstructions = 4,
    gestaltPowerPCHasDataStreams = 5,
    gestaltPowerPCHas64BitSupport = 6,
    gestaltPowerPCHasDCBTStreams = 7,
    gestaltPowerPCASArchitecture = 8,
    gestaltPowerPCIgnoresDCBST = 9
};

enum {
    gestaltProcessorType = 'proc',
    gestalt68000 = 1,
    gestalt68010 = 2,
    gestalt68020 = 3,
    gestalt68030 = 4,
    gestalt68040 = 5
};

enum {
    gestaltSDPPromptVersion = 'prpv'
};

enum {
    gestaltParityAttr = 'prty',
    gestaltHasParityCapability = 0,
    gestaltParityEnabled = 1
};

enum {
    gestaltQD3DVersion = 'q3v '
};

enum {
    gestaltQD3DViewer = 'q3vc',
    gestaltQD3DViewerPresent = 0
};

enum {
    gestaltQuickdrawVersion = 'qd  ',
    gestaltOriginalQD = 0,
    gestalt8BitQD = 256,
    gestalt32BitQD = 512,
    gestalt32BitQD11 = 513,
    gestalt32BitQD12 = 544,
    gestalt32BitQD13 = 560,
    gestaltAllegroQD = 592,
    gestaltMacOSXQD = 768
};

enum {
    gestaltQD3D = 'qd3d',
    gestaltQD3DPresent = 0
};

enum {
    gestaltGXVersion = 'qdgx'
};

enum {
    gestaltQuickdrawFeatures = 'qdrw',
    gestaltHasColor = 0,
    gestaltHasDeepGWorlds = 1,
    gestaltHasDirectPixMaps = 2,
    gestaltHasGrayishTextOr = 3,
    gestaltSupportsMirroring = 4,
    gestaltQDHasLongRowBytes = 5
};

enum {
    gestaltQDTextVersion = 'qdtx',
    gestaltOriginalQDText = 0,
    gestaltAllegroQDText = 256,
    gestaltMacOSXQDText = 512
};

enum {
    gestaltQDTextFeatures = 'qdtf',
    gestaltWSIISupport = 0,
    gestaltSbitFontSupport = 1,
    gestaltAntiAliasedTextAvailable = 2,
    gestaltOFA2available = 3,
    gestaltCreatesAliasFontRsrc = 4,
    gestaltNativeType1FontSupport = 5,
    gestaltCanUseCGTextRendering = 6
};

enum {
    gestaltQuickTimeConferencingInfo = 'qtci'
};

enum {
    gestaltQuickTimeVersion = 'qtim',
    gestaltQuickTime = 'qtim'
};

enum {
    gestaltQuickTimeFeatures = 'qtrs',
    gestaltPPCQuickTimeLibPresent = 0
};

enum {
    gestaltQuickTimeStreamingFeatures = 'qtsf'
};

enum {
    gestaltQuickTimeStreamingVersion = 'qtst'
};

enum {
    gestaltQuickTimeThreadSafeFeaturesAttr = 'qtth',
    gestaltQuickTimeThreadSafeICM = 0,
    gestaltQuickTimeThreadSafeMovieToolbox = 1,
    gestaltQuickTimeThreadSafeMovieImport = 2,
    gestaltQuickTimeThreadSafeMovieExport = 3,
    gestaltQuickTimeThreadSafeGraphicsImport = 4,
    gestaltQuickTimeThreadSafeGraphicsExport = 5,
    gestaltQuickTimeThreadSafeMoviePlayback = 6
};

enum {
    gestaltQTVRMgrAttr = 'qtvr',
    gestaltQTVRMgrPresent = 0,
    gestaltQTVRObjMoviesPresent = 1,
    gestaltQTVRCylinderPanosPresent = 2,
    gestaltQTVRCubicPanosPresent = 3
};

enum {
    gestaltQTVRMgrVers = 'qtvv'
};

enum {
    gestaltPhysicalRAMSize = 'ram '
};

enum {
    gestaltPhysicalRAMSizeInMegabytes = 'ramm'
};

enum {
    gestaltRBVAddr = 'rbv '
};

enum {
    gestaltROMSize = 'rom '
};

enum {
    gestaltROMVersion = 'romv'
};

enum {
    gestaltResourceMgrAttr = 'rsrc',
    gestaltPartialRsrcs = 0,
    gestaltHasResourceOverrides = 1
};

enum {
    gestaltResourceMgrBugFixesAttrs = 'rmbg',
    gestaltRMForceSysHeapRolledIn = 0,
    gestaltRMFakeAppleMenuItemsRolledIn = 1,
    gestaltSanityCheckResourceFiles = 2,
    gestaltSupportsFSpResourceFileAlreadyOpenBit = 3,
    gestaltRMSupportsFSCalls = 4,
    gestaltRMTypeIndexOrderingReverse = 8
};

enum {
    gestaltRealtimeMgrAttr = 'rtmr',
    gestaltRealtimeMgrPresent = 0
};

enum {
    gestaltSafeOFAttr = 'safe',
    gestaltVMZerosPagesBit = 0,
    gestaltInitHeapZerosOutHeapsBit = 1,
    gestaltNewHandleReturnsZeroedMemoryBit = 2,
    gestaltNewPtrReturnsZeroedMemoryBit = 3,
    gestaltFileAllocationZeroedBlocksBit = 4
};

enum {
    gestaltSCCReadAddr = 'sccr'
};

enum {
    gestaltSCCWriteAddr = 'sccw'
};

enum {
    gestaltScrapMgrAttr = 'scra',
    gestaltScrapMgrTranslationAware = 0
};

enum {
    gestaltScriptMgrVersion = 'scri'
};

enum {
    gestaltScriptCount = 'scr#'
};

enum {
    gestaltSCSI = 'scsi',
    gestaltAsyncSCSI = 0,
    gestaltAsyncSCSIINROM = 1,
    gestaltSCSISlotBoot = 2,
    gestaltSCSIPollSIH = 3
};

enum {
    gestaltControlStripAttr = 'sdev',
    gestaltControlStripExists = 0,
    gestaltControlStripVersionFixed = 1,
    gestaltControlStripUserFont = 2,
    gestaltControlStripUserHotKey = 3
};

enum {
    gestaltSDPStandardDirectoryVersion = 'sdvr'
};

enum {
    gestaltSerialAttr = 'ser ',
    gestaltHasGPIaToDCDa = 0,
    gestaltHasGPIaToRTxCa = 1,
    gestaltHasGPIbToDCDb = 2,
    gestaltHidePortA = 3,
    gestaltHidePortB = 4,
    gestaltPortADisabled = 5,
    gestaltPortBDisabled = 6
};

enum {
    gestaltShutdownAttributes = 'shut',
    gestaltShutdownHassdOnBootVolUnmount = 0
};

enum {
    gestaltNuBusConnectors = 'sltc'
};

enum {
    gestaltSlotAttr = 'slot',
    gestaltSlotMgrExists = 0,
    gestaltNuBusPresent = 1,
    gestaltSESlotPresent = 2,
    gestaltSE30SlotPresent = 3,
    gestaltPortableSlotPresent = 4
};

enum {
    gestaltFirstSlotNumber = 'slt1'
};

enum {
    gestaltSoundAttr = 'snd ',
    gestaltStereoCapability = 0,
    gestaltStereoMixing = 1,
    gestaltSoundIOMgrPresent = 3,
    gestaltBuiltInSoundInput = 4,
    gestaltHasSoundInputDevice = 5,
    gestaltPlayAndRecord = 6,
    gestalt16BitSoundIO = 7,
    gestaltStereoInput = 8,
    gestaltLineLevelInput = 9,
    gestaltSndPlayDoubleBuffer = 10,
    gestaltMultiChannels = 11,
    gestalt16BitAudioSupport = 12
};

enum {
    gestaltSplitOSAttr = 'spos',
    gestaltSplitOSBootDriveIsNetworkVolume = 0,
    gestaltSplitOSAware = 1,
    gestaltSplitOSEnablerVolumeIsDifferentFromBootVolume = 2,
    gestaltSplitOSMachineNameSetToNetworkNameTemp = 3,
    gestaltSplitOSMachineNameStartupDiskIsNonPersistent = 5
};

enum {
    gestaltSMPSPSendLetterVersion = 'spsl'
};

enum {
    gestaltSpeechRecognitionAttr = 'srta',
    gestaltDesktopSpeechRecognition = 1,
    gestaltTelephoneSpeechRecognition = 2
};

enum {
    gestaltSpeechRecognitionVersion = 'srtb'
};

enum {
    gestaltSoftwareVendorCode = 'srad',
    gestaltSoftwareVendorApple = 'Appl',
    gestaltSoftwareVendorLicensee = 'Lcns'
};

enum {
    gestaltStandardFileAttr = 'stdf',
    gestaltStandardFile58 = 0,
    gestaltStandardFileTranslationAware = 1,
    gestaltStandardFileHasColorIcons = 2,
    gestaltStandardFileUseGenericIcons = 3,
    gestaltStandardFileHasDynamicVolumeAllocation = 4
};

enum {
    gestaltSysArchitecture = 'sysa',
    gestalt68k = 1,
    gestaltPowerPC = 2,
    gestaltIntel = 10,
    gestaltArm = 20
};

enum {
    gestaltSystemUpdateVersion = 'sysu'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    gestaltSystemVersion = 'sysv',
    gestaltSystemVersionMajor = 'sys1',
    gestaltSystemVersionMinor = 'sys2',
    gestaltSystemVersionBugFix = 'sys3'
};

enum {
    gestaltToolboxTable = 'tbtt'
};

enum {
    gestaltTextEditVersion = 'te  ',
    gestaltTE1 = 1,
    gestaltTE2 = 2,
    gestaltTE3 = 3,
    gestaltTE4 = 4,
    gestaltTE5 = 5
};

enum {
    gestaltTE6 = 6
};

enum {
    gestaltTEAttr = 'teat',
    gestaltTEHasGetHiliteRgn = 0,
    gestaltTESupportsInlineInput = 1,
    gestaltTESupportsTextObjects = 2,
    gestaltTEHasWhiteBackground = 3
};

enum {
    gestaltTeleMgrAttr = 'tele',
    gestaltTeleMgrPresent = 0,
    gestaltTeleMgrPowerPCSupport = 1,
    gestaltTeleMgrSoundStreams = 2,
    gestaltTeleMgrAutoAnswer = 3,
    gestaltTeleMgrIndHandset = 4,
    gestaltTeleMgrSilenceDetect = 5,
    gestaltTeleMgrNewTELNewSupport = 6
};

enum {
    gestaltTermMgrAttr = 'term',
    gestaltTermMgrPresent = 0,
    gestaltTermMgrErrorString = 2
};

enum {
    gestaltThreadMgrAttr = 'thds',
    gestaltThreadMgrPresent = 0,
    gestaltSpecificMatchSupport = 1,
    gestaltThreadsLibraryPresent = 2
};

enum {
    gestaltTimeMgrVersion = 'tmgr',
    gestaltStandardTimeMgr = 1,
    gestaltRevisedTimeMgr = 2,
    gestaltExtendedTimeMgr = 3,
    gestaltNativeTimeMgr = 4
};

enum {
    gestaltTSMTEVersion = 'tmTV',
    gestaltTSMTE1 = 256,
    gestaltTSMTE15 = 336,
    gestaltTSMTE152 = 338
};

enum {
    gestaltTSMTEAttr = 'tmTE',
    gestaltTSMTEPresent = 0,
    gestaltTSMTE = 0
};

enum {
    gestaltAVLTreeAttr = 'tree',
    gestaltAVLTreePresentBit = 0,
    gestaltAVLTreeSupportsHandleBasedTreeBit = 1,
    gestaltAVLTreeSupportsTreeLockingBit = 2
};

enum {
    gestaltALMAttr = 'trip',
    gestaltALMPresent = 0,
    gestaltALMHasSFGroup = 1,
    gestaltALMHasCFMSupport = 2,
    gestaltALMHasRescanNotifiers = 3
};

enum {
    gestaltALMHasSFLocation = gestaltALMHasSFGroup
};

enum {
    gestaltTSMgrVersion = 'tsmv',
    gestaltTSMgr15 = 336,
    gestaltTSMgr20 = 512,
    gestaltTSMgr22 = 544,
    gestaltTSMgr23 = 560
};

enum {
    gestaltTSMgrAttr = 'tsma',
    gestaltTSMDisplayMgrAwareBit = 0,
    gestaltTSMdoesTSMTEBit = 1
};

enum {
    gestaltSpeechAttr = 'ttsc',
    gestaltSpeechMgrPresent = 0,
    gestaltSpeechHasPPCGlue = 1
};

enum {
    gestaltTVAttr = 'tv  ',
    gestaltHasTVTuner = 0,
    gestaltHasSoundFader = 1,
    gestaltHasHWClosedCaptioning = 2,
    gestaltHasIRRemote = 3,
    gestaltHasVidDecoderScaler = 4,
    gestaltHasStereoDecoder = 5,
    gestaltHasSerialFader = 6,
    gestaltHasFMTuner = 7,
    gestaltHasSystemIRFunction = 8,
    gestaltIRDisabled = 9,
    gestaltINeedIRPowerOffConfirm = 10,
    gestaltHasZoomedVideo = 11
};

enum {
    gestaltATSUVersion = 'uisv',
    gestaltOriginalATSUVersion = (1 << 16),
    gestaltATSUUpdate1 = (2 << 16),
    gestaltATSUUpdate2 = (3 << 16),
    gestaltATSUUpdate3 = (4 << 16),
    gestaltATSUUpdate4 = (5 << 16),
    gestaltATSUUpdate5 = (6 << 16),
    gestaltATSUUpdate6 = (7 << 16),
    gestaltATSUUpdate7 = (8 << 16)
};

enum {
    gestaltATSUFeatures = 'uisf',
    gestaltATSUTrackingFeature = 1,
    gestaltATSUMemoryFeature = 1,
    gestaltATSUFallbacksFeature = 1,
    gestaltATSUGlyphBoundsFeature = 1,
    gestaltATSULineControlFeature = 1,
    gestaltATSULayoutCreateAndCopyFeature = 1,
    gestaltATSULayoutCacheClearFeature = 1,
    gestaltATSUTextLocatorUsageFeature = 2,
    gestaltATSULowLevelOrigFeatures = 4,
    gestaltATSUFallbacksObjFeatures = 8,
    gestaltATSUIgnoreLeadingFeature = 8,
    gestaltATSUByCharacterClusterFeature = 16,
    gestaltATSUAscentDescentControlsFeature = 16,
    gestaltATSUHighlightInactiveTextFeature = 16,
    gestaltATSUPositionToCursorFeature = 16,
    gestaltATSUBatchBreakLinesFeature = 16,
    gestaltATSUTabSupportFeature = 16,
    gestaltATSUDirectAccess = 16,
    gestaltATSUDecimalTabFeature = 32,
    gestaltATSUBiDiCursorPositionFeature = 32,
    gestaltATSUNearestCharLineBreakFeature = 32,
    gestaltATSUHighlightColorControlFeature = 32,
    gestaltATSUUnderlineOptionsStyleFeature = 32,
    gestaltATSUStrikeThroughStyleFeature = 32,
    gestaltATSUDropShadowStyleFeature = 32
};

enum {
    gestaltUSBAttr = 'usb ',
    gestaltUSBPresent = 0,
    gestaltUSBHasIsoch = 1
};

enum {
    gestaltUSBVersion = 'usbv'
};

enum {
    gestaltVersion = 'vers',
    gestaltValueImplementedVers = 5
};

enum {
    gestaltVIA1Addr = 'via1'
};

enum {
    gestaltVIA2Addr = 'via2'
};

enum {
    gestaltVMAttr = 'vm  ',
    gestaltVMPresent = 0,
    gestaltVMHasLockMemoryForOutput = 1,
    gestaltVMFilemappingOn = 3,
    gestaltVMHasPagingControl = 4
};

enum {
    gestaltVMInfoType = 'vmin',
    gestaltVMInfoSizeStorageType = 0,
    gestaltVMInfoSizeType = 1,
    gestaltVMInfoSimpleType = 2,
    gestaltVMInfoNoneType = 3
};

enum {
    gestaltVMBackingStoreFileRefNum = 'vmbs'
};

enum {
    gestaltALMVers = 'walk'
};

enum {
    gestaltWindowMgrAttr = 'wind',
    gestaltWindowMgrPresent = (1L << 0),
    gestaltWindowMgrPresentBit = 0,
    gestaltExtendedWindowAttributes = 1,
    gestaltExtendedWindowAttributesBit = 1,
    gestaltHasFloatingWindows = 2,
    gestaltHasFloatingWindowsBit = 2,
    gestaltHasWindowBuffering = 3,
    gestaltHasWindowBufferingBit = 3,
    gestaltWindowLiveResizeBit = 4,
    gestaltWindowMinimizeToDockBit = 5,
    gestaltHasWindowShadowsBit = 6,
    gestaltSheetsAreWindowModalBit = 7,
    gestaltFrontWindowMayBeHiddenBit = 8,
    gestaltWindowMgrPresentMask = (1L << gestaltWindowMgrPresentBit),
    gestaltExtendedWindowAttributesMask = (1L << gestaltExtendedWindowAttributesBit),
    gestaltHasFloatingWindowsMask = (1L << gestaltHasFloatingWindowsBit),
    gestaltHasWindowBufferingMask = (1L << gestaltHasWindowBufferingBit),
    gestaltWindowLiveResizeMask = (1L << gestaltWindowLiveResizeBit),
    gestaltWindowMinimizeToDockMask = (1L << gestaltWindowMinimizeToDockBit),
    gestaltHasWindowShadowsMask = (1L << gestaltHasWindowShadowsBit),
    gestaltSheetsAreWindowModalMask = (1L << gestaltSheetsAreWindowModalBit),
    gestaltFrontWindowMayBeHiddenMask = (1L << gestaltFrontWindowMayBeHiddenBit)
};

enum {
    gestaltHasSingleWindowModeBit = 8,
    gestaltHasSingleWindowModeMask = (1L << gestaltHasSingleWindowModeBit)
};

enum {
    gestaltX86Features = 'x86f',
    gestaltX86HasFPU = 0,
    gestaltX86HasVME = 1,
    gestaltX86HasDE = 2,
    gestaltX86HasPSE = 3,
    gestaltX86HasTSC = 4,
    gestaltX86HasMSR = 5,
    gestaltX86HasPAE = 6,
    gestaltX86HasMCE = 7,
    gestaltX86HasCX8 = 8,
    gestaltX86HasAPIC = 9,
    gestaltX86HasSEP = 11,
    gestaltX86HasMTRR = 12,
    gestaltX86HasPGE = 13,
    gestaltX86HasMCA = 14,
    gestaltX86HasCMOV = 15,
    gestaltX86HasPAT = 16,
    gestaltX86HasPSE36 = 17,
    gestaltX86HasPSN = 18,
    gestaltX86HasCLFSH = 19,
    gestaltX86Serviced20 = 20,
    gestaltX86HasDS = 21,
    gestaltX86ResACPI = 22,
    gestaltX86HasMMX = 23,
    gestaltX86HasFXSR = 24,
    gestaltX86HasSSE = 25,
    gestaltX86HasSSE2 = 26,
    gestaltX86HasSS = 27,
    gestaltX86HasHTT = 28,
    gestaltX86HasTM = 29
};

enum {
    gestaltX86AdditionalFeatures = 'x86a',
    gestaltX86HasSSE3 = 0,
    gestaltX86HasMONITOR = 3,
    gestaltX86HasDSCPL = 4,
    gestaltX86HasVMX = 5,
    gestaltX86HasSMX = 6,
    gestaltX86HasEST = 7,
    gestaltX86HasTM2 = 8,
    gestaltX86HasSupplementalSSE3 = 9,
    gestaltX86HasCID = 10,
    gestaltX86HasCX16 = 13,
    gestaltX86HasxTPR = 14
};

enum {
    gestaltTranslationAttr = 'xlat',
    gestaltTranslationMgrExists = 0,
    gestaltTranslationMgrHintOrder = 1,
    gestaltTranslationPPCAvail = 2,
    gestaltTranslationGetPathAPIAvail = 3
};

enum {
    gestaltExtToolboxTable = 'xttt'
};

enum {
    gestaltUSBPrinterSharingVersion = 'zak ',
    gestaltUSBPrinterSharingVersionMask = 65535,
    gestaltUSBPrinterSharingAttr = 'zak ',
    gestaltUSBPrinterSharingAttrMask = (int)4294901760U,
    gestaltUSBPrinterSharingAttrRunning = (int)2147483648U,
    gestaltUSBPrinterSharingAttrBooted = 1073741824
};

enum {
    gestaltWorldScriptIIVersion = 'doub',
    gestaltWorldScriptIIAttr = 'wsat',
    gestaltWSIICanPrintWithoutPrGeneralBit = 0
};

#ifdef __cplusplus
}
#endif
