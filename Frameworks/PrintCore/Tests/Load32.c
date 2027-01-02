// Opens the 32-bit Linux PrintCore as a loader would, by its path, and calls
// sessions, page formats, papers, print settings and the generic printer
// through it. Core Foundation's calls and the Memory Manager's are found in
// what it loads.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

enum {
    invalidParameter = -50, outOfScope = -30871, noDefaultPrinter = -30872, invalidSettings = -30875,
    invalidPageFormat = -30876, invalidSession = -30879, valueOutOfRange = -30877, keyNotFound = -9589,
    notImplemented = -30873, invalidPrinter = -30880, encodingUTF8 = 0x08000100,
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

// The calls that later releases dropped: the session of PMBegin, handles, Pascal strings and older names.
static void legacy(void *(*makeString)(void *, const char *, uint32_t), uint8_t (*stringGet)(void *, char *, long, uint32_t),
                   long (*arrayCount)(void *), void (*releaseObject)(void *)) {
    int32_t (*begin)(void) = find("PMBegin"), (*end)(void) = find("PMEnd"), (*error)(void) = find("PMError"), (*setError)(int32_t) = find("PMSetError");
    int32_t (*newFormat)(void **) = find("PMNewPageFormat"), (*newSettings)(void **) = find("PMNewPrintSettings");
    int32_t (*disposeFormat)(void *) = find("PMDisposePageFormat"), (*disposeSettings)(void *) = find("PMDisposePrintSettings");
    int32_t (*defaultFormat)(void *) = find("PMDefaultPageFormat"), (*defaultSettings)(void *) = find("PMDefaultPrintSettings");
    int32_t (*validateFormat)(void *, uint8_t *) = find("PMValidatePageFormat"), (*validateSettings)(void *, uint8_t *) = find("PMValidatePrintSettings");
    int32_t (*general)(void *) = find("PMGeneral"), (*isPostScript)(uint8_t *) = find("PMIsPostScriptDriver");
    int32_t (*resolutionCount)(uint32_t *) = find("PMGetPrinterResolutionCount"), (*enableColor)(void) = find("PMEnableColorSync");
    int32_t (*postScriptBegin)(void) = find("PMPostScriptBegin"), (*getPort)(void *, void **) = find("PMGetGrafPtr");
    int32_t (*convertRecord)(void *, void **, void **) = find("PMConvertOldPrintRecord");
    int32_t (*getResolution)(void *, double *) = find("PMGetResolution"), (*setResolution)(void *, const double *) = find("PMSetResolution");
    int32_t (*physicalPaper)(void *, Edges *) = find("PMGetPhysicalPaperSize"), (*physicalPage)(void *, Edges *) = find("PMGetPhysicalPageSize");
    int32_t (*setPhysicalPaper)(void *, const Edges *) = find("PMSetPhysicalPaperSize"), (*setPaperRect)(void *, const Edges *) = find("PMSetUnadjustedPaperRect");
    int32_t (*setAdjustedPage)(void *, const Edges *) = find("PMSetAdjustedPageRect");
    int32_t (*unadjustedPage)(void *, Edges *) = find("PMGetUnadjustedPageRect"), (*unadjustedPaper)(void *, Edges *) = find("PMGetUnadjustedPaperRect");
    int32_t (*setJobName)(void *, const uint8_t *) = find("PMSetJobName"), (*getJobName)(void *, uint8_t *) = find("PMGetJobName");
    int32_t (*setJobNameString)(void *, void *) = find("PMSetJobNameCFString"), (*copyJobName)(void *, void **) = find("PMGetJobNameCFString");
    int32_t (*setData)(void *, uint32_t, uint32_t, const void *) = find("PMSetPrintSettingsExtendedData");
    int32_t (*getData)(void *, uint32_t, uint32_t *, void *) = find("PMGetPrintSettingsExtendedData");
    int32_t (*getDestination)(void *, uint16_t *, void **) = find("PMGetDestination"), (*setColorMode)(void *, uint16_t) = find("PMSetColorMode");
    int32_t (*flattenFormat)(void *, void ***) = find("PMFlattenPageFormat"), (*unflattenFormat)(void **, void **) = find("PMUnflattenPageFormat");
    int32_t (*flattenSettings)(void *, void ***) = find("PMFlattenPrintSettings"), (*unflattenSettings)(void **, void **) = find("PMUnflattenPrintSettings");
    int32_t (*getCopies)(void *, uint32_t *) = find("PMGetCopies"), (*setCopies)(void *, uint32_t, uint8_t) = find("PMSetCopies");
    int32_t (*getScale)(void *, double *) = find("PMGetScale"), (*setScale)(void *, double) = find("PMSetScale");
    int32_t (*createSession)(void **) = find("PMCreateSession"), (*release)(void *) = find("PMRelease");
    int32_t (*genericPrinter)(void **) = find("PMCreateGenericPrinter"), (*setPrinter)(void *, void *) = find("PMSessionSetCurrentPMPrinter");
    int32_t (*setPrinterName)(void *, void *) = find("PMSessionSetCurrentPrinter");
    int32_t (*printerResolution)(void *, uint32_t, double *) = find("PMPrinterGetPrinterResolution");
    int32_t (*documentFormats)(void *, void **) = find("PMSessionGetDocumentFormatGeneration");
    int32_t (*setDocumentFormat)(void *, void *, void *, void *) = find("PMSessionSetDocumentFormatGeneration");
    int32_t (*printerFormats)(void *, void **, uint32_t) = find("PMSessionGetDocumentFormatSupported");
    int32_t (*takesFormat)(void *, void *, uint8_t *) = find("PMSessionIsDocumentFormatSupported");
    int32_t (*sessionPostScript)(void *) = find("PMSessionPostScriptBegin"), (*sessionContext)(void *, void *, void **) = find("PMSessionGetGraphicsContext");
    int32_t (*beginDocument)(void *, void *, void *) = find("PMSessionBeginDocumentNoDialog"), (*sessionGeneral)(void *, void *) = find("PMSessionGeneral");
    int32_t (*plainPaper)(void *, void *, void *, double, double, const Edges *, void **) = find("PMPaperCreate");
    int32_t (*paperName)(void *, void **) = find("PMPaperGetName");
    uint8_t (*isCustom)(void *) = find("PMPaperIsCustom");
    long (*handleSize)(void **) = find("GetHandleSize");
    void (*disposeHandle)(void **) = find("DisposeHandle");
    if (failures) return;

    // Before PMBegin the calls without a session are out of scope, and give nothing.
    void *format = &failures, *settings = &failures, *made = &failures;
    uint8_t flag = 9;
    uint32_t count = 9;
    check(error() == outOfScope && setError(-1) == outOfScope && end() == outOfScope, "PMError, PMEnd before PMBegin");
    check(newFormat(&format) == outOfScope && format == NULL && newSettings(&settings) == outOfScope && settings == NULL, "PMNewPageFormat before PMBegin");
    check(begin() == 0 && begin() == 0 && error() == 0, "PMBegin");
    check(setError(-5) == 0 && error() == -5 && setError(0) == 0, "PMSetError");
    check(newFormat(&format) == 0 && format != NULL && newSettings(&settings) == 0 && settings != NULL && newFormat(NULL) == invalidParameter,
          "PMNewPageFormat, PMNewPrintSettings");
    check(defaultFormat(format) == 0 && defaultSettings(settings) == 0 && defaultFormat(settings) == invalidPageFormat
          && defaultSettings(format) == invalidSettings, "PMDefaultPageFormat, PMDefaultPrintSettings");
    check(validateFormat(format, &flag) == 0 && flag == 0, "PMValidatePageFormat");
    check(setCopies(settings, 0, 0) == 0 && validateSettings(settings, &flag) == 0 && flag == 1 && getCopies(settings, &count) == 0 && count == 1,
          "PMValidatePrintSettings");
    check(general(&count) == notImplemented && isPostScript(&flag) == 0 && flag == 0, "PMGeneral, PMIsPostScriptDriver");
    check(resolutionCount(&count) == noDefaultPrinter, "PMGetPrinterResolutionCount with no printer");
    check(enableColor() == outOfScope && postScriptBegin() == outOfScope, "a page's calls outside a page");
    check(getPort(&count, &made) == invalidParameter && made == NULL, "PMGetGrafPtr");
    void *other = &failures;
    made = &failures;
    check(convertRecord(&count, &made, &other) == notImplemented && made == NULL && other == NULL, "PMConvertOldPrintRecord");

    // A page format's drawing resolution and sheet.
    double resolution[2] = { 0, 0 }, finer[2] = { 300, 600 }, none[2] = { 0, 72 };
    check(getResolution(format, resolution) == 0 && resolution[0] == 72 && resolution[1] == 72, "PMGetResolution");
    check(setResolution(format, finer) == 0 && getResolution(format, resolution) == 0 && resolution[0] == 300 && resolution[1] == 600, "PMSetResolution");
    check(setResolution(format, none) == invalidParameter && setResolution(format, NULL) == invalidParameter
          && getResolution(settings, resolution) == invalidPageFormat, "PMSetResolution with no resolution");
    check(rectIs(physicalPaper, format, 0, 0, 792, 612) && rectIs(physicalPage, format, 0, 0, 734, 576), "the physical sizes");
    Edges sheet = { 0, 0, 600, 400 }, around = { -10, -20, 490, 280 }, page = { 0, 0, 700, 500 };
    check(setPhysicalPaper(format, &sheet) == 0 && rectIs(physicalPaper, format, 0, 0, 600, 400) && rectIs(unadjustedPaper, format, -18, -18, 582, 382),
          "PMSetPhysicalPaperSize");
    check(setPaperRect(format, &around) == 0 && rectIs(unadjustedPaper, format, -10, -20, 490, 280) && rectIs(unadjustedPage, format, 0, 0, 450, 262),
          "PMSetUnadjustedPaperRect");
    check(setAdjustedPage(format, &page) == 0 && rectIs(unadjustedPage, format, 0, 0, 700, 500) && setAdjustedPage(format, NULL) == invalidParameter,
          "PMSetAdjustedPageRect");

    // A job's name, as a Pascal string and as a string object.
    uint8_t name[256] = { 9 };
    char text[32] = "";
    void *string = NULL, *report = makeString(NULL, "Report", encodingUTF8), *empty = makeString(NULL, "", encodingUTF8);
    check(getJobName(settings, name) == keyNotFound && name[0] == 0 && copyJobName(settings, &string) == keyNotFound && string == NULL,
          "a job with no name");
    check(setJobName(settings, (const uint8_t *)"\3Job") == 0 && getJobName(settings, name) == 0 && !memcmp(name, "\3Job", 4), "PMSetJobName, PMGetJobName");
    check(setJobName(settings, (const uint8_t *)"") == invalidParameter && setJobName(settings, NULL) == invalidParameter, "PMSetJobName with no name");
    check(setJobNameString(settings, report) == 0 && copyJobName(settings, &string) == 0 && string != NULL
          && stringGet(string, text, sizeof text, encodingUTF8) && !strcmp(text, "Report"), "PMSetJobNameCFString, PMGetJobNameCFString");
    if (string) releaseObject(string);
    check(setJobNameString(settings, empty) == invalidParameter && setJobNameString(settings, NULL) == invalidParameter, "PMSetJobNameCFString with no name");

    // A program's own data in print settings, and where the job goes.
    uint8_t bytes[4] = { 1, 2, 3, 4 }, back[4] = { 0, 0, 0, 0 };
    uint32_t size = 9;
    check(getData(settings, 'ABCD', &size, NULL) == keyNotFound && size == 0, "PMGetPrintSettingsExtendedData with no data");
    check(setData(settings, 'ABCD', 4, bytes) == 0 && getData(settings, 'ABCD', &size, NULL) == 0 && size == 4, "PMSetPrintSettingsExtendedData");
    size = 3;
    check(getData(settings, 'ABCD', &size, back) == 0 && size == 3 && !memcmp(back, bytes, 3) && back[3] == 0, "data into a small buffer");
    uint16_t destination = 0;
    made = &failures;
    check(getDestination(settings, &destination, &made) == 0 && destination == 1 && made == NULL && setColorMode(settings, 3) == 0, "PMGetDestination");

    // Handles of property lists, and back.
    void **flat = NULL, *read = NULL;
    double scale = 0;
    check(setScale(format, 50) == 0 && flattenFormat(format, &flat) == 0 && flat != NULL && handleSize(flat) > 5 && !memcmp(*flat, "<?xml", 5),
          "PMFlattenPageFormat");
    check(unflattenFormat(flat, &read) == 0 && read != NULL && getScale(read, &scale) == 0 && scale == 50, "PMUnflattenPageFormat");
    if (flat) disposeHandle(flat);
    if (read) release(read);
    flat = NULL, read = NULL, count = 0;
    check(setCopies(settings, 4, 0) == 0 && flattenSettings(settings, &flat) == 0 && flat != NULL && unflattenSettings(flat, &read) == 0 && read != NULL
          && getCopies(read, &count) == 0 && count == 4, "PMFlattenPrintSettings, PMUnflattenPrintSettings");
    if (flat) disposeHandle(flat);
    if (read) release(read);
    read = &failures;
    check(unflattenFormat(NULL, &read) == invalidParameter && read == NULL && flattenFormat(settings, &flat) == invalidPageFormat && flat == NULL,
          "handles of nothing");

    // A session's document formats, its printer by name, and the older names.
    void *session = NULL, *printer = NULL, *formats = NULL, *pdf = makeString(NULL, "application/pdf", encodingUTF8);
    void *postScript = makeString(NULL, "application/postscript", encodingUTF8);
    check(createSession(&session) == 0 && documentFormats(session, &formats) == 0 && formats != NULL && arrayCount(formats) == 1, "PMSessionGetDocumentFormatGeneration");
    if (formats) releaseObject(formats);
    // What the Print library asks: what a reference is, the session of PMBegin, and a session's sheet window.
    int32_t (*kind)(void *) = find("PrintCoreObjectKind"), (*setSheet)(void *, void *, void *) = find("PrintCoreSessionSetSheet");
    void *(*current)(void) = find("PrintCoreCurrentSession");
    uint8_t (*getSheet)(void *, void **, void **) = find("PrintCoreSessionGetSheet");
    if (failures) return;
    void *window = &failures, *done = &failures;
    check(kind(session) == 1 && kind(settings) == 2 && kind(format) == 3 && kind(pdf) == 0 && kind(NULL) == 0, "PrintCoreObjectKind");
    check(current() != NULL && current() != session && kind(current()) == 1, "PrintCoreCurrentSession");
    check(getSheet(session, &window, &done) == 0 && window == NULL && done == NULL, "a session with no sheet window");
    check(setSheet(session, &count, &flag) == 0 && getSheet(session, &window, &done) == 1 && window == &count && done == &flag
          && setSheet(settings, &count, NULL) == invalidSession, "PrintCoreSessionSetSheet");
    check(setSheet(session, NULL, &flag) == 0 && getSheet(session, &window, &done) == 0 && window == NULL, "a sheet window taken away");
    check(setDocumentFormat(session, pdf, NULL, NULL) == 0 && setDocumentFormat(session, postScript, NULL, NULL) == notImplemented
          && setDocumentFormat(session, NULL, NULL, NULL) == invalidParameter, "PMSessionSetDocumentFormatGeneration");
    formats = &failures, flag = 9;
    check(printerFormats(session, &formats, 8) == noDefaultPrinter && formats == NULL && takesFormat(session, pdf, &flag) == noDefaultPrinter && flag == 0,
          "a session's printer formats with no printer");
    check(setPrinterName(session, report) == invalidPrinter && setPrinterName(session, NULL) == invalidParameter, "PMSessionSetCurrentPrinter");
    check(genericPrinter(&printer) == 0 && setPrinter(session, printer) == 0 && printerFormats(session, &formats, 8) == 0 && formats != NULL
          && arrayCount(formats) == 0 && takesFormat(session, pdf, &flag) == 0 && flag == 0, "the generic printer's formats");
    if (formats) releaseObject(formats);
    double dots[2] = { 0, 0 };
    check(printerResolution(printer, 'dftr', dots) == 0 && dots[0] == 300 && dots[1] == 300 && printerResolution(printer, 'maxs', dots) == 0
          && printerResolution(printer, 'nope', dots) == invalidParameter && dots[0] == 72, "PMPrinterGetPrinterResolution");
    made = &failures;
    check(sessionPostScript(session) == outOfScope && sessionContext(session, NULL, &made) == outOfScope && made == NULL
          && sessionGeneral(session, &count) == notImplemented, "a session's page calls outside a page");
    check(beginDocument(session, settings, format) == noDefaultPrinter, "PMSessionBeginDocumentNoDialog");
    Edges margins = { 1, 2, 3, 4 };
    void *paper = NULL, *title = NULL;
    check(plainPaper(printer, report, pdf, 100, 200, &margins, &paper) == 0 && paper != NULL && isCustom(paper) == 0, "PMPaperCreate");
    check(paperName(paper, &title) == 0 && title != NULL && stringGet(title, text, sizeof text, encodingUTF8) && !strcmp(text, "application/pdf"),
          "PMPaperGetName");

    check(release(paper) == 0 && release(printer) == 0 && release(session) == 0, "PMRelease after the older calls");
    check(disposeFormat(settings) == invalidPageFormat && disposeSettings(format) == invalidSettings && disposeFormat(format) == 0
          && disposeSettings(settings) == 0, "PMDisposePageFormat, PMDisposePrintSettings");
    check(end() == 0 && end() == outOfScope && error() == outOfScope, "PMEnd");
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

    legacy(makeString, stringGet, arrayCount, releaseObject);

    if (failures) return 1;
    puts("ok");
    return 0;
}
