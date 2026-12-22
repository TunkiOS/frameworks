#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kAEFinderSuite = 'fndr'
};

enum {
    kAECleanUp = 'fclu',
    kAEEject = 'ejct',
    kAEEmpty = 'empt',
    kAEErase = 'fera',
    kAEGestalt = 'gstl',
    kAEPutAway = 'ptwy',
    kAERebuildDesktopDB = 'rddb',
    kAESync = 'fupd',
    kAEInterceptOpen = 'fopn'
};

enum {
    kAEDatabaseSuite = 'DATA',
    kAESort = 'SORT'
};

enum {
    cInternalFinderObject = 'obj '
};

enum {
    cAliasFile = 'alia',
    cApplicationFile = 'appf',
    cControlPanelFile = 'ccdv',
    cDeskAccessoryFile = 'dafi',
    cDocumentFile = 'docf',
    cFontFile = 'fntf',
    cSoundFile = 'sndf',
    cClippingFile = 'clpf',
    cContainer = 'ctnr',
    cDesktop = 'cdsk',
    cSharableContainer = 'sctr',
    cDisk = 'cdis',
    cFolder = 'cfol',
    cSuitcase = 'stcs',
    cAccessorySuitcase = 'dsut',
    cFontSuitcase = 'fsut',
    cTrash = 'ctrs',
    cDesktopPrinter = 'dskp',
    cPackage = 'pack',
    cContentSpace = 'dwnd',
    cContainerWindow = 'cwnd',
    cInfoWindow = 'iwnd',
    cSharingWindow = 'swnd',
    cStatusWindow = 'qwnd',
    cClippingWindow = 'lwnd',
    cPreferencesWindow = 'pwnd',
    cDTPWindow = 'dtpw',
    cProcess = 'prcs',
    cAccessoryProcess = 'pcda',
    cApplicationProcess = 'pcap',
    cGroup = 'sgrp',
    cUser = 'cuse',
    cSharingPrivileges = 'priv',
    cPreferences = 'cprf',
    cLabel = 'clbl',
    cSound = 'snd ',
    cAliasList = 'alst',
    cSpecialFolders = 'spfl',
    cOnlineDisk = 'cods',
    cOnlineLocalDisk = 'clds',
    cOnlineRemoteDisk = 'crds',
    cEntireContents = 'ects',
    cIconFamily = 'ifam'
};

enum {
    pComment = 'comt',
    pContainer = cContainer,
    pContentSpace = cContentSpace,
    pCreationDateOld = 'crtd',
    pCreationDate = 'ascd',
    pDescription = 'dscr',
    pDisk = cDisk,
    pFolderOld = cFolder,
    pFolder = 'asdr',
    pIconBitmap = 'iimg',
    pInfoWindow = cInfoWindow,
    pKind = 'kind',
    pLabelIndex = 'labi',
    pModificationDateOld = 'modd',
    pModificationDate = 'asmo',
    pPhysicalSize = 'phys',
    pPosition = 'posn',
    pIsSelected = 'issl',
    pSize = pPointSize,
    pWindow = cWindow,
    pPreferencesWindow = cPreferencesWindow
};

enum {
    pFileCreator = 'fcrt',
    pFileType = 'asty',
    pFileTypeOld = 'fitp',
    pIsLocked = 'aslk',
    pIsLockedOld = 'islk',
    pProductVersion = 'ver2'
};

enum {
    pOriginalItem = 'orig'
};

enum {
    pMinAppPartition = 'mprt',
    pAppPartition = 'appt',
    pSuggestedAppPartition = 'sprt',
    pIsScriptable = 'isab'
};

enum {
    pInternetLocation = 'iloc'
};

enum {
    pSound = 'snd '
};

enum {
    pShowFolderSize = 'sfsz',
    pShowComment = 'scom',
    pShowDate = 'sdat',
    pShowCreationDate = 'scda',
    pShowKind = 'sknd',
    pShowLabel = 'slbl',
    pShowSize = 'ssiz',
    pShowVersion = 'svrs',
    pSortDirection = 'sord',
    pShowDiskInfo = 'sdin',
    pListViewIconSize = 'lvis',
    pGridIcons = 'fgrd',
    pStaggerIcons = 'fstg',
    pViewFont = 'vfnt',
    pViewFontSize = 'vfsz'
};

enum {
    pCompletelyExpanded = 'pexc',
    pContainerWindow = cContainerWindow,
    pEntireContents = cEntireContents,
    pExpandable = 'pexa',
    pExpanded = 'pexp',
    pPreviousView = 'svew',
    pView = 'pvew',
    pIconSize = pListViewIconSize,
    pKeepArranged = 'arrg',
    pKeepArrangedBy = 'arby'
};

enum {
    pStartupDisk = 'sdsk',
    pTrash = 'trsh'
};

