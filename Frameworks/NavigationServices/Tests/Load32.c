// Opens the 32-bit Linux NavigationServices as a loader would, by its path,
// and calls Navigation Services: the defaults for a dialog's options, the
// dialogs that give a reply, the alerts, and the dialog references, which a
// program can make, configure and run. The alerts are shown, and a key
// posted ahead of each answers it. No file dialog has a window yet, so each
// ends as canceled.
#include <dlfcn.h>
#include <unistd.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef int16_t OSErr;
#pragma pack(push, 2)
typedef struct { uint32_t descriptorType; void *dataHandle; } AEDesc;
typedef struct {
    uint16_t version;
    uint8_t validRecord, replacing, isStationery, translationNeeded;
    AEDesc selection;
    int16_t keyScript;
    void *fileTranslation;
    uint32_t reserved1;
    void *saveFileName;
    uint8_t saveFileExtensionHidden, reserved2;
    char reserved[225];
} NavReplyRecord;
typedef struct {
    uint16_t version;
    uint32_t dialogOptionFlags;
    int16_t locationV, locationH;
    unsigned char clientName[256], windowTitle[256], actionButtonLabel[256], cancelButtonLabel[256], savedFileName[256], message[256];
    uint32_t preferenceKey;
    void *popupExtension;
    char reserved[494];
} NavDialogOptions;
typedef struct {
    uint16_t version;
    uint32_t optionFlags;
    int16_t locationV, locationH;
    void *clientName, *windowTitle, *actionButtonLabel, *cancelButtonLabel, *saveFileName, *message;
    uint32_t preferenceKey;
    void *popupExtension;
    uint32_t modality;
    void *parentWindow;
    char reserved[16];
} NavDialogCreationOptions;
typedef struct {
    uint16_t version;
    void *context, *window;
    int16_t customRect[4], previewRect[4];
    void *eventDataParms;
    int16_t itemHit;
    uint32_t userAction;
    char reserved[218];
} NavCBRec;
#pragma pack(pop)

enum { userCanceled = -128, wrongState = -5694, wrongClass = -5695, messageFailed = -5697 };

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
    "NavLibraryVersion", "NavGetDefaultDialogOptions", "NavGetDefaultDialogCreationOptions", "NavGetFile", "NavPutFile", "NavChooseFile",
    "NavChooseFolder", "NavChooseVolume", "NavChooseObject", "NavNewFolder", "NavAskSaveChanges", "NavCustomAskSaveChanges", "NavAskDiscardChanges",
    "NavDisposeReply", "NavTranslateFile", "NavCompleteSave", "NavCreatePreview", "NewNavEventUPP", "NewNavPreviewUPP", "NewNavObjectFilterUPP",
    "DisposeNavEventUPP", "DisposeNavPreviewUPP", "DisposeNavObjectFilterUPP", "InvokeNavEventUPP", "InvokeNavPreviewUPP", "InvokeNavObjectFilterUPP",
    "NavCreateGetFileDialog", "NavCreatePutFileDialog", "NavCreateAskReviewDocumentsDialog", "NavCreateAskSaveChangesDialog",
    "NavCreateAskDiscardChangesDialog", "NavCreateChooseFileDialog", "NavCreateChooseFolderDialog", "NavCreateChooseVolumeDialog",
    "NavCreateChooseObjectDialog", "NavCreateNewFolderDialog", "NavDialogRun", "NavDialogDispose", "NavDialogGetWindow", "NavDialogGetUserAction",
    "NavDialogGetReply", "NavDialogGetSaveFileName", "NavDialogSetSaveFileName", "NavDialogGetSaveFileExtensionHidden",
    "NavDialogSetSaveFileExtensionHidden", "NavCustomControl",
};

// What an event procedure heard, in order, and what it is to do about it.
static int32_t heard[8];
static int heardCount, recordsRight, terminateAtStart, disposeAtUserAction;
static void *expectedDialog;
static uint32_t expectedAction = 1;
static OSErr (*customControl)(void *, int32_t, void *);
static void (*dialogDispose)(void *);
static OSErr controlResult, sortResult;

