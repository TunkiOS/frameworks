#pragma once
#include <os/availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cAEList = 'list',
    cApplication = 'capp',
    cArc = 'carc',
    cBoolean = 'bool',
    cCell = 'ccel',
    cChar = 'cha ',
    cColorTable = 'clrt',
    cColumn = 'ccol',
    cDocument = 'docu',
    cDrawingArea = 'cdrw',
    cEnumeration = 'enum',
    cFile = 'file',
    cFixed = 'fixd',
    cFixedPoint = 'fpnt',
    cFixedRectangle = 'frct',
    cGraphicLine = 'glin',
    cGraphicObject = 'cgob',
    cGraphicShape = 'cgsh',
    cGraphicText = 'cgtx',
    cGroupedGraphic = 'cpic'
};
#else

enum {
    cAEList = 'list',
    cApplication = 'capp',
    cArc = 'carc',
    cBoolean = 'bool',
    cCell = 'ccel',
    cChar = 'cha ',
    cColorTable = 'clrt',
    cColumn = 'ccol',
    cDocument = 'docu',
    cDrawingArea = 'cdrw',
    cEnumeration = 'enum',
    cFile = 'file',
    cFixed = 'fixd',
    cFixedPoint = 'fpnt',
    cFixedRectangle = 'frct',
    cGraphicLine = 'glin',
    cGraphicObject = 'cgob',
    cGraphicShape = 'cgsh',
    cGraphicText = 'cgtx',
    cGroupedGraphic = 'cpic'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cInsertionLoc = 'insl',
    cInsertionPoint = 'cins',
    cIntlText = 'itxt',
    cIntlWritingCode = 'intl',
    cItem = 'citm',
    cLine = 'clin',
    cLongDateTime = 'ldt ',
    cLongFixed = 'lfxd',
    cLongFixedPoint = 'lfpt',
    cLongFixedRectangle = 'lfrc',
    cLongInteger = 'long',
    cLongPoint = 'lpnt',
    cLongRectangle = 'lrct',
    cMachineLoc = 'mLoc',
    cMenu = 'cmnu',
    cMenuItem = 'cmen',
    cObject = 'cobj',
    cObjectSpecifier = 'obj ',
    cOpenableObject = 'coob',
    cOval = 'covl'
};
#else

enum {
    cInsertionLoc = 'insl',
    cInsertionPoint = 'cins',
    cIntlText = 'itxt',
    cIntlWritingCode = 'intl',
    cItem = 'citm',
    cLine = 'clin',
    cLongDateTime = 'ldt ',
    cLongFixed = 'lfxd',
    cLongFixedPoint = 'lfpt',
    cLongFixedRectangle = 'lfrc',
    cLongInteger = 'long',
    cLongPoint = 'lpnt',
    cLongRectangle = 'lrct',
    cMachineLoc = 'mLoc',
    cMenu = 'cmnu',
    cMenuItem = 'cmen',
    cObject = 'cobj',
    cObjectSpecifier = 'obj ',
    cOpenableObject = 'coob',
    cOval = 'covl'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cParagraph = 'cpar',
    cPICT = 'PICT',
    cPixel = 'cpxl',
    cPixelMap = 'cpix',
    cPolygon = 'cpgn',
    cProperty = 'prop',
    cQDPoint = 'QDpt',
    cQDRectangle = 'qdrt',
    cRectangle = 'crec',
    cRGBColor = 'cRGB',
    cRotation = 'trot',
    cRoundedRectangle = 'crrc',
    cRow = 'crow',
    cSelection = 'csel',
    cShortInteger = 'shor',
    cTable = 'ctbl',
    cText = 'ctxt',
    cTextFlow = 'cflo',
    cTextStyles = 'tsty',
    cType = 'type'
};
#else

enum {
    cParagraph = 'cpar',
    cPICT = 'PICT',
    cPixel = 'cpxl',
    cPixelMap = 'cpix',
    cPolygon = 'cpgn',
    cProperty = 'prop',
    cQDPoint = 'QDpt',
    cQDRectangle = 'qdrt',
    cRectangle = 'crec',
    cRGBColor = 'cRGB',
    cRotation = 'trot',
    cRoundedRectangle = 'crrc',
    cRow = 'crow',
    cSelection = 'csel',
    cShortInteger = 'shor',
    cTable = 'ctbl',
    cText = 'ctxt',
    cTextFlow = 'cflo',
    cTextStyles = 'tsty',
    cType = 'type'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cVersion = 'vers',
    cWindow = 'cwin',
    cWord = 'cwor',
    enumArrows = 'arro',
    enumJustification = 'just',
    enumKeyForm = 'kfrm',
    enumPosition = 'posi',
    enumProtection = 'prtn',
    enumQuality = 'qual',
    enumSaveOptions = 'savo',
    enumStyle = 'styl',
    enumTransferMode = 'tran',
    kAEAbout = 'abou',
    kAEAfter = 'afte',
    kAEAliasSelection = 'sali',
    kAEAllCaps = 'alcp',
    kAEArrowAtEnd = 'aren',
    kAEArrowAtStart = 'arst',
    kAEArrowBothEnds = 'arbo'
};
#else

enum {
    cVersion = 'vers',
    cWindow = 'cwin',
    cWord = 'cwor',
    enumArrows = 'arro',
    enumJustification = 'just',
    enumKeyForm = 'kfrm',
    enumPosition = 'posi',
    enumProtection = 'prtn',
    enumQuality = 'qual',
    enumSaveOptions = 'savo',
    enumStyle = 'styl',
    enumTransferMode = 'tran',
    kAEAbout = 'abou',
    kAEAfter = 'afte',
    kAEAliasSelection = 'sali',
    kAEAllCaps = 'alcp',
    kAEArrowAtEnd = 'aren',
    kAEArrowAtStart = 'arst',
    kAEArrowBothEnds = 'arbo'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEAsk = 'ask ',
    kAEBefore = 'befo',
    kAEBeginning = 'bgng',
    kAEBeginsWith = 'bgwt',
    kAEBeginTransaction = 'begi',
    kAEBold = 'bold',
    kAECaseSensEquals = 'cseq',
    kAECentered = 'cent',
    kAEChangeView = 'view',
    kAEClone = 'clon',
    kAEClose = 'clos',
    kAECondensed = 'cond',
    kAEContains = 'cont',
    kAECopy = 'copy',
    kAECoreSuite = 'core',
    kAECountElements = 'cnte',
    kAECreateElement = 'crel',
    kAECreatePublisher = 'cpub',
    kAECut = 'cut ',
    kAEDelete = 'delo'
};
#else

enum {
    kAEAsk = 'ask ',
    kAEBefore = 'befo',
    kAEBeginning = 'bgng',
    kAEBeginsWith = 'bgwt',
    kAEBeginTransaction = 'begi',
    kAEBold = 'bold',
    kAECaseSensEquals = 'cseq',
    kAECentered = 'cent',
    kAEChangeView = 'view',
    kAEClone = 'clon',
    kAEClose = 'clos',
    kAECondensed = 'cond',
    kAEContains = 'cont',
    kAECopy = 'copy',
    kAECoreSuite = 'core',
    kAECountElements = 'cnte',
    kAECreateElement = 'crel',
    kAECreatePublisher = 'cpub',
    kAECut = 'cut ',
    kAEDelete = 'delo'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEDoObjectsExist = 'doex',
    kAEDoScript = 'dosc',
    kAEDrag = 'drag',
    kAEDuplicateSelection = 'sdup',
    kAEEditGraphic = 'edit',
    kAEEmptyTrash = 'empt',
    kAEEnd = 'end ',
    kAEEndsWith = 'ends',
    kAEEndTransaction = 'endt',
    kAEEquals = '=   ',
    kAEExpanded = 'pexp',
    kAEFast = 'fast',
    kAEFinderEvents = 'FNDR',
    kAEFormulaProtect = 'fpro',
    kAEFullyJustified = 'full',
    kAEGetClassInfo = 'qobj',
    kAEGetData = 'getd',
    kAEGetDataSize = 'dsiz',
    kAEGetEventInfo = 'gtei',
    kAEGetInfoSelection = 'sinf'
};
#else

