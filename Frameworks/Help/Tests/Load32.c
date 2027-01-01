// Opens the 32-bit Linux Help as a loader would, by its path, and calls
// Apple Help, which has no Help Viewer: each call answers kAHInternalErr,
// or paramErr when it is given nothing to show.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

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

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    int32_t (*registerBook)(const void *) = find("AHRegisterHelpBook");
    int32_t (*gotoPage)(const void *, const void *, const void *) = find("AHGotoPage");
    int32_t (*search)(const void *, const void *) = find("AHSearch");
    int32_t (*lookupAnchor)(const void *, const void *) = find("AHLookupAnchor");
    int32_t (*gotoMainTOC)(int16_t) = find("AHGotoMainTOC");
    if (failures) return 1;

    // The calls only look at whether a string is given, so any address stands for one.
    int book = 0, page = 0;
    check(registerBook(&book) == -10790 && registerBook(NULL) == -50, "AHRegisterHelpBook");
    check(gotoPage(&book, &page, NULL) == -10790 && gotoPage(&book, NULL, NULL) == -10790 && gotoPage(NULL, &page, &page) == -10790
          && gotoPage(NULL, NULL, &page) == -50, "AHGotoPage");
    check(search(&book, &page) == -10790 && search(NULL, &page) == -10790 && search(&book, NULL) == -50, "AHSearch");
    check(lookupAnchor(&book, &page) == -10790 && lookupAnchor(NULL, &page) == -10790 && lookupAnchor(&book, NULL) == -50, "AHLookupAnchor");
    check(gotoMainTOC(0) == -10790 && gotoMainTOC(1) == -10790, "AHGotoMainTOC");

    if (failures) return 1;
    printf("Help: Apple Help passed\n");
    return 0;
}