enum {
    pOwner = 'sown',
    pOwnerPrivileges = 'ownr',
    pGroup = cGroup,
    pGroupPrivileges = 'gppr',
    pGuestPrivileges = 'gstp',
    pArePrivilegesInherited = 'iprv',
    pExported = 'sexp',
    pMounted = 'smou',
    pSharingProtection = 'spro',
    pSharing = 'shar',
    pSharingWindow = cSharingWindow
};

enum {
    pCapacity = 'capa',
    pEjectable = 'isej',
    pFreeSpace = 'frsp',
    pLocal = 'isrv',
    pIsStartup = 'istd'
};

enum {
    pWarnOnEmpty = 'warn'
};

enum {
    pIsZoomedFull = 'zumf',
    pIsPopup = 'drwr',
    pIsPulledOpen = 'pull',
    pIsCollapsed = 'wshd'
};

enum {
    pObject = cObject
};

enum {
    pSharableContainer = cSharableContainer
};

enum {
    pInfoPanel = 'panl'
};

enum {
    pFileShareOn = 'fshr',
    pFileShareStartingUp = 'fsup',
    pProgramLinkingOn = 'iac '
};

enum {
    pShowModificationDate = pShowDate,
    pUseRelativeDate = 'urdt',
    pDelayBeforeSpringing = 'dela',
    pSpringOpenFolders = 'sprg',
    pUseShortMenus = 'usme',
    pUseWideGrid = 'uswg',
    pLabel1 = 'lbl1',
    pLabel2 = 'lbl2',
    pLabel3 = 'lbl3',
    pLabel4 = 'lbl4',
    pLabel5 = 'lbl5',
    pLabel6 = 'lbl6',
    pLabel7 = 'lbl7',
    pDefaultIconViewIconSize = 'iisz',
    pDefaultButtonViewIconSize = 'bisz',
    pDefaultListViewIconSize = 'lisz',
    pIconViewArrangement = 'iarr',
    pButtonViewArrangement = 'barr'
};

enum {
    pNoArrangement = 'narr',
    pSnapToGridArrangement = 'grda',
    pByNameArrangement = 'nama',
    pByModificationDateArrangement = 'mdta',
    pByCreationDateArrangement = 'cdta',
    pBySizeArrangement = 'siza',
    pByKindArrangement = 'kina',
    pByLabelArrangement = 'laba'
};

enum {
    pFile = cFile,
    pPartitionSpaceUsed = 'pusd',
    pLocalAndRemoteEvents = 'revt',
    pHasScriptingTerminology = 'hscr'
};

enum {
    pDeskAccessoryFile = cDeskAccessoryFile
};

enum {
    pApplicationFile = cApplicationFile
};

enum {
    pCanConnect = 'ccon',
    pCanChangePassword = 'ccpw',
    pCanDoProgramLinking = 'ciac',
    pIsOwner = 'isow',
    pARADialIn = 'arad',
    pShouldCallBack = 'calb',
    pCallBackNumber = 'cbnm'
};

enum {
    pAboutMacintosh = 'abbx',
    pAppleMenuItemsFolder = 'amnu',
    pControlPanelsFolder = 'ctrl',
    pDesktop = 'desk',
    pExtensionsFolder = 'extn',
    pFinderPreferences = 'pfrp',
    pFontsFolder = 'font',
    pFontsFolderPreAllegro = 'ffnt',
    pLargestFreeBlock = 'mfre',
    pPreferencesFolder = 'pref',
    pShortCuts = 'scut',
    pShutdownFolder = 'shdf',
    pStartupItemsFolder = 'strt',
    pSystemFolder = 'macs',
    pTemporaryFolder = 'temp',
    pViewPreferences = 'pvwp',
    pStartingUp = 'awak'
};

enum {
    pSeeFiles = 'prvr',
    pSeeFolders = 'prvs',
    pMakeChanges = 'prvw'
};

enum {
    pSmallIcon = 'smic',
    pSmallButton = 'smbu',
    pLargeButton = 'lgbu',
    pGrid = 'grid'
};

enum {
    enumViewBy = 'vwby',
    enumGestalt = 'gsen',
    enumConflicts = 'cflc',
    enumExistingItems = 'exsi',
    enumOlderItems = 'oldr'
};

enum {
    enumDate = 'enda',
    enumAnyDate = 'anyd',
    enumToday = 'tday',
    enumYesterday = 'yday',
    enumThisWeek = 'twek',
    enumLastWeek = 'lwek',
    enumThisMonth = 'tmon',
    enumLastMonth = 'lmon',
    enumThisYear = 'tyer',
    enumLastYear = 'lyer',
    enumBeforeDate = 'bfdt',
    enumAfterDate = 'afdt',
    enumBetweenDate = 'btdt',
    enumOnDate = 'ondt'
};