enum {
    kAEDoObjectsExist = 'doex',
    kAEDoScript = 'dosc',
    kAEDrag = 'drag',
    kAEDuplicateSelection = 'sdup',
    kAEEditGraphic = 'edit',
    kAEEmptyTrash = 'empt',
    kAEEnd = 'end ',
    kAEEndsWith = 'ends',
    kAEEndTransaction = 'endt',
    kAEEquals = '=   ',
    kAEExpanded = 'pexp',
    kAEFast = 'fast',
    kAEFinderEvents = 'FNDR',
    kAEFormulaProtect = 'fpro',
    kAEFullyJustified = 'full',
    kAEGetClassInfo = 'qobj',
    kAEGetData = 'getd',
    kAEGetDataSize = 'dsiz',
    kAEGetEventInfo = 'gtei',
    kAEGetInfoSelection = 'sinf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEGetPrivilegeSelection = 'sprv',
    kAEGetSuiteInfo = 'gtsi',
    kAEGreaterThan = '>   ',
    kAEGreaterThanEquals = '>=  ',
    kAEGrow = 'grow',
    kAEHidden = 'hidn',
    kAEHiQuality = 'hiqu',
    kAEImageGraphic = 'imgr',
    kAEIsUniform = 'isun',
    kAEItalic = 'ital',
    kAELeftJustified = 'left',
    kAELessThan = '<   ',
    kAELessThanEquals = '<=  ',
    kAELowercase = 'lowc',
    kAEMakeObjectsVisible = 'mvis',
    kAEMiscStandards = 'misc',
    kAEModifiable = 'modf',
    kAEMove = 'move',
    kAENo = 'no  ',
    kAENoArrow = 'arno'
};
#else

enum {
    kAEGetPrivilegeSelection = 'sprv',
    kAEGetSuiteInfo = 'gtsi',
    kAEGreaterThan = '>   ',
    kAEGreaterThanEquals = '>=  ',
    kAEGrow = 'grow',
    kAEHidden = 'hidn',
    kAEHiQuality = 'hiqu',
    kAEImageGraphic = 'imgr',
    kAEIsUniform = 'isun',
    kAEItalic = 'ital',
    kAELeftJustified = 'left',
    kAELessThan = '<   ',
    kAELessThanEquals = '<=  ',
    kAELowercase = 'lowc',
    kAEMakeObjectsVisible = 'mvis',
    kAEMiscStandards = 'misc',
    kAEModifiable = 'modf',
    kAEMove = 'move',
    kAENo = 'no  ',
    kAENoArrow = 'arno'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAENonmodifiable = 'nmod',
    kAEOpen = 'odoc',
    kAEOpenSelection = 'sope',
    kAEOutline = 'outl',
    kAEPageSetup = 'pgsu',
    kAEPaste = 'past',
    kAEPlain = 'plan',
    kAEPrint = 'pdoc',
    kAEPrintSelection = 'spri',
    kAEPrintWindow = 'pwin',
    kAEPutAwaySelection = 'sput',
    kAEQDAddOver = 'addo',
    kAEQDAddPin = 'addp',
    kAEQDAdMax = 'admx',
    kAEQDAdMin = 'admn',
    kAEQDBic = 'bic ',
    kAEQDBlend = 'blnd',
    kAEQDCopy = 'cpy ',
    kAEQDNotBic = 'nbic',
    kAEQDNotCopy = 'ncpy'
};
#else

enum {
    kAENonmodifiable = 'nmod',
    kAEOpen = 'odoc',
    kAEOpenSelection = 'sope',
    kAEOutline = 'outl',
    kAEPageSetup = 'pgsu',
    kAEPaste = 'past',
    kAEPlain = 'plan',
    kAEPrint = 'pdoc',
    kAEPrintSelection = 'spri',
    kAEPrintWindow = 'pwin',
    kAEPutAwaySelection = 'sput',
    kAEQDAddOver = 'addo',
    kAEQDAddPin = 'addp',
    kAEQDAdMax = 'admx',
    kAEQDAdMin = 'admn',
    kAEQDBic = 'bic ',
    kAEQDBlend = 'blnd',
    kAEQDCopy = 'cpy ',
    kAEQDNotBic = 'nbic',
    kAEQDNotCopy = 'ncpy'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEQDNotOr = 'ntor',
    kAEQDNotXor = 'nxor',
    kAEQDOr = 'or  ',
    kAEQDSubOver = 'subo',
    kAEQDSubPin = 'subp',
    kAEQDSupplementalSuite = 'qdsp',
    kAEQDXor = 'xor ',
    kAEQuickdrawSuite = 'qdrw',
    kAEQuitAll = 'quia',
    kAERedo = 'redo',
    kAERegular = 'regl',
    kAEReopenApplication = 'rapp',
    kAEReplace = 'rplc',
    kAERequiredSuite = 'reqd',
    kAERestart = 'rest',
    kAERevealSelection = 'srev',
    kAERevert = 'rvrt',
    kAERightJustified = 'rght',
    kAESave = 'save',
    kAESelect = 'slct',
    kAESetData = 'setd'
};
#else

enum {
    kAEQDNotOr = 'ntor',
    kAEQDNotXor = 'nxor',
    kAEQDOr = 'or  ',
    kAEQDSubOver = 'subo',
    kAEQDSubPin = 'subp',
    kAEQDSupplementalSuite = 'qdsp',
    kAEQDXor = 'xor ',
    kAEQuickdrawSuite = 'qdrw',
    kAEQuitAll = 'quia',
    kAERedo = 'redo',
    kAERegular = 'regl',
    kAEReopenApplication = 'rapp',
    kAEReplace = 'rplc',
    kAERequiredSuite = 'reqd',
    kAERestart = 'rest',
    kAERevealSelection = 'srev',
    kAERevert = 'rvrt',
    kAERightJustified = 'rght',
    kAESave = 'save',
    kAESelect = 'slct',
    kAESetData = 'setd'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAESetPosition = 'posn',
    kAEShadow = 'shad',
    kAEShowClipboard = 'shcl',
    kAEShutDown = 'shut',
    kAESleep = 'slep',
    kAESmallCaps = 'smcp',
    kAESpecialClassProperties = 'c@#!',
    kAEStrikethrough = 'strk',
    kAESubscript = 'sbsc',
    kAESuperscript = 'spsc',
    kAETableSuite = 'tbls',
    kAETextSuite = 'TEXT',
    kAETransactionTerminated = 'ttrm',
    kAEUnderline = 'undl',
    kAEUndo = 'undo',
    kAEWholeWordEquals = 'wweq',
    kAEYes = 'yes ',
    kAEZoom = 'zoom'
};
#else

enum {
    kAESetPosition = 'posn',
    kAEShadow = 'shad',
    kAEShowClipboard = 'shcl',
    kAEShutDown = 'shut',
    kAESleep = 'slep',
    kAESmallCaps = 'smcp',
    kAESpecialClassProperties = 'c@#!',
    kAEStrikethrough = 'strk',
    kAESubscript = 'sbsc',
    kAESuperscript = 'spsc',
    kAETableSuite = 'tbls',
    kAETextSuite = 'TEXT',
    kAETransactionTerminated = 'ttrm',
    kAEUnderline = 'undl',
    kAEUndo = 'undo',
    kAEWholeWordEquals = 'wweq',
    kAEYes = 'yes ',
    kAEZoom = 'zoom'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAELogOut = 'logo',
    kAEReallyLogOut = 'rlgo',
    kAEShowRestartDialog = 'rrst',
    kAEShowShutdownDialog = 'rsdn'
};
#else

