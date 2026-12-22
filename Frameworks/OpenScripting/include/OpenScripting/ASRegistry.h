#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    keyAETarget = 'targ',
    keySubjectAttr = 'subj',
    keyASReturning = 'Krtn',
    kASAppleScriptSuite = 'ascr',
    kASScriptEditorSuite = 'ToyS',
    kASTypeNamesSuite = 'tpnm',
    typeAETE = 'aete',
    typeAEUT = 'aeut',
    kGetAETE = 'gdte',
    kGetAEUT = 'gdut',
    kUpdateAEUT = 'udut',
    kUpdateAETE = 'udte',
    kCleanUpAEUT = 'cdut',
    kASComment = 'cmnt',
    kASLaunchEvent = 'noop',
    keyScszResource = 'scsz',
    typeScszResource = 'scsz',
    kASSubroutineEvent = 'psbr',
    keyASSubroutineName = 'snam',
    kASPrepositionalSubroutine = 'psbr',
    keyASPositionalArgs = 'parg'
};

enum {
    keyAppHandledCoercion = 'idas'
};

enum {
    kASStartLogEvent = 'log1',
    kASStopLogEvent = 'log0',
    kASCommentEvent = 'cmnt'
};

enum {
    kASAdd = '+   ',
    kASSubtract = '-   ',
    kASMultiply = '*   ',
    kASDivide = '/   ',
    kASQuotient = 'div ',
    kASRemainder = 'mod ',
    kASPower = '^   ',
    kASEqual = kAEEquals,
    kASNotEqual = (int)2904563744U,
    kASGreaterThan = kAEGreaterThan,
    kASGreaterThanOrEqual = kAEGreaterThanEquals,
    kASLessThan = kAELessThan,
    kASLessThanOrEqual = kAELessThanEquals,
    kASComesBefore = 'cbfr',
    kASComesAfter = 'cafr',
    kASConcatenate = 'ccat',
    kASStartsWith = kAEBeginsWith,
    kASEndsWith = kAEEndsWith,
    kASContains = kAEContains
};

enum {
    kASAnd = kAEAND,
    kASOr = kAEOR,
    kASNot = kAENOT,
    kASNegate = 'neg ',
    keyASArg = 'arg '
};

enum {
    kASErrorEventCode = 'err ',
    kOSAErrorArgs = 'erra',
    keyAEErrorObject = 'erob',
    kASUseEventCode = 'use ',
    kASMinimumVersion = 'minv',
    kASImporting = 'impr',
    kASExcluding = 'impx',
    pLength = 'leng',
    pReverse = 'rvse',
    pRest = 'rest',
    pInherits = 'c@#^',
    pProperties = 'pALL',
    keyASUserRecordFields = 'usrf',
    typeUserRecordFields = typeAEList
};

enum {
    keyASPrepositionAt = 'at  ',
    keyASPrepositionIn = 'in  ',
    keyASPrepositionFrom = 'from',
    keyASPrepositionFor = 'for ',
    keyASPrepositionTo = 'to  ',
    keyASPrepositionThru = 'thru',
    keyASPrepositionThrough = 'thgh',
    keyASPrepositionBy = 'by  ',
    keyASPrepositionOn = 'on  ',
    keyASPrepositionInto = 'into',
    keyASPrepositionOnto = 'onto',
    keyASPrepositionBetween = 'btwn',
    keyASPrepositionAgainst = 'agst',
    keyASPrepositionOutOf = 'outo',
    keyASPrepositionInsteadOf = 'isto',
    keyASPrepositionAsideFrom = 'asdf',
    keyASPrepositionAround = 'arnd',
    keyASPrepositionBeside = 'bsid',
    keyASPrepositionBeneath = 'bnth',
    keyASPrepositionUnder = 'undr'
};

enum {
    keyASPrepositionOver = 'over',
    keyASPrepositionAbove = 'abve',
    keyASPrepositionBelow = 'belw',
    keyASPrepositionApartFrom = 'aprt',
    keyASPrepositionGiven = 'givn',
    keyASPrepositionWith = 'with',
    keyASPrepositionWithout = 'wout',
    keyASPrepositionAbout = 'abou',
    keyASPrepositionSince = 'snce',
    keyASPrepositionUntil = 'till'
};

enum {
    kDialectBundleResType = 'Dbdl',
    cConstant = typeEnumerated,
    cClassIdentifier = pClass,
    cObjectBeingExamined = typeObjectBeingExamined,
    cList = typeAEList,
    cSmallReal = typeIEEE32BitFloatingPoint,
    cReal = typeIEEE64BitFloatingPoint,
    cRecord = typeAERecord,
    cReference = cObjectSpecifier,
    cUndefined = 'undf',
    cMissingValue = 'msng',
    cSymbol = 'symb',
    cLinkedList = 'llst',
    cVector = 'vect',
    cEventIdentifier = 'evnt',
    cKeyIdentifier = 'kyid',
    cUserIdentifier = 'uid ',
    cPreposition = 'prep',
    cKeyForm = enumKeyForm,
    cScript = 'scpt',
    cHandler = 'hand',
    cProcedure = 'proc',
    cFramework = 'frmk',
    cDynamicLibrary = 'dylb',
    cScriptingAddition = 'osax'
};

