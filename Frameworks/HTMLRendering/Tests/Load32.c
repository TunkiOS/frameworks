// Opens the 32-bit Linux HTMLRendering as a loader would, by its path, and
// calls the HTML Rendering Library, which has no renderer: a reference
// can't be made, each call answers hrHTMLRenderingLibNotInstalledErr, and
// what a call would give back is cleared.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef unsigned char Boolean;
typedef struct { int16_t v, h; } Point;
enum { notInstalled = -5360 };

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
    "HRGetHTMLRenderingLibVersion", "HRNewReference", "HRNewReferenceInWindow", "HRDisposeReference", "HRFreeMemory", "HRScreenConfigurationChanged",
    "HRIsHREvent", "HRSetGrafPtr", "HRSetWindowRef", "HRSetEmbeddingControl", "HRActivate", "HRDeactivate", "HRDraw", "HRDrawInPort",
    "HRSetRenderingRect", "HRGetRenderedImageSize", "HRGetRenderedImageSize32", "HRScrollToLocation", "HRScrollToImageLocation32", "HRForceQuickdraw",
    "HRSetScrollbarState", "HRSetDrawBorder", "HRSetGrowboxCutout", "HRGoToFile", "HRGoToURL", "HRGoToAnchor", "HRGoToPtr", "HRGoToFSRef",
    "HRGoToCFURL", "HRGoToAnchorCFString", "HRGoToData", "HRGetRootURL", "HRGetBaseURL", "HRGetHTMLURL", "HRGetTitle", "HRGetHTMLFile",
    "HRGetRootURLAsCFString", "HRGetBaseURLAsCFString", "HRGetHTMLURLAsCFURL", "HRGetTitleAsCFString", "HRGetHTMLFileAsFSRef", "HRUtilCreateFullURL",
    "HRUtilGetFSSpecFromURL", "HRUtilGetURLFromFSSpec", "HRUtilCreateFullCFURL", "HRUtilGetFSRefFromURL", "HRUtilGetURLFromFSRef",
    "HRRegisterWasURLVisitedUPP", "HRUnregisterWasURLVisitedUPP", "HRRegisterWasCFURLVisitedUPP", "HRUnregisterWasCFURLVisitedUPP",
    "HRRegisterNewURLUPP", "HRUnregisterNewURLUPP", "HRRegisterNewCFURLUPP", "HRUnregisterNewCFURLUPP", "HRRegisterURLToFSSpecUPP",
    "HRUnregisterURLToFSSpecUPP", "HRRegisterURLToFSRefUPP", "HRUnregisterURLToFSRefUPP", "NewHRWasURLVisitedUPP", "DisposeHRWasURLVisitedUPP",
    "InvokeHRWasURLVisitedUPP", "NewHRWasCFURLVisitedUPP", "DisposeHRWasCFURLVisitedUPP", "InvokeHRWasCFURLVisitedUPP", "NewHRNewURLUPP",
    "DisposeHRNewURLUPP", "InvokeHRNewURLUPP", "NewHRNewCFURLUPP", "DisposeHRNewCFURLUPP", "InvokeHRNewCFURLUPP", "NewHRURLToFSSpecUPP",
    "DisposeHRURLToFSSpecUPP", "InvokeHRURLToFSSpecUPP", "NewHRURLToFSRefUPP", "DisposeHRURLToFSRefUPP", "InvokeHRURLToFSRefUPP",
};

