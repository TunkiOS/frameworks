// Placeholder bodies for what OpenScripting declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenScripting/OpenScripting.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenScripting: %s is not implemented\n", name);
    abort();
}

OSAError ASCopySourceAttributes(ComponentInstance scriptingComponent, CFArrayRef *resultingSourceAttributes) { Stop(__func__); }
OSAError ASGetSourceStyleNames(ComponentInstance scriptingComponent, SInt32 modeFlags, AEDescList *resultingSourceStyleNamesList) { Stop(__func__); }
OSAError ASGetSourceStyles(ComponentInstance scriptingComponent, STHandle *resultingSourceStyles) { Stop(__func__); }
OSAError ASInit(ComponentInstance scriptingComponent, SInt32 modeFlags, UInt32 minStackSize, UInt32 preferredStackSize, UInt32 maxStackSize, UInt32 minHeapSize, UInt32 preferredHeapSize, UInt32 maxHeapSize) { Stop(__func__); }
OSAError ASSetSourceAttributes(ComponentInstance scriptingComponent, CFArrayRef sourceAttributes) { Stop(__func__); }
OSAError ASSetSourceStyles(ComponentInstance scriptingComponent, STHandle sourceStyles) { Stop(__func__); }
OSErr OSAAddStorageType(AEDataStorage scriptData, DescType dscType) { Stop(__func__); }
OSAError OSAAvailableDialectCodeList(ComponentInstance scriptingComponent, AEDesc *resultingDialectCodeList) { Stop(__func__); }
OSAError OSAAvailableDialects(ComponentInstance scriptingComponent, AEDesc *resultingDialectInfoList) { Stop(__func__); }
OSAError OSACoerceFromDesc(ComponentInstance scriptingComponent, const AEDesc *scriptData, SInt32 modeFlags, OSAID *resultingScriptID) { Stop(__func__); }
OSAError OSACoerceToDesc(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, AEDesc *result) { Stop(__func__); }
OSAError OSACompile(ComponentInstance scriptingComponent, const AEDesc *sourceData, SInt32 modeFlags, OSAID *previousAndResultingScriptID) { Stop(__func__); }
OSAError OSACompileExecute(ComponentInstance scriptingComponent, const AEDesc *sourceData, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSACopyDisplayString(ComponentInstance scriptingComponent, OSAID scriptID, SInt32 modeFlags, CFAttributedStringRef *result) { Stop(__func__); }
OSAError OSACopyID(ComponentInstance scriptingComponent, OSAID fromID, OSAID *toID) { Stop(__func__); }
OSAError OSACopyScript(ComponentInstance scriptingComponent, OSAID fromID, OSAID *toID) { Stop(__func__); }
OSAError OSACopyScriptingDefinition(const FSRef *ref, SInt32 modeFlags, CFDataRef *sdef) { Stop(__func__); }
OSAError OSACopyScriptingDefinitionFromURL(CFURLRef url, SInt32 modeFlags, CFDataRef *sdef) { Stop(__func__); }
OSAError OSACopySourceString(ComponentInstance scriptingComponent, OSAID scriptID, SInt32 modeFlags, CFAttributedStringRef *result) { Stop(__func__); }
OSAError OSADisplay(ComponentInstance scriptingComponent, OSAID scriptValueID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) { Stop(__func__); }
OSAError OSADispose(ComponentInstance scriptingComponent, OSAID scriptID) { Stop(__func__); }
OSAError OSADoEvent(ComponentInstance scriptingComponent, const AppleEvent *theAppleEvent, OSAID contextID, SInt32 modeFlags, AppleEvent *reply) { Stop(__func__); }
OSAError OSADoScript(ComponentInstance scriptingComponent, const AEDesc *sourceData, OSAID contextID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) { Stop(__func__); }
OSAError OSADoScriptFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, OSAID contextID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingText) { Stop(__func__); }
OSAError OSAExecute(ComponentInstance scriptingComponent, OSAID compiledScriptID, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSAExecuteEvent(ComponentInstance scriptingComponent, const AppleEvent *theAppleEvent, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSAGenericToRealID(ComponentInstance genericScriptingComponent, OSAID *theScriptID, ComponentInstance *theExactComponent) { Stop(__func__); }
OSAError OSAGetActiveProc(ComponentInstance scriptingComponent, OSAActiveUPP *activeProc, SRefCon *refCon) { Stop(__func__); }
OSAError OSAGetCreateProc(ComponentInstance scriptingComponent, OSACreateAppleEventUPP *createProc, SRefCon *refCon) { Stop(__func__); }
OSAError OSAGetCurrentDialect(ComponentInstance scriptingComponent, short *resultingDialectCode) { Stop(__func__); }
OSAError OSAGetDefaultScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector *scriptingSubType) { Stop(__func__); }
OSAError OSAGetDialectInfo(ComponentInstance scriptingComponent, short dialectCode, OSType selector, AEDesc *resultingDialectInfo) { Stop(__func__); }
OSAError OSAGetHandler(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *handlerName, OSAID *resultingCompiledScriptID) { Stop(__func__); }
OSAError OSAGetHandlerNames(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, AEDescList *resultingHandlerNames) { Stop(__func__); }
OSAError OSAGetProperty(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *variableName, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSAGetPropertyNames(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, AEDescList *resultingPropertyNames) { Stop(__func__); }
OSAError OSAGetResumeDispatchProc(ComponentInstance scriptingComponent, AEEventHandlerUPP *resumeDispatchProc, SRefCon *refCon) { Stop(__func__); }
OSAError OSAGetScriptDataFromURL(CFURLRef scriptURL, Boolean *storable, SInt32 modeFlags, AEDesc *resultingScriptData) { Stop(__func__); }
OSAError OSAGetScriptInfo(ComponentInstance scriptingComponent, OSAID scriptID, OSType selector, long *result) { Stop(__func__); }
OSAError OSAGetScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector scriptingSubType, ComponentInstance *scriptingInstance) { Stop(__func__); }
OSAError OSAGetScriptingComponentFromStored(ComponentInstance genericScriptingComponent, const AEDesc *scriptData, ScriptingComponentSelector *scriptingSubType) { Stop(__func__); }
OSAError OSAGetSendProc(ComponentInstance scriptingComponent, OSASendUPP *sendProc, SRefCon *refCon) { Stop(__func__); }
OSAError OSAGetSource(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, AEDesc *resultingSourceData) { Stop(__func__); }
OSErr OSAGetStorageType(AEDataStorage scriptData, DescType *dscType) { Stop(__func__); }
OSAError OSAGetSysTerminology(ComponentInstance scriptingComponent, SInt32 modeFlags, short terminologyID, AEDesc *terminologyList) { Stop(__func__); }
OSAError OSALoad(ComponentInstance scriptingComponent, const AEDesc *scriptData, SInt32 modeFlags, OSAID *resultingScriptID) { Stop(__func__); }
OSAError OSALoadExecute(ComponentInstance scriptingComponent, const AEDesc *scriptData, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSALoadExecuteFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, OSAID contextID, SInt32 modeFlags, OSAID *resultingScriptValueID) { Stop(__func__); }
OSAError OSALoadFile(ComponentInstance scriptingComponent, const FSRef *scriptFile, Boolean *storable, SInt32 modeFlags, OSAID *resultingScriptID) { Stop(__func__); }
OSAError OSALoadScriptData(ComponentInstance scriptingComponent, const AEDesc *scriptData, CFURLRef fromURL, SInt32 modeFlags, OSAID *resultingScriptID) { Stop(__func__); }
OSAError OSAMakeContext(ComponentInstance scriptingComponent, const AEDesc *contextName, OSAID parentContext, OSAID *resultingContextID) { Stop(__func__); }
OSAError OSARealToGenericID(ComponentInstance genericScriptingComponent, OSAID *theScriptID, ComponentInstance theExactComponent) { Stop(__func__); }
OSErr OSARemoveStorageType(AEDataStorage scriptData) { Stop(__func__); }
OSAError OSAScriptError(ComponentInstance scriptingComponent, OSType selector, DescType desiredType, AEDesc *resultingErrorDescription) { Stop(__func__); }
OSAError OSAScriptingComponentName(ComponentInstance scriptingComponent, AEDesc *resultingScriptingComponentName) { Stop(__func__); }
OSAError OSASetActiveProc(ComponentInstance scriptingComponent, OSAActiveUPP activeProc, SRefCon refCon) { Stop(__func__); }
OSAError OSASetCreateProc(ComponentInstance scriptingComponent, OSACreateAppleEventUPP createProc, SRefCon refCon) { Stop(__func__); }
OSAError OSASetCurrentDialect(ComponentInstance scriptingComponent, short dialectCode) { Stop(__func__); }
OSAError OSASetDefaultScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector scriptingSubType) { Stop(__func__); }
OSAError OSASetDefaultTarget(ComponentInstance scriptingComponent, const AEAddressDesc *target) { Stop(__func__); }
OSAError OSASetHandler(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *handlerName, OSAID compiledScriptID) { Stop(__func__); }
OSAError OSASetProperty(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *variableName, OSAID scriptValueID) { Stop(__func__); }
OSAError OSASetResumeDispatchProc(ComponentInstance scriptingComponent, AEEventHandlerUPP resumeDispatchProc, SRefCon refCon) { Stop(__func__); }
OSAError OSASetScriptInfo(ComponentInstance scriptingComponent, OSAID scriptID, OSType selector, long value) { Stop(__func__); }
OSAError OSASetSendProc(ComponentInstance scriptingComponent, OSASendUPP sendProc, SRefCon refCon) { Stop(__func__); }
OSAError OSAStartRecording(ComponentInstance scriptingComponent, OSAID *compiledScriptToModifyID) { Stop(__func__); }
OSAError OSAStopRecording(ComponentInstance scriptingComponent, OSAID compiledScriptID) { Stop(__func__); }
OSAError OSAStore(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, AEDesc *resultingScriptData) { Stop(__func__); }
OSAError OSAStoreFile(ComponentInstance scriptingComponent, OSAID scriptID, DescType desiredType, SInt32 modeFlags, const FSRef *scriptFile) { Stop(__func__); }
