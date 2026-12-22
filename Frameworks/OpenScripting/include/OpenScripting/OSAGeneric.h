#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kGenericComponentVersion = 256
};

enum {
    kGSSSelectGetDefaultScriptingComponent = 4097,
    kGSSSelectSetDefaultScriptingComponent = 4098,
    kGSSSelectGetScriptingComponent = 4099,
    kGSSSelectGetScriptingComponentFromStored = 4100,
    kGSSSelectGenericToRealID = 4101,
    kGSSSelectRealToGenericID = 4102,
    kGSSSelectOutOfRange = 4103
};
typedef OSType ScriptingComponentSelector;
typedef OSAID GenericID;
extern OSAError OSAGetDefaultScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector *scriptingSubType) API_AVAILABLE(macos(10.0));
extern OSAError OSASetDefaultScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector scriptingSubType) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetScriptingComponent(ComponentInstance genericScriptingComponent, ScriptingComponentSelector scriptingSubType, ComponentInstance *scriptingInstance) API_AVAILABLE(macos(10.0));
extern OSAError OSAGetScriptingComponentFromStored(ComponentInstance genericScriptingComponent, const AEDesc *scriptData, ScriptingComponentSelector *scriptingSubType) API_AVAILABLE(macos(10.0));
extern OSAError OSAGenericToRealID(ComponentInstance genericScriptingComponent, OSAID *theScriptID, ComponentInstance *theExactComponent) API_AVAILABLE(macos(10.0));
extern OSAError OSARealToGenericID(ComponentInstance genericScriptingComponent, OSAID *theScriptID, ComponentInstance theExactComponent) API_AVAILABLE(macos(10.0));

#ifdef __cplusplus
}
#endif
