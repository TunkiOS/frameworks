// Opens the 32-bit Linux OpenScripting as a loader would, by its path, and
// calls the Open Scripting Architecture, which has no scripting component:
// no component instance is one, so each call answers badComponentInstance
// and clears what it would give back.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

typedef int16_t OSErr;
typedef struct { uint32_t descriptorType; void *dataHandle; } AEDesc;
enum { badComponentInstance = (long)0x80008001 };

static int failures = 0;
static void *library;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("FAIL %s\n", what);
    failures++;
}

static void *find(const char *name) {
    void *found = dlsym(library, name);
    if (found == NULL) {
        printf("FAIL %s: not found\n", name);
        failures++;
    }
    return found;
}

static const char *const exports[] = {
    "OSALoad", "OSAStore", "OSAExecute", "OSADisplay", "OSAScriptError", "OSADispose", "OSASetScriptInfo", "OSAGetScriptInfo", "OSASetActiveProc",
    "OSAGetActiveProc", "OSAScriptingComponentName", "OSACompile", "OSACopyID", "OSAGetSource", "OSACoerceFromDesc", "OSACoerceToDesc",
    "OSASetSendProc", "OSAGetSendProc", "OSASetCreateProc", "OSAGetCreateProc", "OSASetDefaultTarget", "OSAStartRecording", "OSAStopRecording",
    "OSALoadExecute", "OSACompileExecute", "OSADoScript", "OSASetCurrentDialect", "OSAGetCurrentDialect", "OSAAvailableDialects", "OSAGetDialectInfo",
    "OSAAvailableDialectCodeList", "OSASetResumeDispatchProc", "OSAGetResumeDispatchProc", "OSAExecuteEvent", "OSADoEvent", "OSAMakeContext",
    "OSADebuggerCreateSession", "OSADebuggerGetSessionState", "OSADebuggerSessionStep", "OSADebuggerDisposeSession", "OSADebuggerGetStatementRanges",
    "OSADebuggerGetBreakpoint", "OSADebuggerSetBreakpoint", "OSADebuggerGetDefaultBreakpoint", "OSADebuggerGetCurrentCallFrame",
    "OSADebuggerGetCallFrameState", "OSADebuggerGetVariable", "OSADebuggerSetVariable", "OSADebuggerGetPreviousCallFrame",
    "OSADebuggerDisposeCallFrame", "OSALoadFile", "OSAStoreFile", "OSALoadExecuteFile", "OSADoScriptFile", "OSAGetDefaultScriptingComponent",
    "OSASetDefaultScriptingComponent", "OSAGetScriptingComponent", "OSAGetScriptingComponentFromStored", "OSAGenericToRealID", "OSARealToGenericID",
    "ASInit", "ASSetSourceStyles", "ASGetSourceStyles", "ASGetSourceStyleNames", "OSASetProperty", "OSAGetProperty", "OSAGetPropertyNames",
    "OSASetHandler", "OSAGetHandler", "OSAGetHandlerNames", "OSAGetAppTerminology", "OSAGetSysTerminology", "ASSetProperty", "ASGetProperty",
    "ASSetHandler", "ASGetHandler", "ASGetAppTerminology", "NewOSAActiveUPP", "NewOSACreateAppleEventUPP", "NewOSASendUPP", "DisposeOSAActiveUPP",
    "DisposeOSACreateAppleEventUPP", "DisposeOSASendUPP", "InvokeOSAActiveUPP", "InvokeOSACreateAppleEventUPP", "InvokeOSASendUPP",
};

