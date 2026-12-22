#pragma once
#include <os/availability.h>
#include <CarbonCore/Files.h>
#include <CarbonCore/Resources.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kAppleManufacturer = 'appl',
    kComponentResourceType = 'thng',
    kComponentAliasResourceType = 'thga'
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kAnyComponentType = 0,
    kAnyComponentSubType = 0,
    kAnyComponentManufacturer = 0,
    kAnyComponentFlagsMask = 0
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    cmpThreadSafe = 1UL << 28,
    cmpIsMissing = 1UL << 29,
    cmpWantsRegisterMessage = 1UL << 31
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kComponentOpenSelect = -1,
    kComponentCloseSelect = -2,
    kComponentCanDoSelect = -3,
    kComponentVersionSelect = -4,
    kComponentRegisterSelect = -5,
    kComponentTargetSelect = -6,
    kComponentUnregisterSelect = -7,
    kComponentGetMPWorkFunctionSelect = -8,
    kComponentExecuteWiredActionSelect = -9,
    kComponentGetPublicResourceSelect = -10
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    componentDoAutoVersion = (1 << 0),
    componentWantsUnregister = (1 << 1),
    componentAutoVersionIncludeFlags = (1 << 2),
    componentHasMultiplePlatforms = (1 << 3),
    componentLoadResident = (1 << 4)
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    defaultComponentIdentical = 0,
    defaultComponentAnyFlags = 1,
    defaultComponentAnyManufacturer = 2,
    defaultComponentAnySubType = 4,
    defaultComponentAnyFlagsAnyManufacturer = (defaultComponentAnyFlags + defaultComponentAnyManufacturer),
    defaultComponentAnyFlagsAnyManufacturerAnySubType = (defaultComponentAnyFlags + defaultComponentAnyManufacturer + defaultComponentAnySubType)
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    registerComponentGlobal = 1,
    registerComponentNoDuplicates = 2,
    registerComponentAfterExisting = 4,
    registerComponentAliasesOnly = 8
};

#pragma pack(push, 2)
struct ComponentDescription {
    OSType componentType;
    OSType componentSubType;
    OSType componentManufacturer;
    UInt32 componentFlags;
    UInt32 componentFlagsMask;
};
#pragma pack(pop)
typedef struct ComponentDescription ComponentDescription;

#pragma pack(push, 2)
struct ResourceSpec {
    OSType resType;
    SInt16 resID;
};
#pragma pack(pop)
typedef struct ResourceSpec ResourceSpec;

#pragma pack(push, 2)
struct ComponentResource {
    ComponentDescription cd;
    ResourceSpec component;
    ResourceSpec componentName;
    ResourceSpec componentInfo;
    ResourceSpec componentIcon;
};
#pragma pack(pop)
typedef struct ComponentResource ComponentResource;
typedef ComponentResource *ComponentResourcePtr;
typedef ComponentResourcePtr *ComponentResourceHandle;

#pragma pack(push, 2)
struct ComponentPlatformInfo {
    SInt32 componentFlags;
    ResourceSpec component;
    SInt16 platformType;
};
#pragma pack(pop)
typedef struct ComponentPlatformInfo ComponentPlatformInfo;

#pragma pack(push, 2)
struct ComponentResourceExtension {
    SInt32 componentVersion;
    SInt32 componentRegisterFlags;
    SInt16 componentIconFamily;
};
#pragma pack(pop)
typedef struct ComponentResourceExtension ComponentResourceExtension;

#pragma pack(push, 2)
struct ComponentPlatformInfoArray {
    SInt32 count;
    ComponentPlatformInfo platformArray[1];
};
#pragma pack(pop)
typedef struct ComponentPlatformInfoArray ComponentPlatformInfoArray;

#pragma pack(push, 2)
struct ExtComponentResource {
    ComponentDescription cd;
    ResourceSpec component;
    ResourceSpec componentName;
    ResourceSpec componentInfo;
    ResourceSpec componentIcon;
    SInt32 componentVersion;
    SInt32 componentRegisterFlags;
    SInt16 componentIconFamily;
    SInt32 count;
    ComponentPlatformInfo platformArray[1];
};
#pragma pack(pop)
typedef struct ExtComponentResource ExtComponentResource;
typedef ExtComponentResource *ExtComponentResourcePtr;
typedef ExtComponentResourcePtr *ExtComponentResourceHandle;

#pragma pack(push, 2)
struct ComponentAliasResource {
    ComponentResource cr;
    ComponentDescription aliasCD;
};
#pragma pack(pop)
typedef struct ComponentAliasResource ComponentAliasResource;

#pragma pack(push, 2)
struct ComponentParameters {
    UInt8 flags;
    UInt8 paramSize;
    SInt16 what;
    UInt32 padding;
    long params[1];
};
#pragma pack(pop)
typedef struct ComponentParameters ComponentParameters;