enum {
    kAELogOut = 'logo',
    kAEReallyLogOut = 'rlgo',
    kAEShowRestartDialog = 'rrst',
    kAEShowShutdownDialog = 'rsdn'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEMouseClass = 'mous',
    kAEDown = 'down',
    kAEUp = 'up  ',
    kAEMoved = 'move',
    kAEStoppedMoving = 'stop',
    kAEWindowClass = 'wind',
    kAEUpdate = 'updt',
    kAEActivate = 'actv',
    kAEDeactivate = 'dact',
    kAECommandClass = 'cmnd',
    kAEKeyClass = 'keyc',
    kAERawKey = 'rkey',
    kAEVirtualKey = 'keyc',
    kAENavigationKey = 'nave',
    kAEAutoDown = 'auto',
    kAEApplicationClass = 'appl',
    kAESuspend = 'susp',
    kAEResume = 'rsme',
    kAEDiskEvent = 'disk',
    kAENullEvent = 'null',
    kAEWakeUpEvent = 'wake',
    kAEScrapEvent = 'scrp',
    kAEHighLevel = 'high'
};
#else

enum {
    kAEMouseClass = 'mous',
    kAEDown = 'down',
    kAEUp = 'up  ',
    kAEMoved = 'move',
    kAEStoppedMoving = 'stop',
    kAEWindowClass = 'wind',
    kAEUpdate = 'updt',
    kAEActivate = 'actv',
    kAEDeactivate = 'dact',
    kAECommandClass = 'cmnd',
    kAEKeyClass = 'keyc',
    kAERawKey = 'rkey',
    kAEVirtualKey = 'keyc',
    kAENavigationKey = 'nave',
    kAEAutoDown = 'auto',
    kAEApplicationClass = 'appl',
    kAESuspend = 'susp',
    kAEResume = 'rsme',
    kAEDiskEvent = 'disk',
    kAENullEvent = 'null',
    kAEWakeUpEvent = 'wake',
    kAEScrapEvent = 'scrp',
    kAEHighLevel = 'high'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEAngle = 'kang',
    keyAEArcAngle = 'parc'
};
#else

enum {
    keyAEAngle = 'kang',
    keyAEArcAngle = 'parc'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEBaseAddr = 'badd',
    keyAEBestType = 'pbst',
    keyAEBgndColor = 'kbcl',
    keyAEBgndPattern = 'kbpt',
    keyAEBounds = 'pbnd',
    keyAECellList = 'kclt',
    keyAEClassID = 'clID',
    keyAEColor = 'colr',
    keyAEColorTable = 'cltb',
    keyAECurveHeight = 'kchd',
    keyAECurveWidth = 'kcwd',
    keyAEDashStyle = 'pdst',
    keyAEData = 'data',
    keyAEDefaultType = 'deft',
    keyAEDefinitionRect = 'pdrt',
    keyAEDescType = 'dstp',
    keyAEDestination = 'dest',
    keyAEDoAntiAlias = 'anta',
    keyAEDoDithered = 'gdit',
    keyAEDoRotate = 'kdrt'
};
#else

enum {
    keyAEBaseAddr = 'badd',
    keyAEBestType = 'pbst',
    keyAEBgndColor = 'kbcl',
    keyAEBgndPattern = 'kbpt',
    keyAEBounds = 'pbnd',
    keyAECellList = 'kclt',
    keyAEClassID = 'clID',
    keyAEColor = 'colr',
    keyAEColorTable = 'cltb',
    keyAECurveHeight = 'kchd',
    keyAECurveWidth = 'kcwd',
    keyAEDashStyle = 'pdst',
    keyAEData = 'data',
    keyAEDefaultType = 'deft',
    keyAEDefinitionRect = 'pdrt',
    keyAEDescType = 'dstp',
    keyAEDestination = 'dest',
    keyAEDoAntiAlias = 'anta',
    keyAEDoDithered = 'gdit',
    keyAEDoRotate = 'kdrt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEDoScale = 'ksca',
    keyAEDoTranslate = 'ktra',
    keyAEEditionFileLoc = 'eloc',
    keyAEElements = 'elms',
    keyAEEndPoint = 'pend',
    keyAEEventClass = 'evcl',
    keyAEEventID = 'evti',
    keyAEFile = 'kfil',
    keyAEFileType = 'fltp',
    keyAEFillColor = 'flcl',
    keyAEFillPattern = 'flpt',
    keyAEFlipHorizontal = 'kfho',
    keyAEFlipVertical = 'kfvt',
    keyAEFont = 'font',
    keyAEFormula = 'pfor',
    keyAEGraphicObjects = 'gobs',
    keyAEID = 'ID  ',
    keyAEImageQuality = 'gqua',
    keyAEInsertHere = 'insh',
    keyAEKeyForms = 'keyf'
};
#else

enum {
    keyAEDoScale = 'ksca',
    keyAEDoTranslate = 'ktra',
    keyAEEditionFileLoc = 'eloc',
    keyAEElements = 'elms',
    keyAEEndPoint = 'pend',
    keyAEEventClass = 'evcl',
    keyAEEventID = 'evti',
    keyAEFile = 'kfil',
    keyAEFileType = 'fltp',
    keyAEFillColor = 'flcl',
    keyAEFillPattern = 'flpt',
    keyAEFlipHorizontal = 'kfho',
    keyAEFlipVertical = 'kfvt',
    keyAEFont = 'font',
    keyAEFormula = 'pfor',
    keyAEGraphicObjects = 'gobs',
    keyAEID = 'ID  ',
    keyAEImageQuality = 'gqua',
    keyAEInsertHere = 'insh',
    keyAEKeyForms = 'keyf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEKeyword = 'kywd',
    keyAELevel = 'levl',
    keyAELineArrow = 'arro',
    keyAEName = 'pnam',
    keyAENewElementLoc = 'pnel',
    keyAEObject = 'kobj',
    keyAEObjectClass = 'kocl',
    keyAEOffStyles = 'ofst',
    keyAEOnStyles = 'onst',
    keyAEParameters = 'prms',
    keyAEParamFlags = 'pmfg',
    keyAEPenColor = 'ppcl',
    keyAEPenPattern = 'pppa',
    keyAEPenWidth = 'ppwd',
    keyAEPixelDepth = 'pdpt',
    keyAEPixMapMinus = 'kpmm',
    keyAEPMTable = 'kpmt',
    keyAEPointList = 'ptlt',
    keyAEPointSize = 'ptsz',
    keyAEPosition = 'kpos'
};
#else

enum {
    keyAEKeyword = 'kywd',
    keyAELevel = 'levl',
    keyAELineArrow = 'arro',
    keyAEName = 'pnam',
    keyAENewElementLoc = 'pnel',
    keyAEObject = 'kobj',
    keyAEObjectClass = 'kocl',
    keyAEOffStyles = 'ofst',
    keyAEOnStyles = 'onst',
    keyAEParameters = 'prms',
    keyAEParamFlags = 'pmfg',
    keyAEPenColor = 'ppcl',
    keyAEPenPattern = 'pppa',
    keyAEPenWidth = 'ppwd',
    keyAEPixelDepth = 'pdpt',
    keyAEPixMapMinus = 'kpmm',
    keyAEPMTable = 'kpmt',
    keyAEPointList = 'ptlt',
    keyAEPointSize = 'ptsz',
    keyAEPosition = 'kpos'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEPropData = 'prdt',
    keyAEProperties = 'qpro',
    keyAEProperty = 'kprp',
    keyAEPropFlags = 'prfg',
    keyAEPropID = 'prop',
    keyAEProtection = 'ppro',
    keyAERenderAs = 'kren',
    keyAERequestedType = 'rtyp',
    keyAEResult = '----',
    keyAEResultInfo = 'rsin',
    keyAERotation = 'prot',
    keyAERotPoint = 'krtp',
    keyAERowList = 'krls',
    keyAESaveOptions = 'savo',
    keyAEScale = 'pscl',
    keyAEScriptTag = 'psct',
    keyAESearchText = 'stxt',
    keyAEShowWhere = 'show',
    keyAEStartAngle = 'pang',
    keyAEStartPoint = 'pstp',
    keyAEStyles = 'ksty'
};
#else

