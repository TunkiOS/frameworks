// Opens the 32-bit Linux Print as a loader would, by its path, and calls the
// printing dialogs and the print loop's calls of PMApplication.h. There is
// no printing system to make a session, a page format or print settings
// with, so none is valid and no dialog is shown.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

enum { invalidSession = -30879, outOfScope = -30871, invalidObject = -30896 };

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
static void sheetDone(void *session, void *window, uint8_t accepted) { if (session != NULL && window != NULL && accepted == 1) calls += 100; }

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

    // Nothing given as a session is one, and no dialog is shown.
    int32_t (*sessionPrintDialog)(void *, void *, void *, uint8_t *) = find("PMSessionPrintDialog");
    int32_t (*sessionPageSetupDialog)(void *, void *, uint8_t *) = find("PMSessionPageSetupDialog");
    int32_t (*sessionPrintDialogInit)(void *, void *, void *, void **) = find("PMSessionPrintDialogInit");
    int32_t (*sessionPrintDialogMain)(void *, void *, void *, uint8_t *, void *) = find("PMSessionPrintDialogMain");
    int32_t (*sessionUseSheets)(void *, void *, void *) = find("PMSessionUseSheets");
    int32_t (*sessionBeginDocument)(void *, void *, void *) = find("PMSessionBeginDocument"), (*sessionEndDocument)(void *) = find("PMSessionEndDocument");
    int32_t (*sessionBeginPage)(void *, void *, const double *) = find("PMSessionBeginPage"), (*sessionEndPage)(void *) = find("PMSessionEndPage");
    int32_t (*enablePresets)(void *, void *) = find("PMSessionEnablePrinterPresets"), (*disablePresets)(void *) = find("PMSessionDisablePrinterPresets");
    check(sessionPrintDialog(&thing, &thing, &thing, &flag) == invalidSession && flag == 0 && sessionPrintDialog(NULL, NULL, NULL, NULL) == invalidSession,
          "PMSessionPrintDialog");
    flag = 1;
    check(sessionPageSetupDialog(&thing, &thing, &flag) == invalidSession && flag == 0, "PMSessionPageSetupDialog");
    check(sessionPrintDialogInit(&thing, &thing, &thing, &made) == invalidSession && made == NULL, "PMSessionPrintDialogInit");
    flag = 1;
    check(sessionPrintDialogMain(&thing, &thing, &thing, &flag, dialogInit) == invalidSession && flag == 0 && calls == 0, "PMSessionPrintDialogMain");
    check(sessionUseSheets(&thing, &thing, sheetDone) == invalidSession && calls == 0, "PMSessionUseSheets");
    check(sessionBeginDocument(&thing, &thing, &thing) == invalidSession && sessionBeginPage(&thing, &thing, frame) == invalidSession
          && sessionEndPage(&thing) == invalidSession && sessionEndDocument(&thing) == invalidSession, "a session's print loop");
    check(enablePresets(&thing, NULL) == invalidSession && disablePresets(&thing) == invalidSession, "a session's printer presets");

    // The calls that go without a session are valid only after PMBegin, which nothing here has done.
    int32_t (*printDialog)(void *, void *, uint8_t *) = find("PMPrintDialog"), (*pageSetupDialog)(void *, uint8_t *) = find("PMPageSetupDialog");
    int32_t (*beginDocument)(void *, void *, void **) = find("PMBeginDocument"), (*endDocument)(void *) = find("PMEndDocument");
    int32_t (*beginPage)(void *, const double *) = find("PMBeginPage"), (*endPage)(void *) = find("PMEndPage");
    int32_t (*printDialogInit)(void *, void **) = find("PMPrintDialogInit");
    flag = 1;
    check(printDialog(&thing, &thing, &flag) == outOfScope && flag == 0, "PMPrintDialog");
    flag = 1;
    check(pageSetupDialog(&thing, &flag) == outOfScope && flag == 0, "PMPageSetupDialog");
    made = &thing;
    check(beginDocument(&thing, &thing, &made) == outOfScope && made == NULL, "PMBeginDocument");
    check(beginPage(&thing, frame) == outOfScope && endPage(&thing) == outOfScope && endDocument(&thing) == outOfScope, "the print loop with no session");
    made = &thing;
    check(printDialogInit(&thing, &made) == outOfScope && made == NULL, "PMPrintDialogInit");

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
