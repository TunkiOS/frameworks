// Opens the 32-bit Linux PrintCore as a loader would, by its path, and calls
// sessions, page formats, papers, print settings and the generic printer
// through it. Core Foundation's calls are found in what it loads.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

enum {
    invalidParameter = -50, outOfScope = -30871, noDefaultPrinter = -30872, invalidSettings = -30875,
    invalidPageFormat = -30876, invalidSession = -30879, valueOutOfRange = -30877, keyNotFound = -9589,
    notImplemented = -30873, encodingUTF8 = 0x08000100,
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
    if (found == NULL) found = dlsym(RTLD_DEFAULT, name);
    if (found == NULL) {
        printf("FAIL %s: not found\n", name);
        failures++;
    }
    return found;
}

typedef struct { double top, left, bottom, right; } Edges;

static int rectIs(int32_t (*get)(void *, Edges *), void *format, double top, double left, double bottom, double right) {
    Edges rect = { -1, -1, -1, -1 };
    return get(format, &rect) == 0 && rect.top == top && rect.left == left && rect.bottom == bottom && rect.right == right;
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW | RTLD_GLOBAL);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    void *(*makeString)(void *, const char *, uint32_t) = find("CFStringCreateWithCString");
    long (*arrayCount)(void *) = find("CFArrayGetCount");
    void *(*arrayValue)(void *, long) = find("CFArrayGetValueAtIndex");
    uint8_t (*stringGet)(void *, char *, long, uint32_t) = find("CFStringGetCString");
    const uint8_t *(*dataBytes)(void *) = find("CFDataGetBytePtr");
    void (*releaseObject)(void *) = find("CFRelease");

    int32_t (*retain)(void *) = find("PMRetain"), (*release)(void *) = find("PMRelease");
    int32_t (*createSession)(void **) = find("PMCreateSession"), (*sessionError)(void *) = find("PMSessionError");
    int32_t (*sessionSetError)(void *, int32_t) = find("PMSessionSetError");
    int32_t (*createFormat)(void **) = find("PMCreatePageFormat"), (*createSettings)(void **) = find("PMCreatePrintSettings");
    int32_t (*defaultFormat)(void *, void *) = find("PMSessionDefaultPageFormat");
    int32_t (*defaultSettings)(void *, void *) = find("PMSessionDefaultPrintSettings");
    int32_t (*validateFormat)(void *, void *, uint8_t *) = find("PMSessionValidatePageFormat");
    int32_t (*validateSettings)(void *, void *, uint8_t *) = find("PMSessionValidatePrintSettings");
    int32_t (*getScale)(void *, double *) = find("PMGetScale"), (*setScale)(void *, double) = find("PMSetScale");
    int32_t (*getOrientation)(void *, uint16_t *) = find("PMGetOrientation");
    int32_t (*setOrientation)(void *, uint16_t, uint8_t) = find("PMSetOrientation");
    int32_t (*adjustedPage)(void *, Edges *) = find("PMGetAdjustedPageRect"), (*adjustedPaper)(void *, Edges *) = find("PMGetAdjustedPaperRect");
    int32_t (*unadjustedPage)(void *, Edges *) = find("PMGetUnadjustedPageRect");
    int32_t (*unadjustedPaper)(void *, Edges *) = find("PMGetUnadjustedPaperRect");
    int32_t (*getCopies)(void *, uint32_t *) = find("PMGetCopies"), (*setCopies)(void *, uint32_t, uint8_t) = find("PMSetCopies");
    int32_t (*getCollate)(void *, uint8_t *) = find("PMGetCollate");
    int32_t (*getFirst)(void *, uint32_t *) = find("PMGetFirstPage"), (*getLast)(void *, uint32_t *) = find("PMGetLastPage");
    int32_t (*setFirst)(void *, uint32_t, uint8_t) = find("PMSetFirstPage"), (*setLast)(void *, uint32_t, uint8_t) = find("PMSetLastPage");
    int32_t (*setRange)(void *, uint32_t, uint32_t) = find("PMSetPageRange");
    int32_t (*genericPrinter)(void **) = find("PMCreateGenericPrinter"), (*paperList)(void *, void **) = find("PMPrinterGetPaperList");
    int32_t (*paperWidth)(void *, double *) = find("PMPaperGetWidth"), (*paperHeight)(void *, double *) = find("PMPaperGetHeight");
    int32_t (*paperID)(void *, void **) = find("PMPaperGetID"), (*paperMargins)(void *, Edges *) = find("PMPaperGetMargins");
    int32_t (*customPaper)(void *, void *, void *, double, double, const Edges *, void **) = find("PMPaperCreateCustom");
    uint8_t (*isCustom)(void *) = find("PMPaperIsCustom");
    int32_t (*formatWithPaper)(void **, void *) = find("PMCreatePageFormatWithPMPaper"), (*formatPaper)(void *, void **) = find("PMGetPageFormatPaper");
    int32_t (*currentPrinter)(void *, void **) = find("PMSessionGetCurrentPrinter");
    int32_t (*settingsData)(void *, void **, int32_t) = find("PMPrintSettingsCreateDataRepresentation");
    int32_t (*settingsFromData)(void *, void **) = find("PMPrintSettingsCreateWithDataRepresentation");
    int32_t (*formatData)(void *, void **, int32_t) = find("PMPageFormatCreateDataRepresentation");
    int32_t (*formatFromData)(void *, void **) = find("PMPageFormatCreateWithDataRepresentation");
    int32_t (*setJobName)(void *, void *) = find("PMPrintSettingsSetJobName"), (*getJobName)(void *, void **) = find("PMPrintSettingsGetJobName");
    int32_t (*beginDocument)(void *, void *, void *) = find("PMSessionBeginCGDocumentNoDialog");
    int32_t (*endDocument)(void *) = find("PMSessionEndDocumentNoDialog");
    int32_t (*setDestination)(void *, void *, uint16_t, void *, void *) = find("PMSessionSetDestination");
    void *(*makeURL)(void *, void *, long, uint8_t) = find("CFURLCreateWithFileSystemPath");
    if (failures) return 1;

    // New objects are empty until a session fills them in.
    void *session = NULL, *format = NULL, *settings = NULL;
    check(createSession(&session) == 0 && session != NULL && createSession(NULL) == invalidParameter, "PMCreateSession");
    check(createFormat(&format) == 0 && format != NULL && createSettings(&settings) == 0 && settings != NULL, "PMCreatePageFormat, PMCreatePrintSettings");
    double number = 0;
    uint16_t orientation = 0;
    uint32_t count = 7, first = 0, last = 0;
    check(getScale(format, &number) == keyNotFound && number == 100, "the scale of an empty format");
    check(getOrientation(format, &orientation) == keyNotFound && orientation == 1, "the orientation of an empty format");
    check(getCopies(settings, &count) == keyNotFound && count == 0, "the copies of empty settings");
    check(getScale(NULL, &number) == invalidPageFormat && getScale(format, NULL) == invalidParameter && getScale(settings, &number) == invalidPageFormat,
          "PMGetScale with no format");
    check(getCopies(NULL, &count) == invalidSettings && getCopies(format, &count) == invalidSettings, "PMGetCopies with no settings");
    check(sessionError(NULL) == invalidSession && sessionError(format) == invalidSession, "PMSessionError with no session");
    check(defaultFormat(session, format) == 0 && defaultSettings(session, settings) == 0, "PMSessionDefaultPageFormat, PMSessionDefaultPrintSettings");
    check(getScale(format, &number) == 0 && number == 100 && getOrientation(format, &orientation) == 0 && orientation == 1, "the usual format");
    check(rectIs(unadjustedPaper, format, -18, -18, 774, 594) && rectIs(unadjustedPage, format, 0, 0, 734, 576), "the usual format's sheet");
    uint8_t collate = 0, changed = 9;
    check(getCopies(settings, &count) == 0 && count == 1 && getCollate(settings, &collate) == 0 && collate == 1, "the usual copies");
    check(getFirst(settings, &first) == 0 && first == 1 && getLast(settings, &last) == 0 && last == INT32_MAX, "the usual pages");

    // Pages stay inside their range, and validation repairs a count of no copies.
    check(setFirst(settings, 3, 0) == 0 && setLast(settings, 7, 0) == 0 && setRange(settings, 9, 2) == valueOutOfRange && setRange(settings, 2, 5) == 0,
          "PMSetPageRange");
    check(getFirst(settings, &first) == 0 && first == 3 && getLast(settings, &last) == 0 && last == 5, "pages inside the range");
    check(setLast(settings, 9, 0) == valueOutOfRange && setFirst(settings, 1, 0) == valueOutOfRange, "pages outside the range");
    check(setCopies(settings, 0, 0) == 0 && validateSettings(session, settings, &changed) == 0 && changed == 1, "PMSessionValidatePrintSettings");
    check(getCopies(settings, &count) == 0 && count == 1, "copies after validation");

    // The generic printer's papers.
    void *printer = NULL, *papers = NULL, *again = NULL, *text = NULL;
    char name[32] = "";
    check(genericPrinter(&printer) == 0 && printer != NULL, "PMCreateGenericPrinter");
    check(paperList(printer, &papers) == 0 && paperList(printer, &again) == 0 && papers != NULL && papers == again, "PMPrinterGetPaperList");
    check(papers != NULL && arrayCount(papers) == 14, "the papers' count");
    void *letter = papers ? arrayValue(papers, 0) : NULL;
    double width = 0, height = 0;
    check(paperWidth(letter, &width) == 0 && width == 612 && paperHeight(letter, &height) == 0 && height == 792, "the first paper's size");
    check(paperID(letter, &text) == 0 && text != NULL && stringGet(text, name, sizeof name, encodingUTF8) && !strcmp(name, "na-letter"), "PMPaperGetID");
    check(paperWidth(NULL, &width) == invalidParameter && isCustom(letter) == 0, "PMPaperGetWidth with no paper");
    check(currentPrinter(session, &again) == noDefaultPrinter && again == NULL, "PMSessionGetCurrentPrinter");

    // A paper of the program's own, and a format on it, turned and scaled.
    Edges margins = { 10, 20, 30, 40 }, read = { 0, 0, 0, 0 };
    void *paper = NULL, *custom = NULL, *held = NULL, *identifier = makeString(NULL, "my-id", encodingUTF8), *title = makeString(NULL, "My Name", encodingUTF8);
    check(customPaper(printer, identifier, title, 300, 500, &margins, &paper) == 0 && paper != NULL, "PMPaperCreateCustom");
    check(formatWithPaper(&custom, paper) == 0 && custom != NULL && formatPaper(custom, &held) == 0 && held != NULL, "PMCreatePageFormatWithPMPaper");
    check(isCustom(held) == 1 && paperHeight(held, &height) == 0 && height == 500, "the format's paper");
    check(paperMargins(held, &read) == 0 && !memcmp(&read, &margins, sizeof read), "PMPaperGetMargins");
    check(paperID(held, &text) == 0 && text != NULL && stringGet(text, name, sizeof name, encodingUTF8) && !strcmp(name, "my-id"), "a custom paper's ID");
    check(rectIs(unadjustedPage, custom, 0, 0, 460, 240) && rectIs(unadjustedPaper, custom, -10, -20, 490, 280), "the unadjusted rectangles");
    check(setOrientation(custom, 2, 0) == 0 && setScale(custom, 50) == 0 && rectIs(adjustedPage, custom, 0, 0, 460, 240), "a format before validation");
    changed = 9;
    check(validateFormat(session, custom, &changed) == 0 && changed == 0, "PMSessionValidatePageFormat");
    check(rectIs(adjustedPage, custom, 0, 0, 480, 920) && rectIs(adjustedPaper, custom, -80, -20, 520, 980), "the adjusted rectangles");

    // Settings and formats as property lists, and back.
    void *data = NULL, *other = NULL, *jobName = makeString(NULL, "Report", encodingUTF8);
    check(setCopies(settings, 4, 0) == 0 && setJobName(settings, jobName) == 0 && setJobName(settings, NULL) == invalidParameter, "PMPrintSettingsSetJobName");
    check(settingsData(settings, &data, 0) == 0 && data != NULL && !memcmp(dataBytes(data), "<?xml", 5), "PMPrintSettingsCreateDataRepresentation");
    check(settingsFromData(data, &other) == 0 && other != NULL, "PMPrintSettingsCreateWithDataRepresentation");
    count = 0, collate = 0, text = NULL, name[0] = 0;
    check(getCopies(other, &count) == 0 && count == 4 && getCollate(other, &collate) == 0 && collate == 1, "settings that were read");
    check(getJobName(other, &text) == 0 && text != NULL && stringGet(text, name, sizeof name, encodingUTF8) && !strcmp(name, "Report"), "a job name that was read");
    check(settingsData(settings, NULL, 0) == invalidParameter && settingsData(settings, &again, 3) == invalidParameter, "data of no kind");
    check(settingsFromData(NULL, &again) == invalidParameter && settingsFromData(jobName, &again) == invalidParameter, "settings from no data");
    if (data) releaseObject(data);
    data = NULL;
    void *copy = NULL;
    check(formatData(custom, &data, 1) == 0 && data != NULL && formatFromData(data, &copy) == 0 && copy != NULL, "PMPageFormatCreateDataRepresentation");
    number = 0;
    check(getScale(copy, &number) == 0 && number == 50, "a format that was read");
    if (data) releaseObject(data);

    // A document for a printer has none to go to, and the session holds that; one for a file isn't written yet.
    check(sessionError(session) == 0 && beginDocument(session, settings, format) == noDefaultPrinter && sessionError(session) == noDefaultPrinter,
          "a document for a printer");
    check(endDocument(session) == outOfScope, "PMSessionEndDocumentNoDialog with no document");
    void *second = NULL, *place = makeURL(NULL, makeString(NULL, "/dev/shm/printcore-load32.pdf", encodingUTF8), 0, 0);
    check(createSession(&second) == 0 && setDestination(second, settings, 2, NULL, place) == 0, "PMSessionSetDestination");
    check(beginDocument(second, settings, format) == notImplemented && sessionError(second) == notImplemented, "a document for a file");
    check(sessionSetError(second, -5) == 0 && sessionError(second) == -5 && sessionSetError(NULL, 0) == invalidSession, "PMSessionSetError");

    // References are counted.
    check(retain(session) == 0 && release(session) == 0 && release(session) == 0 && retain(NULL) == 0 && release(NULL) == 0, "PMRetain, PMRelease");
    check(release(second) == 0 && release(format) == 0 && release(settings) == 0 && release(other) == 0 && release(custom) == 0 && release(copy) == 0
          && release(paper) == 0 && release(printer) == 0, "PMRelease");

    if (failures) return 1;
    puts("ok");
    return 0;
}
