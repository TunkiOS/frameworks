// Opens the 32-bit Linux NavigationServices as a loader would, by its path,
// and calls Navigation Services: the defaults for a dialog's options, the
// dialogs that give a reply, the alerts, and the dialog references, which a
// program can make, configure and run. The alerts and the Open, Save and
// Choose a Folder dialogs, the choosers of a volume and of any object and the
// New Folder dialog are shown, and keys posted ahead of each answer it: the
// file dialogs look in a folder made for them.
#include <dlfcn.h>
#include <fcntl.h>
#include <signal.h>
#include <unistd.h>
#include <sys/stat.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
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

// The last check made, which the alarm names when a dialog after it is never answered.
static const char *lastCheck = "the start";

static void timedOut(int signal) {
    static const char text[] = "FAIL a dialog was never answered, after: ";
    (void)signal;
    if (write(1, text, sizeof text - 1) < 0 || write(1, lastCheck, strlen(lastCheck)) < 0 || write(1, "\n", 1) < 0) _exit(1);
    _exit(1);
}

// A crash says which check it came after, and fails the test.
static void crashed(int signal) {
    static const char text[] = "FAIL a crash, after: ";
    (void)signal;
    if (write(1, text, sizeof text - 1) < 0 || write(1, lastCheck, strlen(lastCheck)) < 0 || write(1, "\n", 1) < 0) _exit(1);
    _exit(1);
}