enum {
    keyAEPropData = 'prdt',
    keyAEProperties = 'qpro',
    keyAEProperty = 'kprp',
    keyAEPropFlags = 'prfg',
    keyAEPropID = 'prop',
    keyAEProtection = 'ppro',
    keyAERenderAs = 'kren',
    keyAERequestedType = 'rtyp',
    keyAEResult = '----',
    keyAEResultInfo = 'rsin',
    keyAERotation = 'prot',
    keyAERotPoint = 'krtp',
    keyAERowList = 'krls',
    keyAESaveOptions = 'savo',
    keyAEScale = 'pscl',
    keyAEScriptTag = 'psct',
    keyAESearchText = 'stxt',
    keyAEShowWhere = 'show',
    keyAEStartAngle = 'pang',
    keyAEStartPoint = 'pstp',
    keyAEStyles = 'ksty'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAESuiteID = 'suit',
    keyAEText = 'ktxt',
    keyAETextColor = 'ptxc',
    keyAETextFont = 'ptxf',
    keyAETextPointSize = 'ptps',
    keyAETextStyles = 'txst',
    keyAETextLineHeight = 'ktlh',
    keyAETextLineAscent = 'ktas',
    keyAETheText = 'thtx',
    keyAETransferMode = 'pptm',
    keyAETranslation = 'ptrs',
    keyAETryAsStructGraf = 'toog',
    keyAEUniformStyles = 'ustl',
    keyAEUpdateOn = 'pupd',
    keyAEUserTerm = 'utrm',
    keyAEWindow = 'wndw',
    keyAEWritingCode = 'wrcd'
};
#else

enum {
    keyAESuiteID = 'suit',
    keyAEText = 'ktxt',
    keyAETextColor = 'ptxc',
    keyAETextFont = 'ptxf',
    keyAETextPointSize = 'ptps',
    keyAETextStyles = 'txst',
    keyAETextLineHeight = 'ktlh',
    keyAETextLineAscent = 'ktas',
    keyAETheText = 'thtx',
    keyAETransferMode = 'pptm',
    keyAETranslation = 'ptrs',
    keyAETryAsStructGraf = 'toog',
    keyAEUniformStyles = 'ustl',
    keyAEUpdateOn = 'pupd',
    keyAEUserTerm = 'utrm',
    keyAEWindow = 'wndw',
    keyAEWritingCode = 'wrcd'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyMiscellaneous = 'fmsc',
    keySelection = 'fsel',
    keyWindow = 'kwnd',
    keyWhen = 'when',
    keyWhere = 'wher',
    keyModifiers = 'mods',
    keyKey = 'key ',
    keyKeyCode = 'code',
    keyKeyboard = 'keyb',
    keyDriveNumber = 'drv#',
    keyErrorCode = 'err#',
    keyHighLevelClass = 'hcls',
    keyHighLevelID = 'hid '
};
#else

enum {
    keyMiscellaneous = 'fmsc',
    keySelection = 'fsel',
    keyWindow = 'kwnd',
    keyWhen = 'when',
    keyWhere = 'wher',
    keyModifiers = 'mods',
    keyKey = 'key ',
    keyKeyCode = 'code',
    keyKeyboard = 'keyb',
    keyDriveNumber = 'drv#',
    keyErrorCode = 'err#',
    keyHighLevelClass = 'hcls',
    keyHighLevelID = 'hid '
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    pArcAngle = 'parc',
    pBackgroundColor = 'pbcl',
    pBackgroundPattern = 'pbpt',
    pBestType = 'pbst',
    pBounds = 'pbnd',
    pClass = 'pcls',
    pClipboard = 'pcli',
    pColor = 'colr',
    pColorTable = 'cltb',
    pContents = 'pcnt',
    pCornerCurveHeight = 'pchd',
    pCornerCurveWidth = 'pcwd',
    pDashStyle = 'pdst',
    pDefaultType = 'deft',
    pDefinitionRect = 'pdrt',
    pEnabled = 'enbl',
    pEndPoint = 'pend',
    pFillColor = 'flcl',
    pFillPattern = 'flpt',
    pFont = 'font'
};
#else

enum {
    pArcAngle = 'parc',
    pBackgroundColor = 'pbcl',
    pBackgroundPattern = 'pbpt',
    pBestType = 'pbst',
    pBounds = 'pbnd',
    pClass = 'pcls',
    pClipboard = 'pcli',
    pColor = 'colr',
    pColorTable = 'cltb',
    pContents = 'pcnt',
    pCornerCurveHeight = 'pchd',
    pCornerCurveWidth = 'pcwd',
    pDashStyle = 'pdst',
    pDefaultType = 'deft',
    pDefinitionRect = 'pdrt',
    pEnabled = 'enbl',
    pEndPoint = 'pend',
    pFillColor = 'flcl',
    pFillPattern = 'flpt',
    pFont = 'font'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    pFormula = 'pfor',
    pGraphicObjects = 'gobs',
    pHasCloseBox = 'hclb',
    pHasTitleBar = 'ptit',
    pID = 'ID  ',
    pIndex = 'pidx',
    pInsertionLoc = 'pins',
    pIsFloating = 'isfl',
    pIsFrontProcess = 'pisf',
    pIsModal = 'pmod',
    pIsModified = 'imod',
    pIsResizable = 'prsz',
    pIsStationeryPad = 'pspd',
    pIsZoomable = 'iszm',
    pIsZoomed = 'pzum',
    pItemNumber = 'itmn',
    pJustification = 'pjst',
    pLineArrow = 'arro',
    pMenuID = 'mnid',
    pName = 'pnam'
};
#else

enum {
    pFormula = 'pfor',
    pGraphicObjects = 'gobs',
    pHasCloseBox = 'hclb',
    pHasTitleBar = 'ptit',
    pID = 'ID  ',
    pIndex = 'pidx',
    pInsertionLoc = 'pins',
    pIsFloating = 'isfl',
    pIsFrontProcess = 'pisf',
    pIsModal = 'pmod',
    pIsModified = 'imod',
    pIsResizable = 'prsz',
    pIsStationeryPad = 'pspd',
    pIsZoomable = 'iszm',
    pIsZoomed = 'pzum',
    pItemNumber = 'itmn',
    pJustification = 'pjst',
    pLineArrow = 'arro',
    pMenuID = 'mnid',
    pName = 'pnam'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    pNewElementLoc = 'pnel',
    pPenColor = 'ppcl',
    pPenPattern = 'pppa',
    pPenWidth = 'ppwd',
    pPixelDepth = 'pdpt',
    pPointList = 'ptlt',
    pPointSize = 'ptsz',
    pProtection = 'ppro',
    pRotation = 'prot',
    pScale = 'pscl',
    pScript = 'scpt',
    pScriptTag = 'psct',
    pSelected = 'selc',
    pSelection = 'sele',
    pStartAngle = 'pang',
    pStartPoint = 'pstp',
    pTextColor = 'ptxc',
    pTextFont = 'ptxf',
    pTextItemDelimiters = 'txdl',
    pTextPointSize = 'ptps'
};
#else

