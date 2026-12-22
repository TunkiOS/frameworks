#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kOSAModeDontDefine = 1
};

enum {
    kASSelectSetPropertyObsolete = 4353,
    kASSelectGetPropertyObsolete = 4354,
    kASSelectSetHandlerObsolete = 4355,
    kASSelectGetHandlerObsolete = 4356,
    kASSelectGetAppTerminologyObsolete = 4357,
    kASSelectSetProperty = 4358,
    kASSelectGetProperty = 4359,
    kASSelectSetHandler = 4360,
    kASSelectGetHandler = 4361,
    kASSelectGetAppTerminology = 4362,
    kASSelectGetSysTerminology = 4363,
    kASSelectGetPropertyNames = 4364,
    kASSelectGetHandlerNames = 4365
};
extern OSAError OSASetProperty(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *variableName, OSAID scriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetProperty(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *variableName, OSAID *resultingScriptValueID) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetPropertyNames(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, AEDescList *resultingPropertyNames) API_AVAILABLE(macos(10.0));
extern OSAError OSASetHandler(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *handlerName, OSAID compiledScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetHandler(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, const AEDesc *handlerName, OSAID *resultingCompiledScriptID) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetHandlerNames(ComponentInstance scriptingComponent, SInt32 modeFlags, OSAID contextID, AEDescList *resultingHandlerNames) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetSysTerminology(ComponentInstance scriptingComponent, SInt32 modeFlags, short terminologyID, AEDesc *terminologyList) API_AVAILABLE(macos(10.0));
extern OSAError OSACopyScriptingDefinition(const FSRef *ref, SInt32 modeFlags, CFDataRef *sdef) API_AVAILABLE(macos(10.4));
extern OSAError OSACopyScriptingDefinitionFromURL(CFURLRef url, SInt32 modeFlags, CFDataRef *sdef) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
