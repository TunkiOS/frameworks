// Opens the 32-bit Linux Print as a loader would, by its path, and calls the
// printing dialogs and the print loop's calls of PMApplication.h with
// PrintCore's sessions, page formats and print settings. No dialog is shown.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

enum {
    invalidSession = -30879, outOfScope = -30871, invalidObject = -30896, invalidSettings = -30875, invalidPageFormat = -30876,
    noDefaultPrinter = -30872, notImplemented = -30873, invalidParameter = -50,
};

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
    "PMSessionBeginDocument", "PMSessionEndDocument", "PMSessionBeginPage", "PMSessionEndPage", "PMSessionPageSetupDialog", "PMSessionPrintDialog",
    "PMSessionPageSetupDialogInit", "PMSessionPrintDialogInit", "PMSessionPrintDialogMain", "PMSessionPageSetupDialogMain", "PMSessionUseSheets",
    "PMBeginDocument", "PMEndDocument", "PMBeginPage", "PMEndPage", "PMPageSetupDialog", "PMPrintDialog", "PMPageSetupDialogInit",
    "PMPrintDialogInit", "PMPrintDialogInitWithPageFormat", "PMPrintDialogMain", "PMPageSetupDialogMain", "PMGetDialogPtr", "PMGetModalFilterProc",
    "PMSetModalFilterProc", "PMGetItemProc", "PMSetItemProc", "PMGetDialogAccepted", "PMSetDialogAccepted", "PMGetDialogDone", "PMSetDialogDone",
    "PMSessionEnablePrinterPresets", "PMSessionDisablePrinterPresets", "NewPMItemUPP", "DisposePMItemUPP", "InvokePMItemUPP",
    "NewPMPrintDialogInitUPP", "DisposePMPrintDialogInitUPP", "InvokePMPrintDialogInitUPP", "NewPMPageSetupDialogInitUPP",
    "DisposePMPageSetupDialogInitUPP", "InvokePMPageSetupDialogInitUPP", "NewPMSheetDoneUPP", "DisposePMSheetDoneUPP", "InvokePMSheetDoneUPP",
};