enum {
    pNewElementLoc = 'pnel',
    pPenColor = 'ppcl',
    pPenPattern = 'pppa',
    pPenWidth = 'ppwd',
    pPixelDepth = 'pdpt',
    pPointList = 'ptlt',
    pPointSize = 'ptsz',
    pProtection = 'ppro',
    pRotation = 'prot',
    pScale = 'pscl',
    pScript = 'scpt',
    pScriptTag = 'psct',
    pSelected = 'selc',
    pSelection = 'sele',
    pStartAngle = 'pang',
    pStartPoint = 'pstp',
    pTextColor = 'ptxc',
    pTextFont = 'ptxf',
    pTextItemDelimiters = 'txdl',
    pTextPointSize = 'ptps'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    pTextStyles = 'txst',
    pTransferMode = 'pptm',
    pTranslation = 'ptrs',
    pUniformStyles = 'ustl',
    pUpdateOn = 'pupd',
    pUserSelection = 'pusl',
    pVersion = 'vers',
    pVisible = 'pvis'
};
#else

enum {
    pTextStyles = 'txst',
    pTransferMode = 'pptm',
    pTranslation = 'ptrs',
    pUniformStyles = 'ustl',
    pUpdateOn = 'pupd',
    pUserSelection = 'pusl',
    pVersion = 'vers',
    pVisible = 'pvis'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeAEText = 'tTXT',
    typeArc = 'carc',
    typeBest = 'best',
    typeCell = 'ccel',
    typeClassInfo = 'gcli',
    typeColorTable = 'clrt',
    typeColumn = 'ccol',
    typeDashStyle = 'tdas',
    typeData = 'tdta',
    typeDrawingArea = 'cdrw',
    typeElemInfo = 'elin',
    typeEnumeration = 'enum',
    typeEPS = 'EPS ',
    typeEventInfo = 'evin'
};
#else

enum {
    typeAEText = 'tTXT',
    typeArc = 'carc',
    typeBest = 'best',
    typeCell = 'ccel',
    typeClassInfo = 'gcli',
    typeColorTable = 'clrt',
    typeColumn = 'ccol',
    typeDashStyle = 'tdas',
    typeData = 'tdta',
    typeDrawingArea = 'cdrw',
    typeElemInfo = 'elin',
    typeEnumeration = 'enum',
    typeEPS = 'EPS ',
    typeEventInfo = 'evin'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeFinderWindow = 'fwin',
    typeFixedPoint = 'fpnt',
    typeFixedRectangle = 'frct',
    typeGraphicLine = 'glin',
    typeGraphicText = 'cgtx',
    typeGroupedGraphic = 'cpic',
    typeInsertionLoc = 'insl',
    typeIntlText = 'itxt',
    typeIntlWritingCode = 'intl',
    typeLongDateTime = 'ldt ',
    typeCFAbsoluteTime = 'cfat',
    typeISO8601DateTime = 'isot',
    typeLongFixed = 'lfxd',
    typeLongFixedPoint = 'lfpt',
    typeLongFixedRectangle = 'lfrc',
    typeLongPoint = 'lpnt',
    typeLongRectangle = 'lrct',
    typeMachineLoc = 'mLoc',
    typeOval = 'covl',
    typeParamInfo = 'pmin',
    typePict = 'PICT'
};
#else

enum {
    typeFinderWindow = 'fwin',
    typeFixedPoint = 'fpnt',
    typeFixedRectangle = 'frct',
    typeGraphicLine = 'glin',
    typeGraphicText = 'cgtx',
    typeGroupedGraphic = 'cpic',
    typeInsertionLoc = 'insl',
    typeIntlText = 'itxt',
    typeIntlWritingCode = 'intl',
    typeLongDateTime = 'ldt ',
    typeCFAbsoluteTime = 'cfat',
    typeISO8601DateTime = 'isot',
    typeLongFixed = 'lfxd',
    typeLongFixedPoint = 'lfpt',
    typeLongFixedRectangle = 'lfrc',
    typeLongPoint = 'lpnt',
    typeLongRectangle = 'lrct',
    typeMachineLoc = 'mLoc',
    typeOval = 'covl',
    typeParamInfo = 'pmin',
    typePict = 'PICT'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typePixelMap = 'cpix',
    typePixMapMinus = 'tpmm',
    typePolygon = 'cpgn',
    typePropInfo = 'pinf',
    typePtr = 'ptr ',
    typeQDPoint = 'QDpt',
    typeQDRegion = 'Qrgn',
    typeRectangle = 'crec',
    typeRGB16 = 'tr16',
    typeRGB96 = 'tr96',
    typeRGBColor = 'cRGB',
    typeRotation = 'trot',
    typeRoundedRectangle = 'crrc',
    typeRow = 'crow',
    typeScrapStyles = 'styl',
    typeScript = 'scpt',
    typeStyledText = 'STXT',
    typeSuiteInfo = 'suin',
    typeTable = 'ctbl',
    typeTextStyles = 'tsty'
};
#else

enum {
    typePixelMap = 'cpix',
    typePixMapMinus = 'tpmm',
    typePolygon = 'cpgn',
    typePropInfo = 'pinf',
    typePtr = 'ptr ',
    typeQDPoint = 'QDpt',
    typeQDRegion = 'Qrgn',
    typeRectangle = 'crec',
    typeRGB16 = 'tr16',
    typeRGB96 = 'tr96',
    typeRGBColor = 'cRGB',
    typeRotation = 'trot',
    typeRoundedRectangle = 'crrc',
    typeRow = 'crow',
    typeScrapStyles = 'styl',
    typeScript = 'scpt',
    typeStyledText = 'STXT',
    typeSuiteInfo = 'suin',
    typeTable = 'ctbl',
    typeTextStyles = 'tsty'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeTIFF = 'TIFF',
    typeJPEG = 'JPEG',
    typeGIF = 'GIFf',
    typeVersion = 'vers'
};
#else

enum {
    typeTIFF = 'TIFF',
    typeJPEG = 'JPEG',
    typeGIF = 'GIFf',
    typeVersion = 'vers'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEMenuClass = 'menu',
    kAEMenuSelect = 'mhit',
    kAEMouseDown = 'mdwn',
    kAEMouseDownInBack = 'mdbk',
    kAEKeyDown = 'kdwn',
    kAEResized = 'rsiz',
    kAEPromise = 'prom'
};
#else

enum {
    kAEMenuClass = 'menu',
    kAEMenuSelect = 'mhit',
    kAEMouseDown = 'mdwn',
    kAEMouseDownInBack = 'mdbk',
    kAEKeyDown = 'kdwn',
    kAEResized = 'rsiz',
    kAEPromise = 'prom'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyMenuID = 'mid ',
    keyMenuItem = 'mitm',
    keyCloseAllWindows = 'caw ',
    keyOriginalBounds = 'obnd',
    keyNewBounds = 'nbnd',
    keyLocalWhere = 'lwhr'
};
#else

enum {
    keyMenuID = 'mid ',
    keyMenuItem = 'mitm',
    keyCloseAllWindows = 'caw ',
    keyOriginalBounds = 'obnd',
    keyNewBounds = 'nbnd',
    keyLocalWhere = 'lwhr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeHIMenu = 'mobj',
    typeHIWindow = 'wobj'
};
#else

enum {
    typeHIMenu = 'mobj',
    typeHIWindow = 'wobj'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEQuitPreserveState = 'stat',
    kAEQuitReason = 0x7768793f
};
#else

enum {
    kAEQuitPreserveState = 'stat',
    kAEQuitReason = 0x7768793f
};
#endif

enum {
    kBySmallIcon = 0,
    kByIconView = 1,
    kByNameView = 2,
    kByDateView = 3,
    kBySizeView = 4,
    kByKindView = 5,
    kByCommentView = 6,
    kByLabelView = 7,
    kByVersionView = 8
};

enum {
    kAEInfo = 11,
    kAEMain = 0,
    kAESharing = 13
};