static long activeValue;
static OSErr active(long refCon) {
    activeValue = refCon;
    return 3;
}
static OSErr create(uint32_t eventClass, uint32_t eventID, const AEDesc *target, short returnID, long transactionID, AEDesc *result, long refCon) {
    return eventClass == 'aevt' && eventID == 'odoc' && target == NULL && returnID == -1 && transactionID == 2 && result != NULL && refCon == 9
        ? 4 : -1;
}
static OSErr send(const AEDesc *event, AEDesc *reply, int32_t mode, short priority, long timeout, void *idle, void *filter, long refCon) {
    return event != NULL && reply != NULL && mode == 3 && priority == -2 && timeout == 60 && idle == NULL && filter == NULL && refCon == 9 ? 5 : -1;
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) find(exports[index]);
    check(sizeof(AEDesc) == 8 && sizeof exports / sizeof *exports == 86, "the descriptor's size and the exports' count");
    if (failures) return 1;

    long (*load)(void *, const AEDesc *, long, uint32_t *) = find("OSALoad");
    long (*store)(void *, uint32_t, uint32_t, long, AEDesc *) = find("OSAStore");
    long (*execute)(void *, uint32_t, uint32_t, long, uint32_t *) = find("OSAExecute");
    long (*dispose)(void *, uint32_t) = find("OSADispose");
    long (*getScriptInfo)(void *, uint32_t, uint32_t, long *) = find("OSAGetScriptInfo");
    long (*compile)(void *, const AEDesc *, long, uint32_t *) = find("OSACompile");
    long (*copyID)(void *, uint32_t, uint32_t *) = find("OSACopyID");
    long (*doScript)(void *, const AEDesc *, uint32_t, uint32_t, long, AEDesc *) = find("OSADoScript");
    long (*getDialect)(void *, short *) = find("OSAGetCurrentDialect");
    long (*doEvent)(void *, const AEDesc *, uint32_t, long, AEDesc *) = find("OSADoEvent");
    long (*getComponent)(void *, uint32_t, void **) = find("OSAGetScriptingComponent");
    long (*realToGeneric)(void *, uint32_t *, void *) = find("OSARealToGenericID");
    long (*initAppleScript)(void *, long, long, long, long, long, long, long) = find("ASInit");
    long (*getProperty)(void *, uint32_t, const AEDesc *, uint32_t *) = find("ASGetProperty");
    long (*getActive)(void *, void **, long *) = find("OSAGetActiveProc");

    int thing = 0;
    AEDesc source = { 'TEXT', NULL }, given = { 'TEXT', &thing };
    uint32_t script = 7;
    check(load(&thing, &source, 0, &script) == badComponentInstance && script == 0 && load(NULL, NULL, 0, NULL) == badComponentInstance, "OSALoad");
    check(store(&thing, 7, 'scpt', 0, &given) == badComponentInstance && given.descriptorType == 'null' && given.dataHandle == NULL, "OSAStore");
    script = 7;
    check(execute(&thing, 1, 0, 0, &script) == badComponentInstance && script == 0 && dispose(&thing, 1) == badComponentInstance, "OSAExecute, OSADispose");
    long info = 7;
    check(getScriptInfo(&thing, 1, 'modi', &info) == badComponentInstance && info == 0, "OSAGetScriptInfo");
    // A script ID that is also given in is left as it was.
    script = 7;
    check(compile(&thing, &source, 0, &script) == badComponentInstance && script == 7, "OSACompile");
    check(realToGeneric(&thing, &script, &thing) == badComponentInstance && script == 7, "OSARealToGenericID");
    check(copyID(&thing, 1, &script) == badComponentInstance && script == 0, "OSACopyID");
    given = (AEDesc){ 'TEXT', &thing };
    check(doScript(&thing, &source, 0, 'TEXT', 0, &given) == badComponentInstance && given.descriptorType == 'null' && given.dataHandle == NULL, "OSADoScript");
    short dialect = 7;
    check(getDialect(&thing, &dialect) == badComponentInstance && dialect == 0, "OSAGetCurrentDialect");
    given = (AEDesc){ 'aevt', &thing };
    check(doEvent(&thing, &source, 0, 0, &given) == badComponentInstance && given.descriptorType == 'null' && given.dataHandle == NULL, "OSADoEvent");
    void *instance = &thing, *procedure = &thing;
    check(getComponent(&thing, 'ascr', &instance) == badComponentInstance && instance == NULL, "OSAGetScriptingComponent");
    check(initAppleScript(&thing, 0, 1, 2, 3, 4, 5, 6) == badComponentInstance, "ASInit");
    script = 7;
    check(getProperty(&thing, 0, &source, &script) == badComponentInstance && script == 0, "ASGetProperty");
    info = 7;
    check(getActive(&thing, &procedure, &info) == badComponentInstance && procedure == &thing && info == 7, "OSAGetActiveProc");

    // Universal procedure pointers are their procedures.
    void *(*newActive)(void *) = find("NewOSAActiveUPP"), *(*newCreate)(void *) = find("NewOSACreateAppleEventUPP"), *(*newSend)(void *) = find("NewOSASendUPP");
    void (*disposeActive)(void *) = find("DisposeOSAActiveUPP"), (*disposeCreate)(void *) = find("DisposeOSACreateAppleEventUPP");
    void (*disposeSend)(void *) = find("DisposeOSASendUPP");
    OSErr (*invokeActive)(long, void *) = find("InvokeOSAActiveUPP");
    OSErr (*invokeCreate)(uint32_t, uint32_t, const AEDesc *, short, long, AEDesc *, long, void *) = find("InvokeOSACreateAppleEventUPP");
    OSErr (*invokeSend)(const AEDesc *, AEDesc *, int32_t, short, long, void *, void *, long, void *) = find("InvokeOSASendUPP");
    void *activeUPP = newActive(active), *createUPP = newCreate(create), *sendUPP = newSend(send);
    check(activeUPP == (void *)active && createUPP == (void *)create && sendUPP == (void *)send, "the procedure pointers");
    check(invokeActive(8, activeUPP) == 3 && activeValue == 8 && invokeActive(8, NULL) == -50, "InvokeOSAActiveUPP");
    check(invokeCreate('aevt', 'odoc', NULL, -1, 2, &given, 9, createUPP) == 4 && invokeCreate('aevt', 'odoc', NULL, -1, 2, &given, 9, NULL) == -50,
          "InvokeOSACreateAppleEventUPP");
    check(invokeSend(&source, &given, 3, -2, 60, NULL, NULL, 9, sendUPP) == 5 && invokeSend(&source, &given, 3, -2, 60, NULL, NULL, 9, NULL) == -50,
          "InvokeOSASendUPP");
    disposeActive(activeUPP);
    disposeCreate(createUPP);
    disposeSend(sendUPP);

    if (failures) return 1;
    printf("OpenScripting: the Open Scripting Architecture passed\n");
    return 0;
}
