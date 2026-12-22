#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kOSAComponentType = 'osa '
};

enum {
    kOSAGenericScriptingComponentSubtype = 'scpt'
};

enum {
    kOSAFileType = 'osas'
};

enum {
    kOSASuite = 'ascr'
};

enum {
    kOSARecordedText = 'recd'
};

enum {
    kOSAScriptIsModified = 'modi'
};

enum {
    kOSAScriptIsTypeCompiledScript = 'cscr'
};

enum {
    kOSAScriptIsTypeScriptValue = 'valu'
};

enum {
    kOSAScriptIsTypeScriptContext = 'cntx'
};

enum {
    kOSAScriptBestType = 'best'
};

enum {
    kOSACanGetSource = 'gsrc'
};

enum {
    typeOSADialectInfo = 'difo',
    keyOSADialectName = 'dnam',
    keyOSADialectCode = 'dcod',
    keyOSADialectLangCode = 'dlcd',
    keyOSADialectScriptCode = 'dscd'
};
typedef ComponentResult OSAError;
typedef UInt32 OSAID;

enum {
    kOSANullScript = 0
};

enum {
    kOSANullMode = 0,
    kOSAModeNull = 0
};
typedef OSErr (*OSACreateAppleEventProcPtr)(AEEventClass, AEEventID, const AEAddressDesc *, short, SInt32, AppleEvent *, SRefCon);
typedef OSErr (*OSASendProcPtr)(const AppleEvent *, AppleEvent *, AESendMode, AESendPriority, SInt32, AEIdleUPP, AEFilterUPP, SRefCon);
typedef OSACreateAppleEventProcPtr OSACreateAppleEventUPP;
typedef OSASendProcPtr OSASendUPP;

enum {
    kOSASupportsCompiling = 2,
    kOSASupportsGetSource = 4,
    kOSASupportsAECoercion = 8,
    kOSASupportsAESending = 16,
    kOSASupportsRecording = 32,
    kOSASupportsConvenience = 64,
    kOSASupportsDialects = 128,
    kOSASupportsEventHandling = 256
};

enum {
    kOSASelectLoad = 1,
    kOSASelectStore = 2,
    kOSASelectExecute = 3,
    kOSASelectDisplay = 4,
    kOSASelectScriptError = 5,
    kOSASelectDispose = 6,
    kOSASelectSetScriptInfo = 7,
    kOSASelectGetScriptInfo = 8,
    kOSASelectSetActiveProc = 9,
    kOSASelectGetActiveProc = 10,
    kOSASelectCopyDisplayString = 11
};

enum {
    kOSASelectScriptingComponentName = 258,
    kOSASelectCompile = 259,
    kOSASelectCopyID = 260,
    kOSASelectCopyScript = 261
};

enum {
    kOSASelectGetSource = 513,
    kOSASelectCopySourceString = 514
};

enum {
    kOSASelectCoerceFromDesc = 769,
    kOSASelectCoerceToDesc = 770
};

enum {
    kOSASelectSetSendProc = 1025,
    kOSASelectGetSendProc = 1026,
    kOSASelectSetCreateProc = 1027,
    kOSASelectGetCreateProc = 1028,
    kOSASelectSetDefaultTarget = 1029
};

enum {
    kOSASelectStartRecording = 1281,
    kOSASelectStopRecording = 1282
};

enum {
    kOSASelectLoadExecute = 1537,
    kOSASelectCompileExecute = 1538,
    kOSASelectDoScript = 1539
};

enum {
    kOSASelectSetCurrentDialect = 1793,
    kOSASelectGetCurrentDialect = 1794,
    kOSASelectAvailableDialects = 1795,
    kOSASelectGetDialectInfo = 1796,
    kOSASelectAvailableDialectCodeList = 1797
};

enum {
    kOSASelectSetResumeDispatchProc = 2049,
    kOSASelectGetResumeDispatchProc = 2050,
    kOSASelectExecuteEvent = 2051,
    kOSASelectDoEvent = 2052,
    kOSASelectMakeContext = 2053
};

enum {
    kOSASelectComponentSpecificStart = 4097
};

enum {
    kOSAModePreventGetSource = 1
};