static void check(int passed, const char *what) {
    lastCheck = what;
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
static int cancelAtStart;
// What the procedure made of a file dialog's own messages: the idle events it had, the control message it sends
// from one, the items in the selections it heard of, what kind of descriptor a new place came as, and whether
// the dialog it hears from has a window.
static int idleCount, controlAtIdle, selectedTotal, expectsWindow = 1;
static uint32_t locationType;
static void *(*dialogWindow)(void *);
static OSErr (*countListItems)(const AEDesc *, long *);

// The Apple Event Manager's and the File Manager's, for what a reply's selection holds.
static OSErr (*getNthPtr)(const AEDesc *, long, uint32_t, uint32_t *, uint32_t *, void *, long, long *);
static OSErr (*specMakeRef)(const void *, void *);
static int32_t (*refMakePath)(const void *, uint8_t *, uint32_t);

// The path of an item of a reply's selection, counted from 1, that is an FSSpec or an FSRef: empty if there is no
// such item, or it is of another type or size, or names nothing.
static const char *itemPath(const NavReplyRecord *reply, long index, uint32_t type) {
    static char path[1024];
    uint8_t data[80], reference[80];
    uint32_t keyword = 0, actualType = 0;
    long size = 0;
    path[0] = 0;
    if (getNthPtr(&reply->selection, index, type, &keyword, &actualType, data, sizeof data, &size) != 0 || actualType != type) return path;
    if (type == 'fss ') {
        if (size != 70 || specMakeRef(data, reference) != 0) return path;
    } else {
        if (size != 80) return path;
        memcpy(reference, data, sizeof reference);
    }
    if (refMakePath(reference, (uint8_t *)path, sizeof path) != 0) path[0] = 0;
    return path;
}

static int endsWith(const char *text, const char *end) {
    size_t length = strlen(text), endLength = strlen(end);
    return length >= endLength && strcmp(text + length - endLength, end) == 0;
}

// Whether the first item of a reply's selection is at a path with an ending; says what it is when it isn't.
static int pathEnds(const NavReplyRecord *reply, uint32_t type, const char *end) {
    const char *path = itemPath(reply, 1, type);
    if (endsWith(path, end)) return 1;
    printf("the reply is %s, its selection's type '%.4s' and its first item at \"%s\", not \"%s\"\n",
           reply->validRecord ? "valid" : "not valid", (const char *)&reply->selection.descriptorType, path, end);
    return 0;
}

// A filter function that refuses one name, and counts what it was asked: every call, those with the list's mode,
// the program's value and an item said to be visible, and those about a folder.
static OSErr (*descData)(const AEDesc *, void *, long);
static const char *refusedName = "";
static int filterCalls, filterRight, filterFolders;

static uint8_t refuse(AEDesc *item, void *info, void *data, int16_t mode) {
    uint8_t bytes[80] = { 0 };
    char path[1024] = "";
    const char *name = "";
    filterCalls++;
    if (mode == 0 && data == &filterCalls && ((uint8_t *)info)[3] == 1) filterRight++;
    if (((uint8_t *)info)[2]) filterFolders++;
    if (item->descriptorType == 'fss ' && descData(item, bytes, 70) == 0) {
        // An FSSpec's name is a Pascal string at 6.
        memcpy(path, bytes + 7, bytes[6]);
        path[bytes[6]] = 0;
        name = path;
    } else if (item->descriptorType == 'fsrf' && descData(item, bytes, 80) == 0 && refMakePath(bytes, (uint8_t *)path, sizeof path) == 0) {
        name = strrchr(path, '/') ? strrchr(path, '/') + 1 : path;
    }
    return strcmp(name, refusedName) != 0;
}

static void makeFile(const char *folder, const char *name) {
    char path[1024];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    int file = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (file >= 0) close(file);
}

// What the procedure asks of a file dialog's window from its idle events, a step at each, and how many of the
// steps went as they should.
static int script, scriptStep, scriptRight;
static OSErr (*disposeDescriptor)(AEDesc *);

static void runScript(void *context) {
    if (script == 1 && scriptStep == 0) {
        // An Open dialog with a row selected: its place and selection are read, changed and put back, a folder
        // is made, and the default button is blocked, so that the kNavCtlAccept that follows leaves it up.
        AEDesc shown = { 'null', NULL }, selected = { 'null', NULL }, none = { 'null', NULL };
        uint8_t previewShowing = 7, name[256];
        uint32_t blocked = 1;
        long count = -1, noneCount = -1;
        // Each step is taken whatever the one before it did, and the first that went wrong is named.
        int steps[] = {
            customControl(context, 7, &shown) == 0 && shown.descriptorType == 'fss ',
            customControl(context, 9, &selected) == 0 && countListItems(&selected, &count) == 0 && count == 1,
            customControl(context, 17, &previewShowing) == 0 && previewShowing == 0,
            customControl(context, 10, NULL) == 0,
            customControl(context, 9, &none) == 0 && countListItems(&none, &noneCount) == 0 && noneCount == 0,
            customControl(context, 27, NULL) == 0,
            customControl(context, 8, &shown) == 0,
            customControl(context, 14, "\006made-3") == 0,
            customControl(context, 8, &shown) == 0,
            customControl(context, 29, NULL) == 0,
            customControl(context, 26, NULL) == 0,
            customControl(context, 10, &selected) == 0,
            customControl(context, 11, NULL) == 0,
            customControl(context, 28, &blocked) == 0,
            customControl(context, 23, name) == messageFailed,
            customControl(context, 8, NULL) == messageFailed,
            customControl(context, 99, NULL) == messageFailed,
        };
        int right = 1;
        for (unsigned step = 0; step < sizeof steps / sizeof steps[0]; step++) {
            if (!steps[step] && right) printf("step %u of the Open dialog's control messages went wrong\n", step);
            right = right && steps[step];
        }
        disposeDescriptor(&shown);
        disposeDescriptor(&selected);
        disposeDescriptor(&none);
        scriptRight += right;
        scriptStep = 1;
        customControl(context, 16, NULL);
    } else if (script == 1 && scriptStep == 1) {
        // Still up: with nothing blocked, kNavCtlAccept opens the selection.
        uint32_t blocked = 0;
        scriptRight += customControl(context, 28, &blocked) == 0;
        scriptStep = 2;
        customControl(context, 16, NULL);
    } else if (script == 1) {
        // Nothing the script asked for ended the dialog: it is canceled, and its check fails.
        customControl(context, 15, NULL);
    } else if (script == 2 && scriptStep == 1) {
        customControl(context, 15, NULL);
    } else if (script == 2 && scriptStep == 0) {
        // A Save dialog: the name in its field is read, set and selected, and then saved under.
        uint8_t name[256] = { 0 }, newName[256] = { 0 }, title[256] = { 0 };
        int16_t selection[2] = { 0, 3 };
        void (*windowTitle)(void *, uint8_t *) = find("GetWTitle");
        void *window = dialogWindow(context);
        if (windowTitle != NULL && window != NULL) windowTitle(window, title);
        int steps[] = {
            customControl(context, 23, name) == 0 && name[0] == 7 && memcmp(name + 1, "delta-1", 7) == 0,
            customControl(context, 24, "\006zeta-9") == 0,
            customControl(context, 25, selection) == 0,
            customControl(context, 23, newName) == 0 && newName[0] == 6 && memcmp(newName + 1, "zeta-9", 6) == 0,
            // The window has the options' title.
            title[0] == 4 && memcmp(title + 1, "Keep", 4) == 0,
        };
        int right = 1;
        for (unsigned step = 0; step < sizeof steps / sizeof steps[0]; step++) {
            if (!steps[step] && right) printf("step %u of the Save dialog's control messages went wrong\n", step);
            right = right && steps[step];
        }
        if (!right) printf("the Save dialog's name was %d characters, \"%.*s\", and then %d, \"%.*s\"\n", name[0], name[0], name + 1,
                           newName[0], newName[0], newName + 1);
        scriptRight += right;
        scriptStep = 1;
        customControl(context, 16, NULL);
    }
}

// A program with items of its own: it asks for a customization area of a size when it is first offered one,
// takes what the dialog then offers, and at the start adds an item list to the area.
static int customizeHeard, customizeCalls, customWidth, customHeight, customRight;
static int16_t customOffered[4][4], customAtStart[4], customBox[4];
static uint16_t customFirst;
static int16_t customCountBefore, customCountAfter;

static void customEvents(int32_t message, NavCBRec *record, void *data) {
    if (message == 1) {
        if (customizeCalls < 4) memcpy(customOffered[customizeCalls], record->customRect, sizeof record->customRect);
        customizeCalls++;
        if (record->customRect[2] == 0 && record->customRect[3] == 0 && customWidth > 0) {
            record->customRect[2] = record->customRect[0] + customHeight;
            record->customRect[3] = record->customRect[1] + customWidth;
        }
    } else if (message == 2) {
        void *(*dialogOf)(void *) = find("GetDialogFromWindow");
        int16_t (*countItems)(void *) = find("CountDITL");
        void (*getItem)(void *, int16_t, int16_t *, void **, int16_t *) = find("GetDialogItem");
        void **(*newHandle)(long) = find("NewHandle");
        void (*disposeHandle)(void **) = find("DisposeHandle");
        // A 'DITL' of one check box, "Keep", four down from the area's top left.
        static const uint8_t list[] = { 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 24, 0, 120, 5, 4, 'K', 'e', 'e', 'p' };
        memcpy(customAtStart, record->customRect, sizeof customAtStart);
        if (dialogOf == NULL || countItems == NULL || getItem == NULL || newHandle == NULL || disposeHandle == NULL) return;
        void *dialog = dialogOf(record->window), **items = newHandle(sizeof list), *control = NULL;
        int16_t type = -1;
        if (dialog == NULL || items == NULL) return;
        // A check box of the program's own, made in the window under the list's item.
        void *(*newControl)(void *, const int16_t *, const uint8_t *, int, int, int, int, int, long) = find("NewControl");
        uint8_t (*controlVisible)(void *) = find("IsControlVisible");
        int16_t place[4] = { record->customRect[0] + 30, record->customRect[1], record->customRect[0] + 50, record->customRect[1] + 120 };
        void *made = newControl != NULL ? newControl(record->window, place, (const uint8_t *)"\004More", 1, 0, 0, 1, 1, 0) : NULL;
        memcpy(*items, list, sizeof list);
        int steps[] = {
            customControl(record->context, 20, &customFirst) == 0,
            (customCountBefore = countItems(dialog)) > 0,
            customControl(record->context, 19, items) == (customWidth > 0 ? 0 : messageFailed),
            (customCountAfter = countItems(dialog)) > 0,
            customControl(record->context, 19, NULL) == messageFailed,
            customControl(record->context, 18, NULL) == messageFailed,
            // What isn't a control of the dialog's window is not taken; one the program made there is, and
            // is shown.
            customControl(record->context, 18, &control) == messageFailed,
            made != NULL && customControl(record->context, 18, made) == (customWidth > 0 ? 0 : messageFailed),
            made != NULL && customControl(record->context, 18, made) == (customWidth > 0 ? 0 : messageFailed),
            made != NULL && controlVisible != NULL && controlVisible(made) == 1,
        };
        customRight = 1;
        for (unsigned step = 0; step < sizeof steps / sizeof steps[0]; step++) {
            if (!steps[step] && customRight) printf("step %u of the customization area's control messages went wrong\n", step);
            customRight = customRight && steps[step];
        }
        if (customCountAfter > customCountBefore) getItem(dialog, customCountAfter, &type, &control, customBox);
        customRight = customRight && (customWidth > 0 ? (type & 0x7F) == 5 : 1);
        disposeHandle(items);
    } else if (message == 0) {
        customControl(record->context, 15, NULL);
    }
    (void)data;
}

// A program that draws previews: it is called with the file selected, in a list, and the preview area.
static int previewCalls, previewRight;
static int16_t previewArea[4];
static uint8_t previewShowing;

static uint8_t drawsPreview(NavCBRec *record, void *data) {
    long count = 0, size = 0;
    uint32_t keyword = 0, type = 0;
    uint8_t spec[70] = { 0 };
    previewCalls++;
    memcpy(previewArea, record->previewRect, sizeof previewArea);
    previewShowing = 0;
    previewRight = record->version == 1 && record->window != NULL && data == (void *)&previewCalls && record->eventDataParms != NULL
        && countListItems(record->eventDataParms, &count) == 0 && count == 1
        && getNthPtr(record->eventDataParms, 1, 'fss ', &keyword, &type, spec, sizeof spec, &size) == 0
        && memcmp(spec + 6, "\005alpha", 6) == 0
        && customControl(record->context, 17, &previewShowing) == 0;
    return 1;
}

static void events(int32_t message, NavCBRec *record, void *data) {
    if (message == 1) {
        // kNavCBCustomize: this program has no items of its own, and leaves the rectangle as it is.
        customizeHeard += record->customRect[2] == 0 && record->customRect[3] == 0 && record->window == NULL;
        return;
    }
    if (message == 0) {
        // An event, here an idle one: what the procedure asks of the dialog now is done.
        idleCount++;
        if (script) runScript(record->context);
        if (controlAtIdle) controlResult = customControl(record->context, controlAtIdle, NULL);
        return;
    }
    if (heardCount < 8) heard[heardCount++] = message;
    void *window = dialogWindow != NULL ? dialogWindow(record->context) : NULL;
    if (record->version == 1 && (expectedDialog != NULL ? record->context == expectedDialog : record->context != NULL)
        && record->window == window && (window != NULL) == expectsWindow && data == (void *)&heardCount
        && record->userAction == (message == 12 ? expectedAction : record->userAction)) recordsRight++;
    long selected = 0;
    if (message == 7 && countListItems != NULL && countListItems(record->eventDataParms, &selected) == 0) selectedTotal += selected;
    if (message == 5 && record->eventDataParms != NULL) locationType = ((AEDesc *)record->eventDataParms)->descriptorType;
    if (message == 2) {
        sortResult = customControl(record->context, 8, NULL);
        if (terminateAtStart) controlResult = customControl(record->context, 30, NULL);
        if (cancelAtStart) controlResult = customControl(record->context, 15, NULL);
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

    // A dialog that is shown waits for a key: Return presses the default button and Escape the Cancel button. The
    // keys that answer a dialog are posted ahead of it, and an Escape after them, so that a dialog the keys didn't
    // end is canceled, and fails its check, and doesn't wait for ever; what is left is flushed before the next
    // one's keys. The alarm ends a dialog that no key reaches.
    signal(SIGALRM, timedOut);
    signal(SIGSEGV, crashed);
    alarm(480);
    setvbuf(stdout, NULL, _IONBF, 0);
    int16_t (*postEvent)(uint16_t, uint32_t) = find("PostEvent");
    void (*flushEvents)(uint16_t, uint16_t) = find("FlushEvents");
    enum { keyDown = 3, returnKey = 0x240D, escapeKey = 0x351B, downKey = 0x7D1F, everyEvent = 0xFFFF };
    if (postEvent == NULL || flushEvents == NULL) return 1;

    // The dialogs that give a reply, canceled.
    OSErr (*getFile)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *, void *, void *) = find("NavGetFile");
    OSErr (*putFile)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, uint32_t, uint32_t, void *) = find("NavPutFile");
    OSErr (*chooseFolder)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *) = find("NavChooseFolder");
    OSErr (*newFolder)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *) = find("NavNewFolder");
    OSErr (*disposeReply)(NavReplyRecord *) = find("NavDisposeReply"), (*completeSave)(NavReplyRecord *, uint32_t) = find("NavCompleteSave");
    OSErr (*translateFile)(NavReplyRecord *, uint32_t) = find("NavTranslateFile");
    NavReplyRecord reply;
    customControl = find("NavCustomControl");
    dialogWindow = find("NavDialogGetWindow");
    countListItems = find("AECountItems");
    disposeDescriptor = find("AEDisposeDesc");
    memset(&reply, 0x55, sizeof reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(getFile(NULL, &reply, &options, events, NULL, NULL, NULL, &heardCount) == userCanceled && reply.version == 2 && reply.validRecord == 0
          && reply.replacing == 0 && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL && reply.saveFileName == NULL
          && reply.reserved[224] == 0 && heardCount == 4 && heard[0] == 2 && heard[1] == 10 && heard[2] == 12 && heard[3] == 3
          && recordsRight == 4 && getFile(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL) == -50, "NavGetFile");
    heardCount = 0;
    recordsRight = 0;
    check(completeSave(&reply, 0) == 0 && translateFile(&reply, 0) == 0 && completeSave(NULL, 0) == -50 && translateFile(NULL, 0) == -50,
          "NavCompleteSave, NavTranslateFile");
    check(disposeReply(&reply) == 0 && reply.validRecord == 0 && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL
          && disposeReply(NULL) == -50, "NavDisposeReply");
    memset(&reply, 0x55, sizeof reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(putFile(NULL, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == userCanceled && reply.validRecord == 0, "NavPutFile");
    memset(&reply, 0x55, sizeof reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(chooseFolder(NULL, &reply, NULL, NULL, NULL, NULL) == userCanceled && reply.validRecord == 0 && reply.version == 2, "NavChooseFolder");
    memset(&reply, 0x55, sizeof reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(newFolder(NULL, &reply, NULL, NULL, NULL) == userCanceled && reply.validRecord == 0, "NavNewFolder");

    // The alerts are shown.
    OSErr (*askSaveChanges)(NavDialogOptions *, uint32_t, uint32_t *, void *, void *) = find("NavAskSaveChanges");
    OSErr (*askDiscardChanges)(NavDialogOptions *, uint32_t *, void *, void *) = find("NavAskDiscardChanges");
    OSErr (*customAskSaveChanges)(NavDialogOptions *, uint32_t *, void *, void *) = find("NavCustomAskSaveChanges");
    uint32_t answer = 7;
    memcpy(options.savedFileName, "\006Letter", 7);
    memcpy(options.message, "\013Save it now?", 14);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(askSaveChanges(&options, 1, &answer, NULL, NULL) == 0 && answer == 1 && askSaveChanges(&options, 1, NULL, NULL, NULL) == -50,
          "NavAskSaveChanges, saved");
    answer = 7;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(askSaveChanges(&options, 2, &answer, NULL, NULL) == 0 && answer == 2, "NavAskSaveChanges, canceled");
    answer = 7;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(askDiscardChanges(&options, &answer, NULL, NULL) == 0 && answer == 1, "NavAskDiscardChanges, discarded");
    answer = 7;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(askDiscardChanges(&options, &answer, NULL, NULL) == 0 && answer == 2, "NavAskDiscardChanges, canceled");
    answer = 7;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(customAskSaveChanges(&options, &answer, NULL, NULL) == 0 && answer == 1, "NavCustomAskSaveChanges");
    answer = 7;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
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
    void *opening = NULL;
    check(createGetFile(&creation, NULL, events, NULL, NULL, &heardCount, &opening) == 0 && opening != NULL
          && createGetFile(&creation, NULL, NULL, NULL, NULL, NULL, NULL) == -50, "NavCreateGetFileDialog");
    check(userAction(opening) == 0 && getWindow(opening) == NULL && customControl(opening, 30, NULL) == wrongState, "a dialog before it runs");
    expectedDialog = opening;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    // The procedure hears the dialog start, its Cancel button, the user's action and the end.
    check(run(opening) == 0 && heardCount == 4 && heard[0] == 2 && heard[1] == 10 && heard[2] == 12 && heard[3] == 3 && recordsRight == 4
          && sortResult == messageFailed && getWindow(opening) == NULL, "NavDialogRun");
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

    // One that cancels the run itself leaves a canceled dialog, which is never shown.
    heardCount = 0;
    cancelAtStart = 1;
    controlResult = 7;
    check(run(opening) == 0 && heardCount == 3 && heard[1] == 12 && controlResult == 0 && userAction(opening) == 1,
          "kNavCtlCancel from the event procedure");
    cancelAtStart = 0;

    // Disposing of a dialog from its event procedure ends what it hears.
    heardCount = 0;
    disposeAtUserAction = 1;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(run(opening) == 0 && heardCount == 3 && heard[1] == 10 && heard[2] == 12 && run(opening) == -50 && userAction(opening) == 0,
          "NavDialogDispose while running");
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
        flushEvents(everyEvent, 0);
        postEvent(keyDown, escapeKey);
        postEvent(keyDown, escapeKey);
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
        flushEvents(everyEvent, 0);
        postEvent(keyDown, escapeKey);
        postEvent(keyDown, escapeKey);
        check(run(discarding) == 0 && userAction(discarding) == 1 && getReply(discarding, &reply) == wrongState, "a Discard Changes alert, canceled");
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
        memset(&reply, 0x55, sizeof reply);
        check(run(discarding) == 0 && userAction(discarding) == 8 && getReply(discarding, &reply) == 0 && reply.validRecord == 1
              && reply.selection.descriptorType == 'null' && reply.selection.dataHandle == NULL, "a Discard Changes alert, discarded");
        dialogDispose(discarding);

        // A Save Changes alert, whose event procedure hears the button; one it ends at the start is never shown.
        void *saveAlert = NULL;
        check(createAskSave(&creation, 1, events, &heardCount, &saveAlert) == 0 && saveAlert != NULL, "NavCreateAskSaveChangesDialog");
        expectedDialog = saveAlert;
        expectsWindow = 0;
        heardCount = 0;
        recordsRight = 0;
        expectedAction = 6;
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
        check(run(saveAlert) == 0 && heardCount == 3 && heard[0] == 2 && heard[1] == 12 && heard[2] == 3 && recordsRight == 3
              && userAction(saveAlert) == 6, "a Save Changes alert, saved");
        expectedAction = 1;
        heardCount = 0;
        terminateAtStart = 1;
        check(run(saveAlert) == 0 && heardCount == 2 && userAction(saveAlert) == 0, "a Save Changes alert ended by the program");
        terminateAtStart = 0;
        expectsWindow = 1;
        dialogDispose(saveAlert);

        // The Review Changes alert: its default button reviews.
        int32_t (*createAskReview)(const NavDialogCreationOptions *, uint32_t, void *, void *, void **) = find("NavCreateAskReviewDocumentsDialog");
        void *reviewing = NULL;
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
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

    // The file dialogs, in a folder of their own: two files, and a folder with a file in it. It is in memory,
    // where qemu can list a folder for a 32-bit program.
    char folder[] = "/dev/shm/navigation-XXXXXX", inner[64];
    int32_t (*pathMakeRef)(const char *, void *, uint8_t *) = find("FSPathMakeRef");
    OSErr (*createDesc)(uint32_t, const void *, long, AEDesc *) = find("AECreateDesc"), (*disposeDesc)(AEDesc *) = find("AEDisposeDesc");
    OSErr (*countItems)(const AEDesc *, long *) = find("AECountItems");
    OSErr (*chooseFile)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *, void *, void *) = find("NavChooseFile");
    uint8_t (*stringBytes)(const void *, char *, long, uint32_t) = find("CFStringGetCString");
    getNthPtr = find("AEGetNthPtr");
    specMakeRef = find("FSpMakeFSRef");
    refMakePath = find("FSRefMakePath");
    if (failures || mkdtemp(folder) == NULL) {
        printf("FAIL the file dialogs' folder\n");
        return 1;
    }
    const char *folderName = strrchr(folder, '/');
    makeFile(folder, "alpha");
    makeFile(folder, "beta");
    snprintf(inner, sizeof inner, "%s/folder", folder);
    mkdir(inner, 0755);
    makeFile(inner, "inner");
    uint8_t folderReference[80];
    AEDesc place = { 'null', NULL };
    check(pathMakeRef(folder, folderReference, NULL) == 0 && createDesc('fsrf', folderReference, sizeof folderReference, &place) == 0,
          "a descriptor of the folder");
    char expected[128];
    long count = 0;
    defaultOptions(&options);

    // An Open dialog: a typed character selects the first name at or after it, and Return opens it.
    memset(&reply, 0x55, sizeof reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'b');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/beta", folderName);
    check(getFile(&place, &reply, &options, NULL, NULL, NULL, NULL, NULL) == 0 && reply.validRecord == 1 && reply.replacing == 0
          && reply.version == 2 && countItems(&reply.selection, &count) == 0 && count == 1 && pathEnds(&reply, 'fss ', expected),
          "NavGetFile opens a file");
    check(disposeReply(&reply) == 0 && reply.selection.descriptorType == 'null', "NavDisposeReply after an Open dialog");

    // Return on a folder shows what's in it, and the down arrow selects the first row there.
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'f');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, downKey);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/folder/inner", folderName);
    check(getFile(&place, &reply, &options, NULL, NULL, NULL, NULL, NULL) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected), "NavGetFile opens a folder first");
    disposeReply(&reply);

    // With nothing selected Return does nothing. A file with no type is listed whatever the types asked for.
    struct { uint32_t signature; int16_t reserved, count; uint32_t types[1]; } typeList = { 'ttxt', 0, 1, { 'TEXT' } };
    void *typeListPointer = &typeList;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, 'a');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/alpha", folderName);
    check(getFile(&place, &reply, &options, NULL, NULL, NULL, &typeListPointer, NULL) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected), "NavGetFile with a type list");
    disposeReply(&reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'a');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(chooseFile(&place, &reply, &options, NULL, NULL, NULL, NULL, NULL) == 0 && reply.validRecord == 1
          && countItems(&reply.selection, &count) == 0 && count == 1 && pathEnds(&reply, 'fss ', expected), "NavChooseFile");
    disposeReply(&reply);

    // A folder chooser answers the folder it is looking at, or the one selected in it.
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(chooseFolder(&place, &reply, &options, NULL, NULL, NULL) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', folderName), "NavChooseFolder chooses where it is");
    disposeReply(&reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'f');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/folder", folderName);
    check(chooseFolder(&place, &reply, &options, NULL, NULL, NULL) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected), "NavChooseFolder chooses the selected folder");
    disposeReply(&reply);

    // A filter function is asked about each file and folder, and what it refuses is dimmed: the arrow passes it,
    // and typing its name doesn't select it. The older calls give it FSSpecs, a dialog reference FSRefs.
    descData = find("AEGetDescData");
    if (descData == NULL) return 1;
    refusedName = "alpha";
    flushEvents(everyEvent, 0);
    postEvent(keyDown, downKey);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/beta", folderName);
    check(getFile(&place, &reply, &options, NULL, NULL, refuse, NULL, &filterCalls) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected), "NavGetFile with a filter function");
    check(filterCalls >= 3 && filterRight == filterCalls && filterFolders >= 1 && filterFolders < filterCalls, "what a filter function is asked");
    disposeReply(&reply);
    void *filtered = NULL;
    filterCalls = filterRight = filterFolders = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, downKey);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(createGetFile(&creation, NULL, NULL, NULL, refuse, &filterCalls, &filtered) == 0 && run(filtered) == 0 && userAction(filtered) == 2
          && getReply(filtered, &reply) == 0 && pathEnds(&reply, 'fsrf', expected) && filterCalls >= 3 && filterRight == filterCalls,
          "an Open dialog reference with a filter function");
    disposeReply(&reply);
    dialogDispose(filtered);
    refusedName = "folder";
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'f');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(chooseFolder(&place, &reply, &options, NULL, refuse, &filterCalls) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', folderName), "NavChooseFolder with a filter function");
    disposeReply(&reply);

    // A Save dialog names the file to save, there or not, by an FSSpec; a name that is a file's is asked about.
    uint8_t spec[80];
    uint32_t keyword = 0, itemType = 0;
    long size = 0;
    memcpy(options.savedFileName, "\005gamma", 6);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(putFile(&place, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == 0 && reply.validRecord == 1 && reply.replacing == 0
          && countItems(&reply.selection, &count) == 0 && count == 1
          && getNthPtr(&reply.selection, 1, 'fss ', &keyword, &itemType, spec, sizeof spec, &size) == 0 && itemType == 'fss ' && size == 70
          && memcmp(spec + 6, "\005gamma", 6) == 0 && specMakeRef(spec, folderReference) == -43, "NavPutFile names a new file");
    disposeReply(&reply);
    memcpy(options.savedFileName, "\005alpha", 6);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/alpha", folderName);
    check(putFile(&place, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == 0 && reply.validRecord == 1 && reply.replacing == 1
          && pathEnds(&reply, 'fss ', expected), "NavPutFile replaces a file");
    disposeReply(&reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(putFile(&place, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == userCanceled && reply.validRecord == 0,
          "NavPutFile, the replacement refused");
    options.dialogOptionFlags |= 0x10000;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(putFile(&place, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == 0 && reply.replacing == 1, "NavPutFile told not to ask");
    disposeReply(&reply);
    options.dialogOptionFlags |= 0x200;
    check(putFile(&place, &reply, &options, NULL, 'TEXT', 'ttxt', NULL) == -50, "NavPutFile asked not to resolve aliases");
    defaultOptions(&options);

    // Dialog references start where the last file dialog was, and answer with FSRefs.
    void *picking = NULL;
    check(createGetFile(&creation, NULL, events, NULL, NULL, &heardCount, &picking) == 0 && picking != NULL, "an Open dialog reference");
    expectedDialog = picking;
    expectedAction = 2;
    heardCount = 0;
    recordsRight = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, downKey);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    memset(&reply, 0x55, sizeof reply);
    selectedTotal = 0;
    // Between the start and the end it hears a row selected and the default button.
    check(run(picking) == 0 && heardCount == 5 && heard[0] == 2 && heard[1] == 7 && heard[2] == 9 && heard[3] == 12 && heard[4] == 3
          && recordsRight == 5 && selectedTotal == 1 && userAction(picking) == 2, "an Open dialog reference, opened");
    check(getReply(picking, &reply) == 0 && reply.validRecord == 1 && countItems(&reply.selection, &count) == 0 && count == 1
          && pathEnds(&reply, 'fsrf', expected), "an Open dialog reference's reply");
    disposeReply(&reply);
    expectedAction = 1;
    dialogDispose(picking);

    // An older call's procedure hears the same, its record's context being a dialog while the window is up: a
    // folder selected, the default button, nothing selected in the folder that opens, the new place as an FSSpec,
    // and the Cancel button.
    expectedDialog = NULL;
    heardCount = 0;
    recordsRight = 0;
    selectedTotal = 0;
    locationType = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'f');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    postEvent(keyDown, escapeKey);
    check(getFile(&place, &reply, &options, events, NULL, NULL, NULL, &heardCount) == userCanceled && heardCount == 8 && heard[0] == 2
          && heard[1] == 7 && heard[2] == 9 && heard[3] == 7 && heard[4] == 5 && heard[5] == 10 && heard[6] == 12 && heard[7] == 3
          && recordsRight == 8 && selectedTotal == 1 && locationType == 'fss ', "an event procedure hears of the window");

    // It has the idle events, and what it asks of the dialog from one is done: kNavCtlCancel ends it as canceled,
    // and the Cancel button isn't heard of.
    heardCount = 0;
    idleCount = 0;
    controlAtIdle = 15;
    flushEvents(everyEvent, 0);
    check(getFile(&place, &reply, &options, events, NULL, NULL, NULL, &heardCount) == userCanceled && reply.validRecord == 0
          && idleCount >= 1 && heardCount == 3 && heard[0] == 2 && heard[1] == 12 && heard[2] == 3, "kNavCtlCancel from an idle event");
    // kNavCtlAccept does what the default button does.
    heardCount = 0;
    idleCount = 0;
    controlAtIdle = 16;
    expectedAction = 2;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'a');
    snprintf(expected, sizeof expected, "%s/alpha", folderName);
    check(getFile(&place, &reply, &options, events, NULL, NULL, NULL, &heardCount) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected) && idleCount >= 1 && heardCount == 4 && heard[1] == 7 && heard[2] == 12 && heard[3] == 3,
          "kNavCtlAccept from an idle event");
    disposeReply(&reply);
    controlAtIdle = 0;
    expectedAction = 1;

    // NavCustomControl's other messages read and change what the window shows.
    struct stat scripted;
    char scriptedPath[128];
    script = 1;
    scriptStep = 0;
    scriptRight = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'b');
    snprintf(expected, sizeof expected, "%s/beta", folderName);
    snprintf(scriptedPath, sizeof scriptedPath, "%s/made-3", folder);
    check(getFile(&place, &reply, &options, events, NULL, NULL, NULL, &heardCount) == 0 && reply.validRecord == 1
          && pathEnds(&reply, 'fss ', expected) && scriptStep == 2 && scriptRight == 2
          && stat(scriptedPath, &scripted) == 0 && S_ISDIR(scripted.st_mode), "NavCustomControl in an Open dialog");
    disposeReply(&reply);
    rmdir(scriptedPath);
    NavDialogOptions savingOptions = options;
    memcpy(savingOptions.savedFileName, "\007delta-1", 8);
    memcpy(savingOptions.windowTitle, "\004Keep", 5);
    script = 2;
    scriptStep = 0;
    scriptRight = 0;
    flushEvents(everyEvent, 0);
    snprintf(expected, sizeof expected, "%s/zeta-9", folderName);
    OSErr scriptedSave = putFile(&place, &reply, &savingOptions, events, 'TEXT', 'ttxt', &heardCount);
    if (scriptedSave != 0 || scriptStep != 1 || scriptRight != 1) {
        printf("the scripted Save dialog answered %d after step %d, %d right\n", scriptedSave, scriptStep, scriptRight);
    }
    check(scriptedSave == 0 && reply.validRecord == 1 && reply.replacing == 0
          && scriptStep == 1 && scriptRight == 1 && countItems(&reply.selection, &count) == 0 && count == 1
          && getNthPtr(&reply.selection, 1, 'fss ', &keyword, &itemType, spec, sizeof spec, &size) == 0
          && memcmp(spec + 6, "\006zeta-9", 7) == 0, "NavCustomControl in a Save dialog");
    disposeReply(&reply);
    script = 0;
    heardCount = 0;

    // kNavCBCustomize: every file dialog with an event procedure asked it for a customization area before it
    // was shown, and one that left the rectangle alone was asked once a run.
    check(customizeHeard > 0, "kNavCBCustomize is heard before the window is up");
    // A program that asks for 300 by 60 is offered that again, and leaves it. Its items go in the area: after
    // the dialog's own, and as far from the area's top left as their list says.
    customWidth = 300;
    customHeight = 60;
    customizeCalls = 0;
    flushEvents(everyEvent, 0);
    OSErr customized = getFile(&place, &reply, &options, customEvents, NULL, NULL, NULL, NULL);
    int16_t *first = customOffered[0], *second = customOffered[1];
    if (customized != userCanceled || customizeCalls != 2 || !customRight) {
        printf("the customized dialog answered %d after %d offers, of %d %d %d %d and %d %d %d %d; items %d then %d, the first of its own %u\n",
               customized, customizeCalls, first[0], first[1], first[2], first[3], second[0], second[1], second[2], second[3],
               customCountBefore, customCountAfter, customFirst);
    }
    check(customized == userCanceled && customizeCalls == 2 && first[0] > 0 && first[1] > 0 && first[2] == 0 && first[3] == 0
          && second[0] == first[0] && second[1] == first[1] && second[2] == first[0] + 60 && second[3] == first[1] + 300,
          "kNavCBCustomize offers the program what it asked for");
    check(memcmp(customAtStart, second, sizeof customAtStart) == 0, "the customization area is in the record at kNavCBStart");
    check(customRight && customFirst == customCountBefore + 1 && customCountAfter == customCountBefore + 1
          && customBox[0] == first[0] + 4 && customBox[1] == first[1] && customBox[2] == first[0] + 24 && customBox[3] == first[1] + 120,
          "kNavCtlAddControlList and kNavCtlGetFirstControlID");
    // What no screen has room for is cut down, and the program is offered that.
    customWidth = 3000;
    customHeight = 2000;
    customizeCalls = 0;
    flushEvents(everyEvent, 0);
    customized = getFile(&place, &reply, &options, customEvents, NULL, NULL, NULL, NULL);
    check(customized == userCanceled && customizeCalls == 2 && second[0] == first[0] && second[1] == first[1]
          && second[2] > second[0] && second[2] < first[0] + 2000 && second[3] > second[1] && second[3] < first[1] + 3000
          && memcmp(customAtStart, second, sizeof customAtStart) == 0, "a customization area too large for the screen is cut down");
    // With no area, there is nowhere for a program's items.
    customWidth = 0;
    customizeCalls = 0;
    flushEvents(everyEvent, 0);
    customized = getFile(&place, &reply, &options, customEvents, NULL, NULL, NULL, NULL);
    check(customized == userCanceled && customizeCalls == 1 && customRight && customCountAfter == customCountBefore
          && customAtStart[2] == 0 && customAtStart[3] == 0, "a dialog with no customization area takes no items");

    // A preview procedure is called when a file is selected, with the file and the preview area, which is no
    // smaller than 145 by 118; kNavCtlIsPreviewShowing then says there is one.
    previewCalls = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'a');
    postEvent(keyDown, escapeKey);
    OSErr previewed = getFile(&place, &reply, &options, NULL, drawsPreview, NULL, NULL, &previewCalls);
    if (previewed != userCanceled || previewCalls < 1 || !previewRight) {
        printf("the dialog with a preview answered %d after %d calls, right %d, showing %d, in %d %d %d %d\n", previewed, previewCalls,
               previewRight, previewShowing, previewArea[0], previewArea[1], previewArea[2], previewArea[3]);
    }
    check(previewed == userCanceled && previewCalls >= 1 && previewRight && previewShowing == 1 && previewArea[0] > 0
          && previewArea[1] > 0 && previewArea[2] - previewArea[0] >= 118 && previewArea[3] - previewArea[1] >= 145,
          "a preview procedure draws the selected file");
    // Options that don't allow previews leave the dialog with no preview area, and the procedure uncalled.
    NavDialogOptions noPreviews = options;
    noPreviews.dialogOptionFlags &= ~0x40u;
    previewCalls = 0;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'a');
    postEvent(keyDown, escapeKey);
    check(getFile(&place, &reply, &noPreviews, NULL, drawsPreview, NULL, NULL, &previewCalls) == userCanceled && previewCalls == 0,
          "no preview procedure is called when previews aren't allowed");
    if (makeString != NULL && release != NULL && stringBytes != NULL) {
        void *first = makeString(NULL, "delta.txt", 0x08000100), *second = makeString(NULL, "epsilon", 0x08000100), *saving = NULL;
        char name[64] = "";
        creation.saveFileName = first;
        check(createPutFile(&creation, 'TEXT', 'ttxt', NULL, NULL, &saving) == 0 && saving != NULL, "a Save dialog reference");
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
        memset(&reply, 0x55, sizeof reply);
        check(run(saving) == 0 && userAction(saving) == 3 && getReply(saving, &reply) == 0 && reply.validRecord == 1 && reply.replacing == 0
              && pathEnds(&reply, 'fsrf', folderName) && reply.saveFileName != NULL
              && stringBytes(reply.saveFileName, name, sizeof name, 0x08000100) && strcmp(name, "delta.txt") == 0,
              "a Save dialog reference's reply");
        disposeReply(&reply);
        check(reply.saveFileName == NULL && getName(saving) != NULL && stringBytes(getName(saving), name, sizeof name, 0x08000100)
              && strcmp(name, "delta.txt") == 0, "a Save dialog's name after it ran");
        // The field starts with the name the program last set.
        check(setName(saving, second) == 0, "NavDialogSetSaveFileName before a run");
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
        check(run(saving) == 0 && userAction(saving) == 3 && getReply(saving, &reply) == 0 && reply.saveFileName != NULL
              && stringBytes(reply.saveFileName, name, sizeof name, 0x08000100) && strcmp(name, "epsilon") == 0,
              "a Save dialog reference run again");
        disposeReply(&reply);
        dialogDispose(saving);
        release(first);
        release(second);
        creation.saveFileName = NULL;
    }
    int32_t (*createChooseFolder)(const NavDialogCreationOptions *, void *, void *, void *, void **) = find("NavCreateChooseFolderDialog");
    void *choosing = NULL;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(createChooseFolder(&creation, NULL, NULL, NULL, &choosing) == 0 && run(choosing) == 0 && userAction(choosing) == 4
          && getReply(choosing, &reply) == 0 && pathEnds(&reply, 'fsrf', folderName), "a Choose a Folder dialog reference");
    disposeReply(&reply);
    dialogDispose(choosing);

    // The object chooser answers the selected row, a file or a folder, which Return chooses and doesn't open.
    OSErr (*chooseObject)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *) = find("NavChooseObject");
    OSErr (*chooseVolume)(AEDesc *, NavReplyRecord *, NavDialogOptions *, void *, void *, void *) = find("NavChooseVolume");
    defaultOptions(&options);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'a');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/alpha", folderName);
    check(chooseObject(&place, &reply, &options, NULL, NULL, NULL) == 0 && reply.validRecord == 1 && pathEnds(&reply, 'fss ', expected),
          "NavChooseObject chooses a file");
    disposeReply(&reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, 'f');
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/folder", folderName);
    check(chooseObject(&place, &reply, &options, NULL, NULL, NULL) == 0 && reply.validRecord == 1 && pathEnds(&reply, 'fss ', expected),
          "NavChooseObject chooses a folder");
    disposeReply(&reply);
    // With nothing selected there is nothing to choose.
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(chooseObject(&place, &reply, &options, NULL, NULL, NULL) == userCanceled && reply.validRecord == 0,
          "NavChooseObject with nothing selected");

    // The volume chooser lists the volumes, the one the default selection is on selected.
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(chooseVolume(&place, &reply, &options, NULL, NULL, NULL) == 0 && reply.validRecord == 1
          && countItems(&reply.selection, &count) == 0 && count == 1 && strcmp(itemPath(&reply, 1, 'fss '), "/") == 0, "NavChooseVolume");
    disposeReply(&reply);
    int32_t (*createChooseVolume)(const NavDialogCreationOptions *, void *, void *, void *, void **) = find("NavCreateChooseVolumeDialog");
    void *volumes = NULL;
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(createChooseVolume(&creation, NULL, NULL, NULL, &volumes) == 0 && run(volumes) == 0 && userAction(volumes) == 4
          && getReply(volumes, &reply) == 0 && strcmp(itemPath(&reply, 1, 'fsrf'), "/") == 0, "a Choose a Volume dialog reference");
    disposeReply(&reply);
    dialogDispose(volumes);

    // The New Folder dialog makes a folder of the name in its field where it is looking, and answers it; a name
    // that is taken leaves it up.
    struct stat made;
    char madePath[128];
    memcpy(options.savedFileName, "\006made-1", 7);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    snprintf(expected, sizeof expected, "%s/made-1", folderName);
    snprintf(madePath, sizeof madePath, "%s/made-1", folder);
    check(newFolder(&place, &reply, &options, NULL, NULL) == 0 && reply.validRecord == 1 && pathEnds(&reply, 'fss ', expected)
          && stat(madePath, &made) == 0 && S_ISDIR(made.st_mode), "NavNewFolder makes a folder");
    disposeReply(&reply);
    flushEvents(everyEvent, 0);
    postEvent(keyDown, returnKey);
    postEvent(keyDown, escapeKey);
    check(newFolder(&place, &reply, &options, NULL, NULL) == userCanceled && reply.validRecord == 0, "NavNewFolder with a name that is taken");
    rmdir(madePath);
    if (makeString != NULL && release != NULL) {
        // A dialog reference starts where the last dialog was looking, which is where that folder was made.
        int32_t (*createNewFolder)(const NavDialogCreationOptions *, void *, void *, void **) = find("NavCreateNewFolderDialog");
        void *name = makeString(NULL, "made-2", 0x08000100), *making = NULL;
        creation.saveFileName = name;
        flushEvents(everyEvent, 0);
        postEvent(keyDown, returnKey);
        postEvent(keyDown, escapeKey);
        snprintf(expected, sizeof expected, "%s/made-2", folderName);
        snprintf(madePath, sizeof madePath, "%s/made-2", folder);
        check(createNewFolder(&creation, NULL, NULL, &making) == 0 && run(making) == 0 && userAction(making) == 5
              && getReply(making, &reply) == 0 && reply.validRecord == 1 && pathEnds(&reply, 'fsrf', expected)
              && stat(madePath, &made) == 0 && S_ISDIR(made.st_mode), "a New Folder dialog reference");
        disposeReply(&reply);
        dialogDispose(making);
        creation.saveFileName = NULL;
        release(name);
        rmdir(madePath);
    }
    defaultOptions(&options);
    disposeDesc(&place);
    snprintf(expected, sizeof expected, "%s/inner", inner);
    unlink(expected);
    rmdir(inner);
    snprintf(expected, sizeof expected, "%s/alpha", folder);
    unlink(expected);
    snprintf(expected, sizeof expected, "%s/beta", folder);
    unlink(expected);
    rmdir(folder);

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
    invokeEvent(3, &record, &heardCount, events);
    invokeEvent(3, &record, &heardCount, NULL);
    check(heardCount == 1 && heard[0] == 3, "InvokeNavEventUPP");
    check(invokePreview(&record, &record, preview) == 1 && invokePreview(&record, &record, NULL) == 0, "InvokeNavPreviewUPP");
    check(invokeFilter(&record, NULL, NULL, 3, filter) == 0 && invokeFilter(&record, NULL, NULL, 3, NULL) == 1, "InvokeNavObjectFilterUPP");
    disposeEvent(events);

    if (failures) return 1;
    printf("NavigationServices: Navigation Services passed\n");
    return 0;
}