enum {
    enumAllDocuments = 'alld',
    enumFolders = 'fold',
    enumAliases = 'alia',
    enumStationery = 'stat'
};

enum {
    enumWhere = 'wher',
    enumAllLocalDisks = 'aldk',
    enumAllRemoteDisks = 'ardk',
    enumAllDisks = 'alld',
    enumAllOpenFolders = 'aofo'
};

enum {
    enumIconSize = 'isiz',
    enumSmallIconSize = pSmallIcon,
    enumMiniIconSize = 'miic',
    enumLargeIconSize = 'lgic'
};

enum {
    enumSortDirection = 'sodr',
    enumSortDirectionNormal = 'snrm',
    enumSortDirectionReverse = 'srvs'
};

enum {
    enumArrangement = 'earr'
};

enum {
    enumInfoWindowPanel = 'ipnl',
    enumGeneralPanel = 'gpnl',
    enumSharingPanel = 'spnl',
    enumStatusNConfigPanel = 'scnl',
    enumFontsPanel = 'fpnl',
    enumMemoryPanel = 'mpnl'
};

enum {
    enumPrefsWindowPanel = 'pple',
    enumPrefsGeneralPanel = 'pgnp',
    enumPrefsLabelPanel = 'plbp',
    enumPrefsIconViewPanel = 'pivp',
    enumPrefsButtonViewPanel = 'pbvp',
    enumPrefsListViewPanel = 'plvp'
};

enum {
    typeIconFamily = cIconFamily,
    typeIconAndMask = 'ICN#',
    type8BitMask = 'l8mk',
    type32BitIcon = 'il32',
    type8BitIcon = 'icl8',
    type4BitIcon = 'icl4',
    typeSmallIconAndMask = 'ics#',
    typeSmall8BitMask = 's8mk',
    typeSmall32BitIcon = 'is32',
    typeSmall8BitIcon = 'ics8',
    typeSmall4BitIcon = 'ics4',
    typeRelativeTime = 'rtim',
    typeConceptualTime = 'timc'
};

enum {
    keyIconAndMask = 'ICN#',
    key32BitIcon = 'il32',
    key8BitIcon = 'icl8',
    key4BitIcon = 'icl4',
    key8BitMask = 'l8mk',
    keySmallIconAndMask = 'ics#',
    keySmall8BitIcon = 'ics8',
    keySmall4BitIcon = 'ics4',
    keySmall32BitIcon = 'is32',
    keySmall8BitMask = 's8mk',
    keyMini1BitMask = 'icm#',
    keyMini4BitIcon = 'icm4',
    keyMini8BitIcon = 'icm8',
    keyAEUsing = 'usin',
    keyAEReplacing = 'alrp',
    keyAENoAutoRouting = 'rout',
    keyLocalPositionList = 'mvpl',
    keyGlobalPositionList = 'mvpg',
    keyRedirectedDocumentList = 'fpdl'
};

enum {
    keyASPrepositionHas = 'has ',
    keyAll = 'kyal',
    keyOldFinderItems = 'fsel'
};

enum {
    formAlias = typeAlias,
    formCreator = pFileCreator
};

enum {
    errFinderIsBusy = -15260,
    errFinderWindowNotOpen = -15261,
    errFinderCannotPutAway = -15262,
    errFinderWindowMustBeIconView = -15263,
    errFinderWindowMustBeListView = -15264,
    errFinderCantMoveToDestination = -15265,
    errFinderCantMoveSource = -15266,
    errFinderCantOverwrite = -15267,
    errFinderIncestuousMove = -15268,
    errFinderCantMoveToAncestor = -15269,
    errFinderCantUseTrashedItems = -15270,
    errFinderItemAlreadyInDest = -15271,
    errFinderUnknownUser = -15272,
    errFinderSharePointsCantInherit = -15273,
    errFinderWindowWrongType = -15274,
    errFinderPropertyNowWindowBased = -15275,
    errFinderAppFolderProtected = -15276,
    errFinderSysFolderProtected = -15277,
    errFinderBoundsWrong = -15278,
    errAEValueOutOfRange = -15279,
    errFinderPropertyDoesNotApply = -15280,
    errFinderFileSharingMustBeOn = -15281,
    errFinderMustBeActive = -15282,
    errFinderVolumeNotFound = -15283,
    errFinderLockedItemsInTrash = -15284,
    errFinderOnlyLockedItemsInTrash = -15285,
    errFinderProgramLinkingMustBeOn = -15286,
    errFinderWindowMustBeButtonView = -15287,
    errFinderBadPackageContents = -15288,
    errFinderUnsupportedInsidePackages = -15289,
    errFinderCorruptOpenFolderList = -15290,
    errFinderNoInvisibleFiles = -15291,
    errFinderCantDeleteImmediately = -15292,
    errFinderLastReserved = -15379
};

#ifdef __cplusplus
}
#endif