enum {
    cHandleBreakpoint = 'brak'
};

enum {
    cClosure = 'clsr',
    cRawData = 'rdat',
    cStringClass = typeChar,
    cNumber = 'nmbr',
    cListElement = 'celm',
    cListOrRecord = 'lr  ',
    cListOrString = 'ls  ',
    cListRecordOrString = 'lrs ',
    cNumberOrString = 'ns  ',
    cNumberOrDateTime = 'nd  ',
    cNumberDateTimeOrString = 'nds ',
    cAliasOrString = 'sf  ',
    cSeconds = 'scnd',
    typeSound = 'snd ',
    enumBooleanValues = 'boov',
    kAETrue = typeTrue,
    kAEFalse = typeFalse,
    enumMiscValues = 'misc',
    kASCurrentApplication = 'cura',
    formUserPropertyID = 'usrp'
};

enum {
    cString = cStringClass
};

enum {
    pASIt = 'it  ',
    pASMe = 'me  ',
    pASResult = 'rslt',
    pASSpace = 'spac',
    pASReturn = 'ret ',
    pASTab = 'tab ',
    pASPi = 'pi  ',
    pASParent = 'pare',
    kASInitializeEventCode = 'init',
    pASPrintLength = 'prln',
    pASPrintDepth = 'prdp',
    pASTopLevelScript = 'ascr',
    pASRequiredImportItems = 'pimr'
};

enum {
    kAECase = 'case',
    kAEDiacritic = 'diac',
    kAEWhiteSpace = 'whit',
    kAEHyphens = 'hyph',
    kAEExpansion = 'expa',
    kAEPunctuation = 'punc',
    kAEZenkakuHankaku = 'zkhk',
    kAESmallKana = 'skna',
    kAEKataHiragana = 'hika',
    kASConsiderReplies = 'rmte',
    kASNumericStrings = 'nume',
    enumConsiderations = 'cons'
};

enum {
    kAECaseConsiderMask = 1,
    kAEDiacriticConsiderMask = 2,
    kAEWhiteSpaceConsiderMask = 4,
    kAEHyphensConsiderMask = 8,
    kAEExpansionConsiderMask = 16,
    kAEPunctuationConsiderMask = 32,
    kASConsiderRepliesConsiderMask = 64,
    kASNumericStringsConsiderMask = 128,
    kAECaseIgnoreMask = 65536,
    kAEDiacriticIgnoreMask = 131072,
    kAEWhiteSpaceIgnoreMask = 262144,
    kAEHyphensIgnoreMask = 524288,
    kAEExpansionIgnoreMask = 1048576,
    kAEPunctuationIgnoreMask = 2097152,
    kASConsiderRepliesIgnoreMask = 4194304,
    kASNumericStringsIgnoreMask = 8388608,
    enumConsidsAndIgnores = 'csig'
};

enum {
    cCoercion = 'coec',
    cCoerceUpperCase = 'txup',
    cCoerceLowerCase = 'txlo',
    cCoerceRemoveDiacriticals = 'txdc',
    cCoerceRemovePunctuation = 'txpc',
    cCoerceRemoveHyphens = 'txhy',
    cCoerceOneByteToTwoByte = 'txex',
    cCoerceRemoveWhiteSpace = 'txws',
    cCoerceSmallKana = 'txsk',
    cCoerceZenkakuhankaku = 'txze',
    cCoerceKataHiragana = 'txkh',
    cZone = 'zone',
    cMachine = 'mach',
    cAddress = 'addr',
    cRunningAddress = 'radd',
    cStorage = 'stor'
};

enum {
    pASWeekday = 'wkdy',
    pASMonth = 'mnth',
    pASDay = 'day ',
    pASYear = 'year',
    pASTime = 'time',
    pASDateString = 'dstr',
    pASTimeString = 'tstr',
    cMonth = pASMonth,
    cJanuary = 'jan ',
    cFebruary = 'feb ',
    cMarch = 'mar ',
    cApril = 'apr ',
    cMay = 'may ',
    cJune = 'jun ',
    cJuly = 'jul ',
    cAugust = 'aug ',
    cSeptember = 'sep ',
    cOctober = 'oct ',
    cNovember = 'nov ',
    cDecember = 'dec '
};

enum {
    cWeekday = pASWeekday,
    cSunday = 'sun ',
    cMonday = 'mon ',
    cTuesday = 'tue ',
    cWednesday = 'wed ',
    cThursday = 'thu ',
    cFriday = 'fri ',
    cSaturday = 'sat ',
    pASQuote = 'quot',
    pASSeconds = 'secs',
    pASMinutes = 'min ',
    pASHours = 'hour',
    pASDays = 'days',
    pASWeeks = 'week',
    cWritingCodeInfo = 'citl',
    pScriptCode = 'pscd',
    pLangCode = 'plcd',
    kASMagicTellEvent = 'tell',
    kASMagicEndTellEvent = 'tend'
};

#ifdef __cplusplus
}
#endif