enum {
    kAEZoomIn = 7,
    kAEZoomOut = 8
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kTextServiceClass = 'tsvc',
    kUpdateActiveInputArea = 'updt',
    kShowHideInputWindow = 'shiw',
    kPos2Offset = 'p2st',
    kOffset2Pos = 'st2p',
    kUnicodeNotFromInputMethod = 'unim',
    kGetSelectedText = 'gtxt',
    keyAETSMDocumentRefcon = 'refc',
    keyAEServerInstance = 'srvi',
    keyAETheData = 'kdat',
    keyAEFixLength = 'fixl',
    keyAEUpdateRange = 'udng',
    keyAECurrentPoint = 'cpos',
    keyAEBufferSize = 'buff',
    keyAEMoveView = 'mvvw',
    keyAENextBody = 'nxbd',
    keyAETSMScriptTag = 'sclg',
    keyAETSMTextFont = 'ktxf',
    keyAETSMTextFMFont = 'ktxm',
    keyAETSMTextPointSize = 'ktps',
    keyAETSMEventRecord = 'tevt',
    keyAETSMEventRef = 'tevr',
    keyAETextServiceEncoding = 'tsen',
    keyAETextServiceMacEncoding = 'tmen',
    keyAETSMGlyphInfoArray = 'tgia',
    typeTextRange = 'txrn',
    typeComponentInstance = 'cmpi',
    typeOffsetArray = 'ofay',
    typeTextRangeArray = 'tray',
    typeLowLevelEventRecord = 'evtr',
    typeGlyphInfoArray = 'glia',
    typeEventRef = 'evrf',
    typeText = typeChar
};
#else

enum {
    kTextServiceClass = 'tsvc',
    kUpdateActiveInputArea = 'updt',
    kShowHideInputWindow = 'shiw',
    kPos2Offset = 'p2st',
    kOffset2Pos = 'st2p',
    kUnicodeNotFromInputMethod = 'unim',
    kGetSelectedText = 'gtxt',
    keyAETSMDocumentRefcon = 'refc',
    keyAEServerInstance = 'srvi',
    keyAETheData = 'kdat',
    keyAEFixLength = 'fixl',
    keyAEUpdateRange = 'udng',
    keyAECurrentPoint = 'cpos',
    keyAEBufferSize = 'buff',
    keyAEMoveView = 'mvvw',
    keyAENextBody = 'nxbd',
    keyAETSMScriptTag = 'sclg',
    keyAETSMTextFont = 'ktxf',
    keyAETSMTextFMFont = 'ktxm',
    keyAETSMTextPointSize = 'ktps',
    keyAETSMEventRecord = 'tevt',
    keyAETSMEventRef = 'tevr',
    keyAETextServiceEncoding = 'tsen',
    keyAETextServiceMacEncoding = 'tmen',
    keyAETSMGlyphInfoArray = 'tgia',
    typeTextRange = 'txrn',
    typeComponentInstance = 'cmpi',
    typeOffsetArray = 'ofay',
    typeTextRangeArray = 'tray',
    typeLowLevelEventRecord = 'evtr',
    typeGlyphInfoArray = 'glia',
    typeEventRef = 'evrf',
    typeText = typeChar
};
#endif

enum {
    kTSMOutsideOfBody = 1,
    kTSMInsideOfBody = 2,
    kTSMInsideOfActiveInputArea = 3
};

enum {
    kNextBody = 1,
    kPreviousBody = 2
};

#pragma pack(push, 2)
struct TextRange {
    SInt32 fStart;
    SInt32 fEnd;
    SInt16 fHiliteStyle;
};
#pragma pack(pop)
typedef struct TextRange TextRange;
typedef TextRange *TextRangePtr;
typedef TextRangePtr *TextRangeHandle;

#pragma pack(push, 2)
struct TextRangeArray {
    SInt16 fNumOfRanges;
    TextRange fRange[1];
};
#pragma pack(pop)
typedef struct TextRangeArray TextRangeArray;
typedef TextRangeArray *TextRangeArrayPtr;
typedef TextRangeArrayPtr *TextRangeArrayHandle;

#pragma pack(push, 2)
struct OffsetArray {
    SInt16 fNumOfOffsets;
    SInt32 fOffset[1];
};
#pragma pack(pop)
typedef struct OffsetArray OffsetArray;
typedef OffsetArray *OffsetArrayPtr;
typedef OffsetArrayPtr *OffsetArrayHandle;

struct WritingCode {
    ScriptCode theScriptCode;
    LangCode theLangCode;
};
typedef struct WritingCode WritingCode;

struct IntlText {
    ScriptCode theScriptCode;
    LangCode theLangCode;
    char theText[1];
};
typedef struct IntlText IntlText;

enum {
    kTSMHiliteCaretPosition = 1,
    kTSMHiliteRawText = 2,
    kTSMHiliteSelectedRawText = 3,
    kTSMHiliteConvertedText = 4,
    kTSMHiliteSelectedConvertedText = 5,
    kTSMHiliteBlockFillText = 6,
    kTSMHiliteOutlineText = 7,
    kTSMHiliteSelectedText = 8,
    kTSMHiliteNoHilite = 9
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAEHiliteRange = 'hrng',
    keyAEPinRange = 'pnrg',
    keyAEClauseOffsets = 'clau',
    keyAEOffset = 'ofst',
    keyAEPoint = 'gpos',
    keyAELeftSide = 'klef',
    keyAERegionClass = 'rgnc',
    keyAEDragging = 'bool'
};
#else

enum {
    keyAEHiliteRange = 'hrng',
    keyAEPinRange = 'pnrg',
    keyAEClauseOffsets = 'clau',
    keyAEOffset = 'ofst',
    keyAEPoint = 'gpos',
    keyAELeftSide = 'klef',
    keyAERegionClass = 'rgnc',
    keyAEDragging = 'bool'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeMeters = 'metr',
    typeInches = 'inch',
    typeFeet = 'feet',
    typeYards = 'yard',
    typeMiles = 'mile',
    typeKilometers = 'kmtr',
    typeCentimeters = 'cmtr',
    typeSquareMeters = 'sqrm',
    typeSquareFeet = 'sqft',
    typeSquareYards = 'sqyd',
    typeSquareMiles = 'sqmi',
    typeSquareKilometers = 'sqkm',
    typeLiters = 'litr',
    typeQuarts = 'qrts',
    typeGallons = 'galn',
    typeCubicMeters = 'cmet',
    typeCubicFeet = 'cfet',
    typeCubicInches = 'cuin',
    typeCubicCentimeter = 'ccmt',
    typeCubicYards = 'cyrd',
    typeKilograms = 'kgrm',
    typeGrams = 'gram',
    typeOunces = 'ozs ',
    typePounds = 'lbs ',
    typeDegreesC = 'degc',
    typeDegreesF = 'degf',
    typeDegreesK = 'degk'
};
#else

enum {
    typeMeters = 'metr',
    typeInches = 'inch',
    typeFeet = 'feet',
    typeYards = 'yard',
    typeMiles = 'mile',
    typeKilometers = 'kmtr',
    typeCentimeters = 'cmtr',
    typeSquareMeters = 'sqrm',
    typeSquareFeet = 'sqft',
    typeSquareYards = 'sqyd',
    typeSquareMiles = 'sqmi',
    typeSquareKilometers = 'sqkm',
    typeLiters = 'litr',
    typeQuarts = 'qrts',
    typeGallons = 'galn',
    typeCubicMeters = 'cmet',
    typeCubicFeet = 'cfet',
    typeCubicInches = 'cuin',
    typeCubicCentimeter = 'ccmt',
    typeCubicYards = 'cyrd',
    typeKilograms = 'kgrm',
    typeGrams = 'gram',
    typeOunces = 'ozs ',
    typePounds = 'lbs ',
    typeDegreesC = 'degc',
    typeDegreesF = 'degf',
    typeDegreesK = 'degk'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kFAServerApp = 'ssrv',
    kDoFolderActionEvent = 'fola',
    kFolderActionCode = 'actn',
    kFolderOpenedEvent = 'fopn',
    kFolderClosedEvent = 'fclo',
    kFolderWindowMovedEvent = 'fsiz',
    kFolderItemsAddedEvent = 'fget',
    kFolderItemsRemovedEvent = 'flos',
    kItemList = 'flst',
    kNewSizeParameter = 'fnsz',
    kFASuiteCode = 'faco',
    kFAAttachCommand = 'atfa',
    kFARemoveCommand = 'rmfa',
    kFAEditCommand = 'edfa',
    kFAFileParam = 'faal',
    kFAIndexParam = 'indx'
};
#else