static int calls;
static void item(void *dialog, short hit) { if (dialog != NULL && hit == 3) calls += 1; }
static void dialogInit(void *object, void **dialog) { if (object != NULL && dialog != NULL) calls += 10; }
static int sheetCalls;
static void *sheetSession, *sheetWindow;
static void sheetDone(void *session, void *window, uint8_t accepted) {
    if (session != NULL && window != NULL && accepted == 1) calls += 100;
    if (accepted == 0) sheetCalls++, sheetSession = session, sheetWindow = window;
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) find(exports[index]);
    check(sizeof exports / sizeof *exports == 45, "the exports' count");
    if (failures) return 1;

    int thing = 0;
    void *made = &thing;
    uint8_t flag = 1;
    double frame[4] = { 0, 0, 792, 612 };

    // PrintCore's objects, which Print loads it for.
    int32_t (*createSession)(void **) = find("PMCreateSession"), (*createSettings)(void **) = find("PMCreatePrintSettings");
    int32_t (*createFormat)(void **) = find("PMCreatePageFormat"), (*release)(void *) = find("PMRelease");
    int32_t (*defaultSettings)(void *, void *) = find("PMSessionDefaultPrintSettings"), (*defaultFormat)(void *, void *) = find("PMSessionDefaultPageFormat");
    int32_t (*sessionError)(void *) = find("PMSessionError"), (*begin)(void) = find("PMBegin"), (*end)(void) = find("PMEnd");
    int32_t (*getCopies)(void *, uint32_t *) = find("PMGetCopies");
    if (failures) return 1;
    void *session = NULL, *settings = NULL, *format = NULL;
    check(createSession(&session) == 0 && createSettings(&settings) == 0 && createFormat(&format) == 0 && defaultSettings(session, settings) == 0
          && defaultFormat(session, format) == 0, "a session, print settings and a page format");

    // A dialog of a session is dismissed as cancelled, and leaves what it is for as it was.
    int32_t (*sessionPrintDialog)(void *, void *, void *, uint8_t *) = find("PMSessionPrintDialog");
    int32_t (*sessionPageSetupDialog)(void *, void *, uint8_t *) = find("PMSessionPageSetupDialog");
    int32_t (*sessionPrintDialogInit)(void *, void *, void *, void **) = find("PMSessionPrintDialogInit");
    int32_t (*sessionPrintDialogMain)(void *, void *, void *, uint8_t *, void *) = find("PMSessionPrintDialogMain");
    int32_t (*sessionUseSheets)(void *, void *, void *) = find("PMSessionUseSheets");
    int32_t (*sessionBeginDocument)(void *, void *, void *) = find("PMSessionBeginDocument"), (*sessionEndDocument)(void *) = find("PMSessionEndDocument");
    int32_t (*sessionBeginPage)(void *, void *, const double *) = find("PMSessionBeginPage"), (*sessionEndPage)(void *) = find("PMSessionEndPage");
    int32_t (*enablePresets)(void *, void *) = find("PMSessionEnablePrinterPresets"), (*disablePresets)(void *) = find("PMSessionDisablePrinterPresets");
    uint32_t copies = 0;
    check(sessionPrintDialog(session, settings, format, &flag) == 0 && flag == 0 && getCopies(settings, &copies) == 0 && copies == 1, "PMSessionPrintDialog");
    flag = 1;
    check(sessionPrintDialog(session, settings, NULL, &flag) == 0 && flag == 0, "PMSessionPrintDialog with no page format");
    flag = 1;
    check(sessionPageSetupDialog(session, format, &flag) == 0 && flag == 0, "PMSessionPageSetupDialog");
    flag = 1;
    check(sessionPrintDialogMain(session, settings, format, &flag, dialogInit) == 0 && flag == 0 && calls == 0, "PMSessionPrintDialogMain");
    check(sessionPrintDialogInit(session, settings, format, &made) == notImplemented && made == NULL, "PMSessionPrintDialogInit");

    // What isn't the object a call needs is named by the result.
    flag = 1;
    check(sessionPrintDialog(NULL, settings, format, &flag) == invalidSession && flag == 0 && sessionPrintDialog(settings, settings, format, NULL) == invalidSession,
          "PMSessionPrintDialog with no session");
    check(sessionPrintDialog(session, format, format, &flag) == invalidSettings && sessionPrintDialog(session, NULL, format, &flag) == invalidSettings
          && sessionPrintDialog(session, settings, settings, &flag) == invalidPageFormat, "PMSessionPrintDialog with no print settings");
    check(sessionPageSetupDialog(session, NULL, &flag) == invalidPageFormat && sessionPageSetupDialog(format, format, &flag) == invalidSession,
          "PMSessionPageSetupDialog with no page format");
    made = &thing;
    check(sessionPrintDialogInit(NULL, settings, format, &made) == invalidSession && made == NULL, "PMSessionPrintDialogInit with no session");
    check(enablePresets(session, NULL) == 0 && disablePresets(session) == 0 && enablePresets(NULL, NULL) == invalidSession
          && disablePresets(settings) == invalidSession, "a session's printer presets");

    // A session whose dialogs are sheets has its procedure called when one is dismissed.
    check(sessionUseSheets(session, &thing, sheetDone) == 0 && sessionUseSheets(NULL, &thing, sheetDone) == invalidSession, "PMSessionUseSheets");
    check(sessionPageSetupDialog(session, format, &flag) == 0 && calls == 0, "a sheet that wasn't accepted");
    sheetCalls = 0;
    check(sessionPrintDialog(session, settings, format, &flag) == 0 && sheetCalls == 1 && sheetSession == session && sheetWindow == &thing,
          "a sheet's procedure");
    check(sessionPrintDialog(session, format, format, &flag) == invalidSettings && sheetCalls == 1, "no sheet for a call that fails");
    check(sessionUseSheets(session, NULL, NULL) == 0 && sessionPrintDialog(session, settings, format, &flag) == 0 && sheetCalls == 1, "sheets turned off");

    // The print loop is PrintCore's: a document for a printer has none to go to, and the session holds that.
    check(sessionBeginDocument(session, settings, format) == noDefaultPrinter && sessionError(session) == noDefaultPrinter, "PMSessionBeginDocument");
    check(sessionBeginPage(session, NULL, frame) == outOfScope && sessionEndPage(session) == outOfScope && sessionEndDocument(session) == outOfScope,
          "a session's print loop with no document");
    check(sessionBeginDocument(NULL, settings, format) == invalidSession && sessionBeginDocument(session, NULL, format) == invalidSettings
          && sessionBeginDocument(session, settings, NULL) == invalidPageFormat && sessionBeginPage(session, settings, frame) == invalidPageFormat
          && sessionEndPage(NULL) == invalidSession && sessionEndDocument(format) == invalidSession, "a session's print loop with the wrong objects");

    // The calls that go without a session are valid only between PMBegin and PMEnd.
    int32_t (*printDialog)(void *, void *, uint8_t *) = find("PMPrintDialog"), (*pageSetupDialog)(void *, uint8_t *) = find("PMPageSetupDialog");
    int32_t (*beginDocument)(void *, void *, void **) = find("PMBeginDocument"), (*endDocument)(void *) = find("PMEndDocument");
    int32_t (*beginPage)(void *, const double *) = find("PMBeginPage"), (*endPage)(void *) = find("PMEndPage");
    int32_t (*printDialogInit)(void *, void **) = find("PMPrintDialogInit");
    flag = 1;
    check(printDialog(settings, format, &flag) == outOfScope && flag == 0, "PMPrintDialog");
    flag = 1;
    check(pageSetupDialog(format, &flag) == outOfScope && flag == 0, "PMPageSetupDialog");
    made = &thing;
    check(beginDocument(settings, format, &made) == outOfScope && made == NULL, "PMBeginDocument");
    check(beginPage(&thing, frame) == outOfScope && endPage(&thing) == outOfScope && endDocument(&thing) == outOfScope, "the print loop with no session");
    made = &thing;
    check(printDialogInit(settings, &made) == outOfScope && made == NULL, "PMPrintDialogInit");
    check(begin() == 0, "PMBegin");
    flag = 1;
    check(printDialog(settings, format, &flag) == 0 && flag == 0 && printDialog(format, format, &flag) == invalidSettings, "PMPrintDialog after PMBegin");
    flag = 1;
    check(pageSetupDialog(format, &flag) == 0 && flag == 0 && pageSetupDialog(settings, &flag) == invalidPageFormat, "PMPageSetupDialog after PMBegin");
    made = &thing;
    check(beginDocument(settings, format, &made) == noDefaultPrinter && made == NULL, "PMBeginDocument after PMBegin");
    check(beginPage(&thing, frame) == invalidParameter && endPage(NULL) == invalidParameter && endDocument(&thing) == invalidParameter,
          "the print loop with no printing context");
    made = &thing;
    check(printDialogInit(settings, &made) == notImplemented && made == NULL, "PMPrintDialogInit after PMBegin");
    check(end() == 0 && printDialog(settings, format, &flag) == outOfScope, "PMEnd");
    check(release(session) == 0 && release(settings) == 0 && release(format) == 0, "PMRelease");

    // Nothing given as a dialog is one.
    int32_t (*getDialogPtr)(void *, void **) = find("PMGetDialogPtr"), (*getItemProc)(void *, void **) = find("PMGetItemProc");
    int32_t (*setItemProc)(void *, void *) = find("PMSetItemProc"), (*setModalFilterProc)(void *, void *) = find("PMSetModalFilterProc");
    int32_t (*getAccepted)(void *, uint8_t *) = find("PMGetDialogAccepted"), (*setAccepted)(void *, uint8_t) = find("PMSetDialogAccepted");
    int32_t (*getDone)(void *, uint8_t *) = find("PMGetDialogDone"), (*setDone)(void *, uint8_t) = find("PMSetDialogDone");
    made = &thing;
    check(getDialogPtr(&thing, &made) == invalidObject && made == NULL, "PMGetDialogPtr");
    made = &thing;
    check(getItemProc(&thing, &made) == invalidObject && made == NULL && setItemProc(&thing, item) == invalidObject
          && setModalFilterProc(&thing, NULL) == invalidObject, "a dialog's procedures");
    flag = 1;
    check(getAccepted(&thing, &flag) == invalidObject && flag == 0 && setAccepted(&thing, 1) == invalidObject, "PMGetDialogAccepted, PMSetDialogAccepted");
    flag = 1;
    check(getDone(&thing, &flag) == invalidObject && flag == 0 && setDone(&thing, 1) == invalidObject, "PMGetDialogDone, PMSetDialogDone");

    // Universal procedure pointers are their procedures.
    void *(*newItem)(void *) = find("NewPMItemUPP"), *(*newPrintInit)(void *) = find("NewPMPrintDialogInitUPP");
    void *(*newSetupInit)(void *) = find("NewPMPageSetupDialogInitUPP"), *(*newSheetDone)(void *) = find("NewPMSheetDoneUPP");
    void (*invokeItem)(void *, short, void *) = find("InvokePMItemUPP"), (*invokePrintInit)(void *, void **, void *) = find("InvokePMPrintDialogInitUPP");
    void (*invokeSetupInit)(void *, void **, void *) = find("InvokePMPageSetupDialogInitUPP");
    void (*invokeSheetDone)(void *, void *, uint8_t, void *) = find("InvokePMSheetDoneUPP");
    void (*disposeItem)(void *) = find("DisposePMItemUPP"), (*disposePrintInit)(void *) = find("DisposePMPrintDialogInitUPP");
    void (*disposeSetupInit)(void *) = find("DisposePMPageSetupDialogInitUPP"), (*disposeSheetDone)(void *) = find("DisposePMSheetDoneUPP");
    void *itemUPP = newItem(item), *printInitUPP = newPrintInit(dialogInit), *setupInitUPP = newSetupInit(dialogInit), *sheetDoneUPP = newSheetDone(sheetDone);
    check(itemUPP == (void *)item && printInitUPP == (void *)dialogInit && setupInitUPP == (void *)dialogInit && sheetDoneUPP == (void *)sheetDone,
          "the procedure pointers");
    invokeItem(&thing, 3, itemUPP);
    check(calls == 1, "InvokePMItemUPP");
    invokePrintInit(&thing, &made, printInitUPP);
    invokeSetupInit(&thing, &made, setupInitUPP);
    check(calls == 21, "InvokePMPrintDialogInitUPP, InvokePMPageSetupDialogInitUPP");
    invokeSheetDone(&thing, &thing, 1, sheetDoneUPP);
    check(calls == 121, "InvokePMSheetDoneUPP");
    invokeItem(&thing, 3, NULL);
    invokeSheetDone(&thing, &thing, 1, NULL);
    check(calls == 121, "invoking no procedure");
    disposeItem(itemUPP);
    disposePrintInit(printInitUPP);
    disposeSetupInit(setupInitUPP);
    disposeSheetDone(sheetDoneUPP);

    if (failures) return 1;
    printf("Print: the printing dialogs passed\n");
    return 0;
}
