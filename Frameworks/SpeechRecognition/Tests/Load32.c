// Opens the 32-bit Linux SpeechRecognition as a loader would, by its path,
// and calls the Speech Recognition Manager, which has no recognizer: a
// recognition system can't be opened, and every call fails as unimplemented.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

typedef int16_t OSErr;
typedef unsigned char Boolean;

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

static void *reported;
static void callBack(void *param) { reported = param; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    OSErr (*open)(void **, uint32_t) = find("SROpenRecognitionSystem");
    OSErr (*close)(void *) = find("SRCloseRecognitionSystem");
    OSErr (*setProperty)(void *, uint32_t, const void *, long) = find("SRSetProperty");
    OSErr (*getProperty)(void *, uint32_t, void *, long *) = find("SRGetProperty");
    OSErr (*release)(void *) = find("SRReleaseObject");
    OSErr (*getReference)(void *, void **) = find("SRGetReference");
    OSErr (*newRecognizer)(void *, void **, uint32_t) = find("SRNewRecognizer");
    OSErr (*startListening)(void *) = find("SRStartListening"), (*stopListening)(void *) = find("SRStopListening");
    OSErr (*setModel)(void *, void *) = find("SRSetLanguageModel"), (*getModel)(void *, void **) = find("SRGetLanguageModel");
    OSErr (*continueRecognition)(void *) = find("SRContinueRecognition"), (*cancelRecognition)(void *) = find("SRCancelRecognition");
    OSErr (*idle)(void) = find("SRIdle");
    OSErr (*newModel)(void *, void **, const void *, long) = find("SRNewLanguageModel");
    OSErr (*newPath)(void *, void **) = find("SRNewPath");
    OSErr (*newPhrase)(void *, void **, const void *, long) = find("SRNewPhrase"), (*newWord)(void *, void **, const void *, long) = find("SRNewWord");
    OSErr (*intoHandle)(void *, void *) = find("SRPutLanguageObjectIntoHandle"), (*intoFile)(void *, short) = find("SRPutLanguageObjectIntoDataFile");
    OSErr (*fromHandle)(void *, void **, void *) = find("SRNewLanguageObjectFromHandle");
    OSErr (*fromFile)(void *, void **, short) = find("SRNewLanguageObjectFromDataFile");
    OSErr (*empty)(void *) = find("SREmptyLanguageObject"), (*change)(void *, const void *, long) = find("SRChangeLanguageObject");
    OSErr (*addObject)(void *, void *) = find("SRAddLanguageObject"), (*addText)(void *, const void *, long, long) = find("SRAddText");
    OSErr (*removeObject)(void *, void *) = find("SRRemoveLanguageObject");
    OSErr (*countItems)(void *, long *) = find("SRCountItems");
    OSErr (*getItem)(void *, void **, long) = find("SRGetIndexedItem"), (*setItem)(void *, void *, long) = find("SRSetIndexedItem");
    OSErr (*removeItem)(void *, long) = find("SRRemoveIndexedItem");
    OSErr (*drawText)(void *, const void *, long) = find("SRDrawText"), (*drawRecognized)(void *, const void *, long) = find("SRDrawRecognizedText");
    OSErr (*speakText)(void *, const void *, long) = find("SRSpeakText"), (*speakAndDraw)(void *, const void *, long) = find("SRSpeakAndDrawText");
    OSErr (*stopSpeech)(void *) = find("SRStopSpeech");
    Boolean (*speechBusy)(void *) = find("SRSpeechBusy");
    OSErr (*processBegin)(void *, Boolean) = find("SRProcessBegin"), (*processEnd)(void *, Boolean) = find("SRProcessEnd");
    void *(*newUPP)(void *) = find("NewSRCallBackUPP");
    void (*disposeUPP)(void *) = find("DisposeSRCallBackUPP"), (*invokeUPP)(void *, void *) = find("InvokeSRCallBackUPP");
    if (failures) return 1;

    // No recognition system: the reference given back is cleared.
    int thing = 0;
    void *made = &thing;
    check(open(&made, 0) == -4 && made == NULL && open(NULL, 0) == -4, "SROpenRecognitionSystem");
    check(close(NULL) == -4 && release(NULL) == -4 && idle() == -4, "SRCloseRecognitionSystem, SRReleaseObject, SRIdle");

    // The calls that give an object or a count clear it.
    long count = 7, length = 4;
    made = &thing;
    check(getReference(&thing, &made) == -4 && made == NULL, "SRGetReference");
    made = &thing;
    check(newRecognizer(&thing, &made, 0) == -4 && made == NULL, "SRNewRecognizer");
    made = &thing;
    check(getModel(&thing, &made) == -4 && made == NULL, "SRGetLanguageModel");
    made = &thing;
    check(newModel(&thing, &made, "a", 1) == -4 && made == NULL, "SRNewLanguageModel");
    made = &thing;
    check(newPath(&thing, &made) == -4 && made == NULL, "SRNewPath");
    made = &thing;
    check(newPhrase(&thing, &made, "a", 1) == -4 && made == NULL, "SRNewPhrase");
    made = &thing;
    check(newWord(&thing, &made, "a", 1) == -4 && made == NULL, "SRNewWord");
    made = &thing;
    check(fromHandle(&thing, &made, NULL) == -4 && made == NULL, "SRNewLanguageObjectFromHandle");
    made = &thing;
    check(fromFile(&thing, &made, 1) == -4 && made == NULL, "SRNewLanguageObjectFromDataFile");
    made = &thing;
    check(getItem(&thing, &made, 0) == -4 && made == NULL, "SRGetIndexedItem");
    check(countItems(&thing, &count) == -4 && count == 0 && countItems(&thing, NULL) == -4, "SRCountItems");

    // The rest only fail.
    check(setProperty(&thing, 'lkmd', &thing, 4) == -4 && getProperty(&thing, 'lkmd', &thing, &length) == -4 && length == 4, "the properties");
    check(startListening(&thing) == -4 && stopListening(&thing) == -4 && setModel(&thing, &thing) == -4 && continueRecognition(&thing) == -4
          && cancelRecognition(&thing) == -4 && processBegin(&thing, 0) == -4 && processEnd(&thing, 1) == -4, "a recognizer's calls");
    check(intoHandle(&thing, NULL) == -4 && intoFile(&thing, 1) == -4 && empty(&thing) == -4 && change(&thing, "a", 1) == -4
          && addObject(&thing, &thing) == -4 && addText(&thing, "a", 1, 0) == -4 && removeObject(&thing, &thing) == -4
          && setItem(&thing, &thing, 0) == -4 && removeItem(&thing, 0) == -4, "a language object's calls");
    check(drawText(&thing, "a", 1) == -4 && drawRecognized(&thing, "a", 1) == -4 && speakText(&thing, "a", 1) == -4
          && speakAndDraw(&thing, "a", 1) == -4 && stopSpeech(&thing) == -4 && speechBusy(&thing) == 0, "the feedback window's calls");

    void *upp = newUPP(callBack);
    check(upp == (void *)callBack, "NewSRCallBackUPP");
    invokeUPP(&thing, upp);
    check(reported == &thing, "InvokeSRCallBackUPP");
    invokeUPP(&count, NULL);
    check(reported == &thing, "InvokeSRCallBackUPP with no procedure");
    disposeUPP(upp);

    if (failures) return 1;
    printf("SpeechRecognition: the Speech Recognition Manager passed\n");
    return 0;
}