#pragma pack(push, 2)
struct ComponentRecord {
    long data[1];
};
#pragma pack(pop)
typedef struct ComponentRecord ComponentRecord;
typedef ComponentRecord *Component;

#pragma pack(push, 2)
struct ComponentInstanceRecord {
    long data[1];
};
#pragma pack(pop)
typedef struct ComponentInstanceRecord ComponentInstanceRecord;
typedef ComponentInstanceRecord *ComponentInstance;

#pragma pack(push, 2)
struct RegisteredComponentRecord {
    long data[1];
};
#pragma pack(pop)
typedef struct RegisteredComponentRecord RegisteredComponentRecord;
typedef RegisteredComponentRecord *RegisteredComponentRecordPtr;

#pragma pack(push, 2)
struct RegisteredComponentInstanceRecord {
    long data[1];
};
#pragma pack(pop)
typedef struct RegisteredComponentInstanceRecord RegisteredComponentInstanceRecord;
typedef RegisteredComponentInstanceRecord *RegisteredComponentInstanceRecordPtr;
typedef SInt32 ComponentResult;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    platform68k = 1,
    platformPowerPC = 2,
    platformInterpreted = 3,
    platformWin32 = 4,
    platformPowerPCNativeEntryPoint = 5,
    platformIA32NativeEntryPoint = 6,
    platformPowerPC64NativeEntryPoint = 7,
    platformX86_64NativeEntryPoint = 8,
    platformArm64NativeEntryPoint = 9
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    platformIRIXmips = 1000,
    platformSunOSsparc = 1100,
    platformSunOSintel = 1101,
    platformLinuxppc = 1200,
    platformLinuxintel = 1201,
    platformAIXppc = 1300,
    platformNeXTIntel = 1400,
    platformNeXTppc = 1401,
    platformNeXTsparc = 1402,
    platformNeXT68k = 1403,
    platformMacOSx86 = 1500
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    mpWorkFlagDoWork = (1 << 0),
    mpWorkFlagDoCompletion = (1 << 1),
    mpWorkFlagCopyWorkBlock = (1 << 2),
    mpWorkFlagDontBlock = (1 << 3),
    mpWorkFlagGetProcessorCount = (1 << 4),
    mpWorkFlagGetIsRunning = (1 << 6)
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    cmpAliasNoFlags = 0,
    cmpAliasOnlyThisFile = 1
};
typedef UInt32 CSComponentsThreadMode;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCSAcceptAllComponentsMode = 0,
    kCSAcceptThreadSafeComponentsOnlyMode = 1
};
extern void CSSetComponentsThreadMode(CSComponentsThreadMode mode) API_DEPRECATED("No longer supported.", macos(10.3, 10.8));
extern CSComponentsThreadMode CSGetComponentsThreadMode(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.8));