static Boolean visited(const char *url, void *refCon) { return strcmp(url, "a") == 0 && refCon != NULL; }
static int32_t newURL(const char *url, const char *frame, Boolean addToHistory, void *refCon) {
    return strcmp(url, "a") == 0 && strcmp(frame, "b") == 0 && addToHistory == 1 && refCon != NULL ? 6 : -1;
}
static int32_t toFile(const char *rootURL, const char *linkURL, void *file, uint16_t source, void *refCon) {
    return strcmp(rootURL, "a") == 0 && strcmp(linkURL, "b") == 0 && file != NULL && source == 2 && refCon != NULL ? 7 : -1;
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) find(exports[index]);
    check(sizeof exports / sizeof *exports == 77, "the exports' count");
    if (failures) return 1;

    int32_t (*version)(uint32_t *) = find("HRGetHTMLRenderingLibVersion");
    int32_t (*newReference)(void **, uint32_t, void *) = find("HRNewReference"), (*newInWindow)(void **, uint32_t, void *) = find("HRNewReferenceInWindow");
    int32_t (*dispose)(void *) = find("HRDisposeReference");
    int32_t (*freeMemory)(long) = find("HRFreeMemory");
    void (*screenChanged)(void) = find("HRScreenConfigurationChanged");
    Boolean (*isEvent)(const void *) = find("HRIsHREvent");
    int32_t (*activate)(void *) = find("HRActivate"), (*draw)(void *, void *) = find("HRDraw");
    int32_t (*imageSize)(void *, Point *) = find("HRGetRenderedImageSize"), (*imageSize32)(void *, uint32_t *, uint32_t *) = find("HRGetRenderedImageSize32");
    int32_t (*scrollTo)(void *, Point *) = find("HRScrollToLocation");
    int32_t (*scrollbars)(void *, int16_t, int16_t) = find("HRSetScrollbarState");
    int32_t (*goToURL)(void *, const char *, Boolean, Boolean) = find("HRGoToURL");
    int32_t (*goToPtr)(void *, char *, uint32_t, Boolean, Boolean) = find("HRGoToPtr");
    int32_t (*getTitle)(void *, unsigned char *) = find("HRGetTitle"), (*getTitleString)(void *, void **) = find("HRGetTitleAsCFString");
    int32_t (*fullURL)(const char *, const char *, void *) = find("HRUtilCreateFullURL");
    int32_t (*fullCFURL)(void *, void *, void **) = find("HRUtilCreateFullCFURL");
    void (*registerNewURL)(void *, void *, void *) = find("HRRegisterNewURLUPP"), (*unregisterNewURL)(void *) = find("HRUnregisterNewURLUPP");

    // No renderer: no version, and no reference.
    int thing = 0;
    uint32_t number = 7, height = 7, width = 7;
    void *made = &thing;
    check(version(&number) == notInstalled && number == 0 && version(NULL) == notInstalled, "HRGetHTMLRenderingLibVersion");
    check(newReference(&made, 'ht32', &thing) == notInstalled && made == NULL, "HRNewReference");
    made = &thing;
    check(newInWindow(&made, 'ht32', &thing) == notInstalled && made == NULL && newInWindow(NULL, 'ht32', NULL) == notInstalled, "HRNewReferenceInWindow");
    check(dispose(&thing) == notInstalled && freeMemory(4096) == 0 && isEvent(&thing) == 0, "HRDisposeReference, HRFreeMemory, HRIsHREvent");
    screenChanged();

    // Any address given as a reference isn't one.
    Point size = { 7, 7 }, place = { 3, 4 };
    check(activate(&thing) == notInstalled && draw(&thing, NULL) == notInstalled && scrollbars(&thing, 1, 2) == notInstalled, "a reference's calls");
    check(imageSize(&thing, &size) == notInstalled && size.v == 0 && size.h == 0, "HRGetRenderedImageSize");
    check(imageSize32(&thing, &height, &width) == notInstalled && height == 0 && width == 0, "HRGetRenderedImageSize32");
    // A place that is given in is left as it was.
    check(scrollTo(&thing, &place) == notInstalled && place.v == 3 && place.h == 4, "HRScrollToLocation");
    char page[] = "<p>";
    check(goToURL(&thing, "a", 1, 0) == notInstalled && goToPtr(&thing, page, 3, 1, 1) == notInstalled && page[0] == '<', "HRGoToURL, HRGoToPtr");
    unsigned char title[256] = { 3, 'a', 'b', 'c' };
    made = &thing;
    check(getTitle(&thing, title) == notInstalled && title[0] == 0 && getTitleString(&thing, &made) == notInstalled && made == NULL, "the title");
    made = &thing;
    check(fullURL("a", "b", NULL) == notInstalled && fullCFURL(&thing, &thing, &made) == notInstalled && made == NULL, "the URL utilities");

    // Universal procedure pointers are their procedures, and registering one calls nothing.
    void *(*newVisited)(void *) = find("NewHRWasURLVisitedUPP"), *(*newNewURL)(void *) = find("NewHRNewURLUPP");
    void *(*newToFile)(void *) = find("NewHRURLToFSSpecUPP");
    void (*disposeVisited)(void *) = find("DisposeHRWasURLVisitedUPP"), (*disposeNewURL)(void *) = find("DisposeHRNewURLUPP");
    void (*disposeToFile)(void *) = find("DisposeHRURLToFSSpecUPP");
    Boolean (*invokeVisited)(const char *, void *, void *) = find("InvokeHRWasURLVisitedUPP");
    int32_t (*invokeNewURL)(const char *, const char *, Boolean, void *, void *) = find("InvokeHRNewURLUPP");
    int32_t (*invokeToFile)(const char *, const char *, void *, uint16_t, void *, void *) = find("InvokeHRURLToFSSpecUPP");
    void *visitedUPP = newVisited(visited), *newURLUPP = newNewURL(newURL), *toFileUPP = newToFile(toFile);
    check(visitedUPP == (void *)visited && newURLUPP == (void *)newURL && toFileUPP == (void *)toFile, "the procedure pointers");
    registerNewURL(newURLUPP, &thing, &thing);
    unregisterNewURL(&thing);
    check(invokeVisited("a", &thing, visitedUPP) == 1 && invokeVisited("b", &thing, visitedUPP) == 0 && invokeVisited("a", &thing, NULL) == 0,
          "InvokeHRWasURLVisitedUPP");
    check(invokeNewURL("a", "b", 1, &thing, newURLUPP) == 6 && invokeNewURL("a", "b", 1, &thing, NULL) == -50, "InvokeHRNewURLUPP");
    check(invokeToFile("a", "b", &thing, 2, &thing, toFileUPP) == 7 && invokeToFile("a", "b", &thing, 2, &thing, NULL) == -50, "InvokeHRURLToFSSpecUPP");
    disposeVisited(visitedUPP);
    disposeNewURL(newURLUPP);
    disposeToFile(toFileUPP);

    if (failures) return 1;
    printf("HTMLRendering: the HTML Rendering Library passed\n");
    return 0;
}