enum {
    kFAServerApp = 'ssrv',
    kDoFolderActionEvent = 'fola',
    kFolderActionCode = 'actn',
    kFolderOpenedEvent = 'fopn',
    kFolderClosedEvent = 'fclo',
    kFolderWindowMovedEvent = 'fsiz',
    kFolderItemsAddedEvent = 'fget',
    kFolderItemsRemovedEvent = 'flos',
    kItemList = 'flst',
    kNewSizeParameter = 'fnsz',
    kFASuiteCode = 'faco',
    kFAAttachCommand = 'atfa',
    kFARemoveCommand = 'rmfa',
    kFAEditCommand = 'edfa',
    kFAFileParam = 'faal',
    kFAIndexParam = 'indx'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEInternetSuite = 'gurl',
    kAEISWebStarSuite = 1465341885
};
#else

enum {
    kAEInternetSuite = 'gurl',
    kAEISWebStarSuite = 1465341885
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEISGetURL = 'gurl',
    KAEISHandleCGI = 'sdoc'
};
#else

enum {
    kAEISGetURL = 'gurl',
    KAEISHandleCGI = 'sdoc'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cURL = 'url ',
    cInternetAddress = 'IPAD',
    cHTML = 'html',
    cFTPItem = 'ftp '
};
#else

enum {
    cURL = 'url ',
    cInternetAddress = 'IPAD',
    cHTML = 'html',
    cFTPItem = 'ftp '
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEISHTTPSearchArgs = 'kfor',
    kAEISPostArgs = 'post',
    kAEISMethod = 'meth',
    kAEISClientAddress = 'addr',
    kAEISUserName = 'user',
    kAEISPassword = 'pass',
    kAEISFromUser = 'frmu',
    kAEISServerName = 'svnm',
    kAEISServerPort = 'svpt',
    kAEISScriptName = 'scnm',
    kAEISContentType = 'ctyp',
    kAEISReferrer = 'refr',
    kAEISUserAgent = 'Agnt',
    kAEISAction = 'Kact',
    kAEISActionPath = 'Kapt',
    kAEISClientIP = 'Kcip',
    kAEISFullRequest = 'Kfrq'
};
#else

enum {
    kAEISHTTPSearchArgs = 'kfor',
    kAEISPostArgs = 'post',
    kAEISMethod = 'meth',
    kAEISClientAddress = 'addr',
    kAEISUserName = 'user',
    kAEISPassword = 'pass',
    kAEISFromUser = 'frmu',
    kAEISServerName = 'svnm',
    kAEISServerPort = 'svpt',
    kAEISScriptName = 'scnm',
    kAEISContentType = 'ctyp',
    kAEISReferrer = 'refr',
    kAEISUserAgent = 'Agnt',
    kAEISAction = 'Kact',
    kAEISActionPath = 'Kapt',
    kAEISClientIP = 'Kcip',
    kAEISFullRequest = 'Kfrq'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    pScheme = 'pusc',
    pHost = 'HOST',
    pPath = 'FTPc',
    pUserName = 'RAun',
    pUserPassword = 'RApw',
    pDNSForm = 'pDNS',
    pURL = 'pURL',
    pTextEncoding = 'ptxe',
    pFTPKind = 'kind'
};
#else

enum {
    pScheme = 'pusc',
    pHost = 'HOST',
    pPath = 'FTPc',
    pUserName = 'RAun',
    pUserPassword = 'RApw',
    pDNSForm = 'pDNS',
    pURL = 'pURL',
    pTextEncoding = 'ptxe',
    pFTPKind = 'kind'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    eScheme = 'esch',
    eurlHTTP = 'http',
    eurlHTTPS = 'htps',
    eurlFTP = 'ftp ',
    eurlMail = 'mail',
    eurlFile = 'file',
    eurlGopher = 'gphr',
    eurlTelnet = 'tlnt',
    eurlNews = 'news',
    eurlSNews = 'snws',
    eurlNNTP = 'nntp',
    eurlMessage = 'mess',
    eurlMailbox = 'mbox',
    eurlMulti = 'mult',
    eurlLaunch = 'laun',
    eurlAFP = 'afp ',
    eurlAT = 'at  ',
    eurlEPPC = 'eppc',
    eurlRTSP = 'rtsp',
    eurlIMAP = 'imap',
    eurlNFS = 'unfs',
    eurlPOP = 'upop',
    eurlLDAP = 'uldp',
    eurlUnknown = 0x75726c3f
};
#else

enum {
    eScheme = 'esch',
    eurlHTTP = 'http',
    eurlHTTPS = 'htps',
    eurlFTP = 'ftp ',
    eurlMail = 'mail',
    eurlFile = 'file',
    eurlGopher = 'gphr',
    eurlTelnet = 'tlnt',
    eurlNews = 'news',
    eurlSNews = 'snws',
    eurlNNTP = 'nntp',
    eurlMessage = 'mess',
    eurlMailbox = 'mbox',
    eurlMulti = 'mult',
    eurlLaunch = 'laun',
    eurlAFP = 'afp ',
    eurlAT = 'at  ',
    eurlEPPC = 'eppc',
    eurlRTSP = 'rtsp',
    eurlIMAP = 'imap',
    eurlNFS = 'unfs',
    eurlPOP = 'upop',
    eurlLDAP = 'uldp',
    eurlUnknown = 0x75726c3f
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kConnSuite = 'macc',
    cDevSpec = 'cdev',
    cAddressSpec = 'cadr',
    cADBAddress = 'cadb',
    cAppleTalkAddress = 'cat ',
    cBusAddress = 'cbus',
    cEthernetAddress = 'cen ',
    cFireWireAddress = 'cfw ',
    cIPAddress = 'cip ',
    cLocalTalkAddress = 'clt ',
    cSCSIAddress = 'cscs',
    cTokenRingAddress = 'ctok',
    cUSBAddress = 'cusb',
    pDeviceType = 'pdvt',
    pDeviceAddress = 'pdva',
    pConduit = 'pcon',
    pProtocol = 'pprt',
    pATMachine = 'patm',
    pATZone = 'patz',
    pATType = 'patt',
    pDottedDecimal = 'pipd',
    pDNS = 'pdns',
    pPort = 'ppor',
    pNetwork = 'pnet',
    pNode = 'pnod',
    pSocket = 'psoc',
    pSCSIBus = 'pscb',
    pSCSILUN = 'pslu',
    eDeviceType = 'edvt',
    eAddressSpec = 'eads',
    eConduit = 'econ',
    eProtocol = 'epro',
    eADB = 'eadb',
    eAnalogAudio = 'epau',
    eAppleTalk = 'epat',
    eAudioLineIn = 'ecai',
    eAudioLineOut = 'ecal',
    eAudioOut = 'ecao',
    eBus = 'ebus',
    eCDROM = 'ecd ',
    eCommSlot = 'eccm',
    eDigitalAudio = 'epda',
    eDisplay = 'edds',
    eDVD = 'edvd',
    eEthernet = 'ecen',
    eFireWire = 'ecfw',
    eFloppy = 'efd ',
    eHD = 'ehd ',
    eInfrared = 'ecir',
    eIP = 'epip',
    eIrDA = 'epir',
    eIRTalk = 'epit',
    eKeyboard = 'ekbd',
    eLCD = 'edlc',
    eLocalTalk = 'eclt',
    eMacIP = 'epmi',
    eMacVideo = 'epmv',
    eMicrophone = 'ecmi',
    eModemPort = 'ecmp',
    eModemPrinterPort = 'empp',
    eModem = 'edmm',
    eMonitorOut = 'ecmn',
    eMouse = 'emou',
    eNuBusCard = 'ednb',
    eNuBus = 'enub',
    ePCcard = 'ecpc',
    ePCIbus = 'ecpi',
    ePCIcard = 'edpi',
    ePDSslot = 'ecpd',
    ePDScard = 'epds',
    ePointingDevice = 'edpd',
    ePostScript = 'epps',
    ePPP = 'eppp',
    ePrinterPort = 'ecpp',
    ePrinter = 'edpr',
    eSvideo = 'epsv',
    eSCSI = 'ecsc',
    eSerial = 'epsr',
    eSpeakers = 'edsp',
    eStorageDevice = 'edst',
    eSVGA = 'epsg',
    eTokenRing = 'etok',
    eTrackball = 'etrk',
    eTrackpad = 'edtp',
    eUSB = 'ecus',
    eVideoIn = 'ecvi',
    eVideoMonitor = 'edvm',
    eVideoOut = 'ecvo'
};
#else