static void events(int32_t message, NavCBRec *record, void *data) {
    if (heardCount < 8) heard[heardCount++] = message;
    if (record->version == 1 && record->context == expectedDialog && record->window == NULL && data == (void *)&heardCount
        && record->userAction == (message == 12 ? expectedAction : record->userAction)) recordsRight++;
    if (message == 2) {
        sortResult = customControl(record->context, 8, NULL);
        if (terminateAtStart) controlResult = customControl(record->context, 30, NULL);
    }
    if (message == 12 && disposeAtUserAction) dialogDispose(record->context);
}

static uint8_t preview(void *record, void *data) { return record != NULL && data != NULL ? 1 : 0; }
static uint8_t filter(void *item, void *info, void *data, int16_t mode) { return item != NULL && mode == 3 ? 0 : 1; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) find(exports[index]);
    check(sizeof exports / sizeof *exports == 46, "the exports' count");
    check(sizeof(NavReplyRecord) == 256 && offsetof(NavReplyRecord, selection) == 6 && offsetof(NavReplyRecord, saveFileName) == 24
          && sizeof(NavDialogOptions) == 2048 && sizeof(NavDialogCreationOptions) == 66 && offsetof(NavDialogCreationOptions, saveFileName) == 26
          && offsetof(NavDialogCreationOptions, modality) == 42 && sizeof(NavCBRec) == 254 && offsetof(NavCBRec, userAction) == 32,
          "the records' layouts");
    if (failures) return 1;

    // Versions and defaults.
    uint32_t (*libraryVersion)(void) = find("NavLibraryVersion");
    OSErr (*defaultOptions)(NavDialogOptions *) = find("NavGetDefaultDialogOptions");
    int32_t (*defaultCreationOptions)(NavDialogCreationOptions *) = find("NavGetDefaultDialogCreationOptions");
    check(libraryVersion() == 0x03008000, "NavLibraryVersion");
    NavDialogOptions options;
    memset(&options, 0x55, sizeof options);
    check(defaultOptions(&options) == 0 && options.version == 0 && options.dialogOptionFlags == 0xE4 && options.locationV == -1
          && options.locationH == -1 && options.clientName[0] == 0 && options.windowTitle[0] == 0 && options.savedFileName[0] == 0
          && options.message[0] == 0 && options.preferenceKey == 0 && options.popupExtension == NULL && options.reserved[493] == 0
          && defaultOptions(NULL) == -50, "NavGetDefaultDialogOptions");
    NavDialogCreationOptions creation;
    memset(&creation, 0x55, sizeof creation);
    check(defaultCreationOptions(&creation) == 0 && creation.version == 0 && creation.optionFlags == 0xE4 && creation.locationV == -1
          && creation.locationH == -1 && creation.clientName == NULL && creation.saveFileName == NULL && creation.message == NULL
          && creation.popupExtension == NULL && creation.modality == 2 && creation.parentWindow == NULL && creation.reserved[15] == 0
          && defaultCreationOptions(NULL) == -50, "NavGetDefaultDialogCreationOptions");

    // The dialogs that give a reply come back canceled.
    OSErr (*getFile)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *, void *, void *) = find("NavGetFile");
    OSErr (*putFile)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, uint32_t, uint32_t, void *) = find("NavPutFile");
    OSErr (*chooseFolder)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *) = find("NavChooseFolder");
    OSErr (*newFolder)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *) = find("NavNewFolder");
    OSErr (*disposeReply)(NavReplyRecord *) = find("NavDisposeReply"), (*completeSave)(NavReplyRecord *, uint32_t) = find("NavCompleteSave");
    OSErr (*translateFile)(NavReplyRecord *, uint32_t) = find("NavTranslateFile");
    NavReplyRecord reply;
    memset(&reply, 0x55, sizeof reply);
    check(getFile(NULL, &reply, &options, events, NULL, NULL, NULL, &heardCount) == userCanceled && reply.version == 2 && reply.validRecord == 0
          && reply.replacing == 0 && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL && reply.saveFileName == NULL
          && reply.reserved[224] == 0 && heardCount == 0 && getFile(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL) == -50, "NavGetFile");
    check(completeSave(&reply, 0) == 0 && translateFile(&reply, 0) == 0 && completeSave(NULL, 0) == -50 && translateFile(NULL, 0) == -50,
          "NavCompleteSave, NavTranslateFile");
    check(disposeReply(&reply) == 0 && reply.validRecord == 0 && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL
          && disposeReply(NULL) == -50, "NavDisposeReply");
    memset(&reply, 0x55, sizeof reply);
    check(putFile(NULL, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == userCanceled && reply.validRecord == 0, "NavPutFile");
    memset(&reply, 0x55, sizeof reply);
    check(chooseFolder(NULL, &reply, NULL, NULL, NULL, NULL) == userCanceled && reply.validRecord == 0 && reply.version == 2, "NavChooseFolder");
    memset(&reply, 0x55, sizeof reply);
    check(newFolder(NULL, &reply, NULL, NULL, NULL) == userCanceled && reply.validRecord == 0, "NavNewFolder");

    // The alerts are shown: Return presses the default button and Escape the Cancel button. An alert that nothing
    // answers would wait for ever, which the alarm ends.
    alarm(120);
    int16_t (*postEvent)(uint16_t, uint32_t) = find("PostEvent");
    enum { keyDown = 3, returnKey = 0x240D, escapeKey = 0x351B };
    if (postEvent == NULL) return 1;
    OSErr (*askSaveChanges)(NavDialogOptions *, uint32_t, uint32_t *, void *, void *) = find("NavAskSaveChanges");
    OSErr (*askDiscardChanges)(NavDialogOptions *, uint32_t *, void *, void *) = find("NavAskDiscardChanges");
    OSErr (*customAskSaveChanges)(NavDialogOptions *, uint32_t *, void *, void *) = find("NavCustomAskSaveChanges");
    uint32_t answer = 7;
    memcpy(options.savedFileName, "\006Letter", 7);
    memcpy(options.message, "\013Save it now?", 14);
    postEvent(keyDown, returnKey);
    check(askSaveChanges(&options, 1, &answer, NULL, NULL) == 0 && answer == 1 && askSaveChanges(&options, 1, NULL, NULL, NULL) == -50,
          "NavAskSaveChanges, saved");
    answer = 7;
    postEvent(keyDown, escapeKey);
    check(askSaveChanges(&options, 2, &answer, NULL, NULL) == 0 && answer == 2, "NavAskSaveChanges, canceled");
    answer = 7;
    postEvent(keyDown, returnKey);
    check(askDiscardChanges(&options, &answer, NULL, NULL) == 0 && answer == 1, "NavAskDiscardChanges, discarded");
    answer = 7;
    postEvent(keyDown, escapeKey);
    check(askDiscardChanges(&options, &answer, NULL, NULL) == 0 && answer == 2, "NavAskDiscardChanges, canceled");
    answer = 7;
    postEvent(keyDown, returnKey);
    check(customAskSaveChanges(&options, &answer, NULL, NULL) == 0 && answer == 1, "NavCustomAskSaveChanges");
    answer = 7;
    postEvent(keyDown, escapeKey);
    check(askSaveChanges(NULL, 0, &answer, NULL, NULL) == 0 && answer == 2, "NavAskSaveChanges with no options");

    // A dialog reference: made, run, read and disposed of.
    int32_t (*createGetFile)(const NavDialogCreationOptions *, void *, void *, void *, void *, void *, void **) = find("NavCreateGetFileDialog");
    int32_t (*createPutFile)(const NavDialogCreationOptions *, uint32_t, uint32_t, void *, void *, void **) = find("NavCreatePutFileDialog");
    int32_t (*createAskSave)(const NavDialogCreationOptions *, uint32_t, void *, void *, void **) = find("NavCreateAskSaveChangesDialog");
    int32_t (*run)(void *) = find("NavDialogRun"), (*getReply)(void *, NavReplyRecord *) = find("NavDialogGetReply");
    uint32_t (*userAction)(void *) = find("NavDialogGetUserAction");
    void *(*getWindow)(void *) = find("NavDialogGetWindow");
    dialogDispose = find("NavDialogDispose");
    customControl = find("NavCustomControl");
    void *opening = NULL;
    check(createGetFile(&creation, NULL, events, NULL, NULL, &heardCount, &opening) == 0 && opening != NULL
          && createGetFile(&creation, NULL, NULL, NULL, NULL, NULL, NULL) == -50, "NavCreateGetFileDialog");
    check(userAction(opening) == 0 && getWindow(opening) == NULL && customControl(opening, 30, NULL) == wrongState, "a dialog before it runs");
    expectedDialog = opening;
    check(run(opening) == 0 && heardCount == 3 && heard[0] == 2 && heard[1] == 12 && heard[2] == 3 && recordsRight == 3 && sortResult == messageFailed,
          "NavDialogRun");
    memset(&reply, 0x55, sizeof reply);
    check(userAction(opening) == 1 && getReply(opening, &reply) == wrongState && reply.validRecord == 0 && reply.version == 2
          && getReply(opening, NULL) == -50 && getReply(&reply, &reply) == -50, "a canceled dialog's outcome");

    // A program that ends the run itself leaves no user action.
    heardCount = 0;
    terminateAtStart = 1;
    controlResult = 7;
    check(run(opening) == 0 && heardCount == 2 && heard[0] == 2 && heard[1] == 3 && controlResult == 0 && userAction(opening) == 0,
          "kNavCtlTerminate from the event procedure");
    terminateAtStart = 0;

    // Disposing of a dialog from its event procedure ends what it hears.
    heardCount = 0;
    disposeAtUserAction = 1;
    check(run(opening) == 0 && heardCount == 2 && heard[1] == 12 && run(opening) == -50 && userAction(opening) == 0, "NavDialogDispose while running");
    disposeAtUserAction = 0;
    dialogDispose(opening);
    dialogDispose(NULL);
    check(run(NULL) == -50 && run(&reply) == -50 && customControl(&reply, 30, NULL) == -50, "what isn't a dialog");

    // A Save dialog keeps a file name, a CFString.
    void *(*makeString)(void *, const char *, uint32_t) = find("CFStringCreateWithCString");
    void (*release)(void *) = find("CFRelease");
    void *(*getName)(void *) = find("NavDialogGetSaveFileName");
    int32_t (*setName)(void *, void *) = find("NavDialogSetSaveFileName"), (*setHidden)(void *, uint8_t) = find("NavDialogSetSaveFileExtensionHidden");
    uint8_t (*getHidden)(void *) = find("NavDialogGetSaveFileExtensionHidden");
    if (makeString != NULL && release != NULL) {
        void *first = makeString(NULL, "Untitled.txt", 0x08000100), *second = makeString(NULL, "Report.txt", 0x08000100), *saving = NULL;
        creation.saveFileName = first;
        check(createPutFile(&creation, 'TEXT', 'ttxt', NULL, NULL, &saving) == 0 && saving != NULL && getName(saving) == first,
              "NavCreatePutFileDialog");
        // The dialog holds its own reference, so the name outlives the program's.
        check(setName(saving, second) == 0 && getName(saving) == second && setName(saving, second) == 0 && getName(saving) == second,
              "NavDialogSetSaveFileName");
        check(getHidden(saving) == 0 && setHidden(saving, 1) == 0 && getHidden(saving) == 1, "a Save dialog's hidden extension");
        check(run(saving) == 0 && userAction(saving) == 1, "a Save dialog with no event procedure");
        dialogDispose(saving);
        check(getName(saving) == NULL, "a disposed dialog's file name");
        release(first);
        release(second);
        creation.saveFileName = NULL;
    }
    // The Discard Changes alert is about a document, which the options must name.
    int32_t (*createAskDiscard)(const NavDialogCreationOptions *, void *, void *, void **) = find("NavCreateAskDiscardChangesDialog");
    void *discarding = NULL;
    check(createAskDiscard(&creation, NULL, NULL, &discarding) == -50 && discarding == NULL && createAskDiscard(NULL, NULL, NULL, &discarding) == -50,
          "NavCreateAskDiscardChangesDialog with no file name");
    if (makeString != NULL && release != NULL) {
        void *name = makeString(NULL, "Report.txt", 0x08000100);
        creation.saveFileName = name;
        check(createAskDiscard(&creation, NULL, NULL, &discarding) == 0 && discarding != NULL, "NavCreateAskDiscardChangesDialog");
        postEvent(keyDown, escapeKey);
        check(run(discarding) == 0 && userAction(discarding) == 1 && getReply(discarding, &reply) == wrongState, "a Discard Changes alert, canceled");
        postEvent(keyDown, returnKey);
        memset(&reply, 0x55, sizeof reply);
        check(run(discarding) == 0 && userAction(discarding) == 8 && getReply(discarding, &reply) == 0 && reply.validRecord == 1
              && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL, "a Discard Changes alert, discarded");
        dialogDispose(discarding);

        // A Save Changes alert, whose event procedure hears the button; one it ends at the start is never shown.
        void *saveAlert = NULL;
        check(createAskSave(&creation, 1, events, &heardCount, &saveAlert) == 0 && saveAlert != NULL, "NavCreateAskSaveChangesDialog");
        expectedDialog = saveAlert;
        heardCount = 0;
        recordsRight = 0;
        expectedAction = 6;
        postEvent(keyDown, returnKey);
        check(run(saveAlert) == 0 && heardCount == 3 && heard[0] == 2 && heard[1] == 12 && heard[2] == 3 && recordsRight == 3
              && userAction(saveAlert) == 6, "a Save Changes alert, saved");
        expectedAction = 1;
        heardCount = 0;
        terminateAtStart = 1;
        check(run(saveAlert) == 0 && heardCount == 2 && userAction(saveAlert) == 0, "a Save Changes alert ended by the program");
        terminateAtStart = 0;
        dialogDispose(saveAlert);

        // The Review Changes alert: its default button reviews.
        int32_t (*createAskReview)(const NavDialogCreationOptions *, uint32_t, void *, void *, void **) = find("NavCreateAskReviewDocumentsDialog");
        void *reviewing = NULL;
        postEvent(keyDown, returnKey);
        check(createAskReview(&creation, 3, NULL, NULL, &reviewing) == 0 && run(reviewing) == 0 && userAction(reviewing) == 9,
              "NavCreateAskReviewDocumentsDialog");
        dialogDispose(reviewing);
        creation.saveFileName = NULL;
        release(name);
    }
    void *asking = NULL;
    check(createAskSave(&creation, 1, NULL, NULL, &asking) == 0 && asking != NULL && getName(asking) == NULL && setName(asking, NULL) == wrongClass
          && setHidden(asking, 1) == wrongClass && getHidden(asking) == 0 && setName(NULL, NULL) == -50, "the Save dialog's calls on another dialog");
    dialogDispose(asking);

    // Universal procedure pointers are their procedures.
    void *(*newEvent)(void *) = find("NewNavEventUPP"), *(*newPreview)(void *) = find("NewNavPreviewUPP"), *(*newFilter)(void *) = find("NewNavObjectFilterUPP");
    void (*invokeEvent)(int32_t, void *, void *, void *) = find("InvokeNavEventUPP");
    uint8_t (*invokePreview)(void *, void *, void *) = find("InvokeNavPreviewUPP");
    uint8_t (*invokeFilter)(void *, void *, void *, int16_t, void *) = find("InvokeNavObjectFilterUPP");
    void (*disposeEvent)(void *) = find("DisposeNavEventUPP");
    NavCBRec record;
    memset(&record, 0, sizeof record);
    record.version = 1;
    expectedDialog = NULL;
    heardCount = 0;
    check(newEvent(events) == (void *)events && newPreview(preview) == (void *)preview && newFilter(filter) == (void *)filter, "the procedure pointers");
    invokeEvent(0, &record, &heardCount, events);
    invokeEvent(0, &record, &heardCount, NULL);
    check(heardCount == 1 && heard[0] == 0, "InvokeNavEventUPP");
    check(invokePreview(&record, &record, preview) == 1 && invokePreview(&record, &record, NULL) == 0, "InvokeNavPreviewUPP");
    check(invokeFilter(&record, NULL, NULL, 3, filter) == 0 && invokeFilter(&record, NULL, NULL, 3, NULL) == 1, "InvokeNavObjectFilterUPP");
    disposeEvent(events);

    if (failures) return 1;
    printf("NavigationServices: Navigation Services passed\n");
    return 0;
}