#pragma pack(push, 2)
struct ComponentMPWorkFunctionHeaderRecord {
    UInt32 headerSize;
    UInt32 recordSize;
    UInt32 workFlags;
    UInt16 processorCount;
    UInt8 unused;
    UInt8 isRunning;
};
#pragma pack(pop)
typedef struct ComponentMPWorkFunctionHeaderRecord ComponentMPWorkFunctionHeaderRecord;
typedef ComponentMPWorkFunctionHeaderRecord *ComponentMPWorkFunctionHeaderRecordPtr;
typedef ComponentResult (*ComponentMPWorkFunctionProcPtr)(void *, ComponentMPWorkFunctionHeaderRecordPtr);
typedef ComponentResult (*ComponentRoutineProcPtr)(ComponentParameters *, Handle);
typedef OSErr (*GetMissingComponentResourceProcPtr)(Component, OSType, SInt16, void *, Handle *);
typedef ComponentMPWorkFunctionProcPtr ComponentMPWorkFunctionUPP;
typedef ComponentRoutineProcPtr ComponentRoutineUPP;
typedef GetMissingComponentResourceProcPtr GetMissingComponentResourceUPP;
typedef UniversalProcPtr ComponentFunctionUPP;
extern ComponentFunctionUPP NewComponentFunctionUPP(ProcPtr userRoutine, ProcInfoType procInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeComponentFunctionUPP(ComponentFunctionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Component RegisterComponent(ComponentDescription *cd, ComponentRoutineUPP componentEntryPoint, SInt16 global, Handle componentName, Handle componentInfo, Handle componentIcon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Component RegisterComponentResource(ComponentResourceHandle cr, SInt16 global) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr UnregisterComponent(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Component FindNextComponent(Component aComponent, ComponentDescription *looking) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long CountComponents(ComponentDescription *looking) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentInfo(Component aComponent, ComponentDescription *cd, Handle componentName, Handle componentInfo, Handle componentIcon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 GetComponentListModSeed(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 GetComponentTypeModSeed(OSType componentType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr OpenAComponent(Component aComponent, ComponentInstance *ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentInstance OpenComponent(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr CloseComponent(ComponentInstance aComponentInstance) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentInstanceError(ComponentInstance aComponentInstance) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Component ResolveComponentAlias(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentPublicResource(Component aComponent, OSType resourceType, SInt16 resourceID, Handle *theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentPublicResourceList(OSType resourceType, SInt16 resourceID, SInt32 flags, ComponentDescription *cd, GetMissingComponentResourceUPP missingProc, void *refCon, void *atomContainerPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentPublicIndString(Component aComponent, Str255 theString, SInt16 strListID, SInt16 index) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetComponentInstanceError(ComponentInstance aComponentInstance, OSErr theError) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long GetComponentRefcon(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetComponentRefcon(Component aComponent, long theRefcon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResFileRefNum OpenComponentResFile(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr OpenAComponentResFile(Component aComponent, ResFileRefNum *resRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr CloseComponentResFile(ResFileRefNum refnum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentResource(Component aComponent, OSType resType, SInt16 resID, Handle *theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetComponentIndString(Component aComponent, Str255 theString, SInt16 strListID, SInt16 index) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle GetComponentInstanceStorage(ComponentInstance aComponentInstance) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetComponentInstanceStorage(ComponentInstance aComponentInstance, Handle theStorage) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long CountComponentInstances(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentFunction(ComponentParameters *params, ComponentFunctionUPP func) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentFunctionWithStorage(Handle storage, ComponentParameters *params, ComponentFunctionUPP func) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentFunctionWithStorageProcInfo(Handle storage, ComponentParameters *params, ProcPtr func, ProcInfoType funcProcInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult DelegateComponentCall(ComponentParameters *originalParams, ComponentInstance ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SetDefaultComponent(Component aComponent, SInt16 flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentInstance OpenDefaultComponent(OSType componentType, OSType componentSubType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr OpenADefaultComponent(OSType componentType, OSType componentSubType, ComponentInstance *ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Component CaptureComponent(Component capturedComponent, Component capturingComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr UncaptureComponent(Component aComponent) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 RegisterComponentResourceFile(SInt16 resRefNum, SInt16 global) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr RegisterComponentFileRef(const FSRef *ref, SInt16 global) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr RegisterComponentFileRefEntries(const FSRef *ref, SInt16 global, const ComponentDescription *toRegister, UInt32 registerCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentOpen(ComponentInstance ci, ComponentInstance self) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentClose(ComponentInstance ci, ComponentInstance self) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentCanDo(ComponentInstance ci, SInt16 ftnNumber) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentVersion(ComponentInstance ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentRegister(ComponentInstance ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentTarget(ComponentInstance ci, ComponentInstance target) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentUnregister(ComponentInstance ci) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentGetMPWorkFunction(ComponentInstance ci, ComponentMPWorkFunctionUPP *workFunction, void **refCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentGetPublicResource(ComponentInstance ci, OSType resourceType, SInt16 resourceID, Handle *resource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult CallComponentDispatch(ComponentParameters *cp) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentMPWorkFunctionUPP NewComponentMPWorkFunctionUPP(ComponentMPWorkFunctionProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentRoutineUPP NewComponentRoutineUPP(ComponentRoutineProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern GetMissingComponentResourceUPP NewGetMissingComponentResourceUPP(GetMissingComponentResourceProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeComponentMPWorkFunctionUPP(ComponentMPWorkFunctionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeComponentRoutineUPP(ComponentRoutineUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeGetMissingComponentResourceUPP(GetMissingComponentResourceUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult InvokeComponentMPWorkFunctionUPP(void *globalRefCon, ComponentMPWorkFunctionHeaderRecordPtr header, ComponentMPWorkFunctionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ComponentResult InvokeComponentRoutineUPP(ComponentParameters *cp, Handle componentStorage, ComponentRoutineUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr InvokeGetMissingComponentResourceUPP(Component c, OSType resType, SInt16 resID, void *refCon, Handle *resource, GetMissingComponentResourceUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    uppComponentFunctionImplementedProcInfo = 752,
    uppGetComponentVersionProcInfo = 240,
    uppComponentSetTargetProcInfo = 1008,
    uppCallComponentOpenProcInfo = 1008,
    uppCallComponentCloseProcInfo = 1008,
    uppCallComponentCanDoProcInfo = 752,
    uppCallComponentVersionProcInfo = 240,
    uppCallComponentRegisterProcInfo = 240,
    uppCallComponentTargetProcInfo = 1008,
    uppCallComponentUnregisterProcInfo = 240,
    uppCallComponentGetMPWorkFunctionProcInfo = 4080,
    uppCallComponentGetPublicResourceProcInfo = 15344
};

#ifdef __cplusplus
}
#endif