enum {
    kConnSuite = 'macc',
    cDevSpec = 'cdev',
    cAddressSpec = 'cadr',
    cADBAddress = 'cadb',
    cAppleTalkAddress = 'cat ',
    cBusAddress = 'cbus',
    cEthernetAddress = 'cen ',
    cFireWireAddress = 'cfw ',
    cIPAddress = 'cip ',
    cLocalTalkAddress = 'clt ',
    cSCSIAddress = 'cscs',
    cTokenRingAddress = 'ctok',
    cUSBAddress = 'cusb',
    pDeviceType = 'pdvt',
    pDeviceAddress = 'pdva',
    pConduit = 'pcon',
    pProtocol = 'pprt',
    pATMachine = 'patm',
    pATZone = 'patz',
    pATType = 'patt',
    pDottedDecimal = 'pipd',
    pDNS = 'pdns',
    pPort = 'ppor',
    pNetwork = 'pnet',
    pNode = 'pnod',
    pSocket = 'psoc',
    pSCSIBus = 'pscb',
    pSCSILUN = 'pslu',
    eDeviceType = 'edvt',
    eAddressSpec = 'eads',
    eConduit = 'econ',
    eProtocol = 'epro',
    eADB = 'eadb',
    eAnalogAudio = 'epau',
    eAppleTalk = 'epat',
    eAudioLineIn = 'ecai',
    eAudioLineOut = 'ecal',
    eAudioOut = 'ecao',
    eBus = 'ebus',
    eCDROM = 'ecd ',
    eCommSlot = 'eccm',
    eDigitalAudio = 'epda',
    eDisplay = 'edds',
    eDVD = 'edvd',
    eEthernet = 'ecen',
    eFireWire = 'ecfw',
    eFloppy = 'efd ',
    eHD = 'ehd ',
    eInfrared = 'ecir',
    eIP = 'epip',
    eIrDA = 'epir',
    eIRTalk = 'epit',
    eKeyboard = 'ekbd',
    eLCD = 'edlc',
    eLocalTalk = 'eclt',
    eMacIP = 'epmi',
    eMacVideo = 'epmv',
    eMicrophone = 'ecmi',
    eModemPort = 'ecmp',
    eModemPrinterPort = 'empp',
    eModem = 'edmm',
    eMonitorOut = 'ecmn',
    eMouse = 'emou',
    eNuBusCard = 'ednb',
    eNuBus = 'enub',
    ePCcard = 'ecpc',
    ePCIbus = 'ecpi',
    ePCIcard = 'edpi',
    ePDSslot = 'ecpd',
    ePDScard = 'epds',
    ePointingDevice = 'edpd',
    ePostScript = 'epps',
    ePPP = 'eppp',
    ePrinterPort = 'ecpp',
    ePrinter = 'edpr',
    eSvideo = 'epsv',
    eSCSI = 'ecsc',
    eSerial = 'epsr',
    eSpeakers = 'edsp',
    eStorageDevice = 'edst',
    eSVGA = 'epsg',
    eTokenRing = 'etok',
    eTrackball = 'etrk',
    eTrackpad = 'edtp',
    eUSB = 'ecus',
    eVideoIn = 'ecvi',
    eVideoMonitor = 'edvm',
    eVideoOut = 'ecvo'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    cKeystroke = 'kprs',
    pKeystrokeKey = 'kMsg',
    pModifiers = 'kMod',
    pKeyKind = 'kknd',
    eModifiers = 'eMds',
    eOptionDown = 'Kopt',
    eCommandDown = 'Kcmd',
    eControlDown = 'Kctl',
    eShiftDown = 'Ksft',
    eCapsLockDown = 'Kclk',
    eKeyKind = 'ekst',
    eEscapeKey = 1802712320,
    eDeleteKey = 1802711808,
    eTabKey = 1802711040,
    eReturnKey = 1802707968,
    eClearKey = 1802716928,
    eEnterKey = 1802718208,
    eUpArrowKey = 1802731008,
    eDownArrowKey = 1802730752,
    eLeftArrowKey = 1802730240,
    eRightArrowKey = 1802730496,
    eHelpKey = 1802727936,
    eHomeKey = 1802728192,
    ePageUpKey = 1802728448,
    ePageDownKey = 1802729728,
    eForwardDelKey = 1802728704,
    eEndKey = 1802729216,
    eF1Key = 1802729984,
    eF2Key = 1802729472,
    eF3Key = 1802724096,
    eF4Key = 1802728960,
    eF5Key = 1802723328,
    eF6Key = 1802723584,
    eF7Key = 1802723840,
    eF8Key = 1802724352,
    eF9Key = 1802724608,
    eF10Key = 1802726656,
    eF11Key = 1802725120,
    eF12Key = 1802727168,
    eF13Key = 1802725632,
    eF14Key = 1802726144,
    eF15Key = 1802727680
};
#else

enum {
    cKeystroke = 'kprs',
    pKeystrokeKey = 'kMsg',
    pModifiers = 'kMod',
    pKeyKind = 'kknd',
    eModifiers = 'eMds',
    eOptionDown = 'Kopt',
    eCommandDown = 'Kcmd',
    eControlDown = 'Kctl',
    eShiftDown = 'Ksft',
    eCapsLockDown = 'Kclk',
    eKeyKind = 'ekst',
    eEscapeKey = 1802712320,
    eDeleteKey = 1802711808,
    eTabKey = 1802711040,
    eReturnKey = 1802707968,
    eClearKey = 1802716928,
    eEnterKey = 1802718208,
    eUpArrowKey = 1802731008,
    eDownArrowKey = 1802730752,
    eLeftArrowKey = 1802730240,
    eRightArrowKey = 1802730496,
    eHelpKey = 1802727936,
    eHomeKey = 1802728192,
    ePageUpKey = 1802728448,
    ePageDownKey = 1802729728,
    eForwardDelKey = 1802728704,
    eEndKey = 1802729216,
    eF1Key = 1802729984,
    eF2Key = 1802729472,
    eF3Key = 1802724096,
    eF4Key = 1802728960,
    eF5Key = 1802723328,
    eF6Key = 1802723584,
    eF7Key = 1802723840,
    eF8Key = 1802724352,
    eF9Key = 1802724608,
    eF10Key = 1802726656,
    eF11Key = 1802725120,
    eF12Key = 1802727168,
    eF13Key = 1802725632,
    eF14Key = 1802726144,
    eF15Key = 1802727680
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyAELaunchedAsLogInItem = 'lgit',
    keyAELaunchedAsServiceItem = 'svit'
};
#else

enum {
    keyAELaunchedAsLogInItem = 'lgit',
    keyAELaunchedAsServiceItem = 'svit'
};
#endif

#ifdef __cplusplus
}
#endif