enum {
    kOSAModeNeverInteract = kAENeverInteract,
    kOSAModeCanInteract = kAECanInteract,
    kOSAModeAlwaysInteract = kAEAlwaysInteract,
    kOSAModeDontReconnect = kAEDontReconnect
};

enum {
    kOSAModeCantSwitchLayer = 64
};

enum {
    kOSAModeDoRecord = 4096
};

enum {
    kOSAModeCompileIntoContext = 2
};

enum {
    kOSAModeAugmentContext = 4
};

enum {
    kOSAModeDisplayForHumans = 8
};

enum {
    kOSAModeDontStoreParent = 65536
};

enum {
    kOSAModeDispatchToDirectObject = 131072
};

enum {
    kOSAModeDontGetDataForArguments = 262144
};

enum {
    kOSAModeFullyQualifyDescriptors = 524288
};

enum {
    kOSAScriptResourceType = kOSAGenericScriptingComponentSubtype
};

enum {
    typeOSAGenericStorage = kOSAScriptResourceType
};
extern OSAError OSALoad(ComponentInstance scriptingComponent, const AEDesc *scriptData, SInt32 modeFlags, OSAID *resultingScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSAStore(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingScriptData) API_AVAILABLE(macos(10.0));
extern OSAError OSAExecute(ComponentInstance scriptingComponent, OSAID compiledScriptID, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSADisplay(ComponentInstance scriptingComponent, OSAID scriptValueID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) API_AVAILABLE(macos(10.0));
extern OSAError OSACopyDisplayString(ComponentInstance scriptingComponent, OSAID scriptID, SInt32 modeFlags, CFAttributedStringRef *result) API_AVAILABLE(macos(10.5));
extern OSAError OSAScriptError(ComponentInstance scriptingComponent, OSType selector, DescType desiredType, AEDesc *resultingErrorDescription) API_AVAILABLE(macos(10.0));

enum {
    kOSAErrorNumber = keyErrorNumber
};

enum {
    kOSAErrorMessage = keyErrorString
};

enum {
    kOSAErrorBriefMessage = 'errb'
};

enum {
    kOSAErrorApp = 'erap'
};

enum {
    kOSAErrorPartialResult = 'ptlr'
};

enum {
    kOSAErrorOffendingObject = 'erob'
};

enum {
    kOSAErrorExpectedType = 'errt'
};

enum {
    kOSAErrorRange = 'erng'
};

enum {
    typeOSAErrorRange = 'erng'
};

enum {
    keyOSASourceStart = 'srcs'
};

enum {
    keyOSASourceEnd = 'srce'
};
extern OSAError OSADispose(ComponentInstance scriptingComponent, OSAID scriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSASetScriptInfo(ComponentInstance scriptingComponent, OSAID scriptID, OSType selector, long value) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetScriptInfo(ComponentInstance scriptingComponent, OSAID scriptID, OSType selector, long *result) API_AVAILABLE(macos(10.0));
typedef OSErr (*OSAActiveProcPtr)(SRefCon);
typedef OSAActiveProcPtr OSAActiveUPP;
extern OSAError OSASetActiveProc(ComponentInstance scriptingComponent, OSAActiveUPP activeProc, SRefCon refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetActiveProc(ComponentInstance scriptingComponent, OSAActiveUPP *activeProc, SRefCon *refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSAScriptingComponentName(ComponentInstance scriptingComponent, AEDesc *resultingScriptingComponentName) API_AVAILABLE(macos(10.0));
extern OSAError OSACompile(ComponentInstance scriptingComponent, const AEDesc *sourceData, SInt32 modeFlags, OSAID *previousAndResultingScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSACopyID(ComponentInstance scriptingComponent, OSAID fromID, OSAID *toID) API_AVAILABLE(macos(10.0));
extern OSAError OSACopyScript(ComponentInstance scriptingComponent, OSAID fromID, OSAID *toID) API_AVAILABLE(macos(10.6));
extern OSAError OSAGetSource(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, AEDesc *resultingSourceData) API_AVAILABLE(macos(10.0));
extern OSAError OSACopySourceString(ComponentInstance scriptingComponent, OSAID scriptID, SInt32 modeFlags, CFAttributedStringRef *result) API_AVAILABLE(macos(10.5));
extern OSAError OSACoerceFromDesc(ComponentInstance scriptingComponent, const AEDesc *scriptData, SInt32 modeFlags, OSAID *resultingScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSACoerceToDesc(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, AEDesc *result) API_AVAILABLE(macos(10.0));
extern OSAError OSASetSendProc(ComponentInstance scriptingComponent, OSASendUPP sendProc, SRefCon refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetSendProc(ComponentInstance scriptingComponent, OSASendUPP *sendProc, SRefCon *refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSASetCreateProc(ComponentInstance scriptingComponent, OSACreateAppleEventUPP createProc, SRefCon refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetCreateProc(ComponentInstance scriptingComponent, OSACreateAppleEventUPP *createProc, SRefCon *refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSASetDefaultTarget(ComponentInstance scriptingComponent, const AEAddressDesc *target) API_AVAILABLE(macos(10.0));
extern OSAError OSAStartRecording(ComponentInstance scriptingComponent, OSAID *compiledScriptToModifyID) API_AVAILABLE(macos(10.0));
extern OSAError OSAStopRecording(ComponentInstance scriptingComponent, OSAID compiledScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSALoadExecute(ComponentInstance scriptingComponent, const AEDesc *scriptData, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSACompileExecute(ComponentInstance scriptingComponent, const AEDesc *sourceData, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSADoScript(ComponentInstance scriptingComponent, const AEDesc *sourceData, OSAID contextID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) API_AVAILABLE(macos(10.0));
extern OSAError OSASetCurrentDialect(ComponentInstance scriptingComponent, short dialectCode) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetCurrentDialect(ComponentInstance scriptingComponent, short *resultingDialectCode) API_AVAILABLE(macos(10.0));
extern OSAError OSAAvailableDialects(ComponentInstance scriptingComponent, AEDesc *resultingDialectInfoList) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetDialectInfo(ComponentInstance scriptingComponent, short dialectCode, OSType selector, AEDesc *resultingDialectInfo) API_AVAILABLE(macos(10.0));
extern OSAError OSAAvailableDialectCodeList(ComponentInstance scriptingComponent, AEDesc *resultingDialectCodeList) API_AVAILABLE(macos(10.0));
extern OSAError OSASetResumeDispatchProc(ComponentInstance scriptingComponent, AEEventHandlerUPP resumeDispatchProc, SRefCon refCon) API_AVAILABLE(macos(10.0));

enum {
    kOSAUseStandardDispatch = kAEUseStandardDispatch
};

enum {
    kOSANoDispatch = kAENoDispatch
};

enum {
    kOSADontUsePhac = 1
};
extern OSAError OSAGetResumeDispatchProc(ComponentInstance scriptingComponent, AEEventHandlerUPP *resumeDispatchProc, SRefCon *refCon) API_AVAILABLE(macos(10.0));
extern OSAError OSAExecuteEvent(ComponentInstance scriptingComponent, const AppleEvent *theAppleEvent, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSADoEvent(ComponentInstance scriptingComponent, const AppleEvent *theAppleEvent, OSAID contextID, SInt32 modeFlags, AppleEvent *reply) API_AVAILABLE(macos(10.0));
extern OSAError OSAMakeContext(ComponentInstance scriptingComponent, const AEDesc *contextName, OSAID parentContext, OSAID *resultingContextID) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetScriptDataFromURL(CFURLRef scriptURL, Boolean *storable, SInt32 modeFlags, AEDesc *resultingScriptData) API_AVAILABLE(macos(10.6));
extern OSAError OSALoadScriptData(ComponentInstance scriptingComponent, const AEDesc *scriptData, CFURLRef fromURL, SInt32 modeFlags, OSAID *resultingScriptID) API_AVAILABLE(macos(10.6));
extern OSAError OSALoadFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, Boolean *storable, SInt32 modeFlags, OSAID *resultingScriptID) API_AVAILABLE(macos(10.3));
extern OSAError OSAStoreFile(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, const FSRef *scriptFile) API_AVAILABLE(macos(10.3));
extern OSAError OSALoadExecuteFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.3));
extern OSAError OSADoScriptFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, OSAID contextID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
