// Opens the 32-bit Linux LaunchServices as a loader would, by its path, and
// calls what it has: where a file name's extension starts, and the searches
// for an application, which find none because there is no database of them.
// Then an OSType as the string of a type's tag, and back.
// Then the display names, information records and kinds of items it makes in
// a folder of its own under /tmp. Then opening them, with an opener of its
// own in place of the desktop's.
// Then uniform type identifiers: tags, conformance and declarations.
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

typedef unsigned char Boolean;
typedef struct { uint8_t hidden[80]; } FSRef;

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
    "LSInit", "LSTerm", "LSGetExtensionInfo", "LSGetApplicationForItem", "LSGetApplicationForInfo", "LSGetApplicationForURL",
    "LSCopyApplicationForMIMEType", "LSFindApplicationForInfo", "LSCopyApplicationURLsForURL", "LSCanRefAcceptItem", "LSCanURLAcceptURL",
    "UTCreateStringForOSType", "UTGetOSTypeFromString",
    "LSCopyDisplayNameForURL", "LSCopyDisplayNameForRef", "LSCopyItemInfoForURL", "LSCopyItemInfoForRef",
    "LSCopyKindStringForURL", "LSCopyKindStringForRef", "LSCopyKindStringForTypeInfo", "LSCopyKindStringForMIMEType",
    "LSSetExtensionHiddenForURL", "LSSetExtensionHiddenForRef", "LSRegisterURL", "LSRegisterFSRef",
    "LSOpenFSRef", "LSOpenCFURLRef", "LSOpenFromRefSpec", "LSOpenFromURLSpec",
    "UTTypeCreatePreferredIdentifierForTag", "UTTypeCreateAllIdentifiersForTag", "UTTypeCopyPreferredTagWithClass", "UTTypeEqual",
    "UTTypeConformsTo", "UTTypeCopyDescription", "UTTypeCopyDeclaration", "UTTypeCopyDeclaringBundleURL",
};

static int32_t (*getExtensionInfo)(unsigned long, const uint16_t *, unsigned long *);

// Where the extension of a name starts, or -1 for none.
static long extension(const char *name) {
    uint16_t units[64];
    unsigned long length = strlen(name), start = 777;
    for (unsigned long i = 0; i < length; i++) units[i] = (unsigned char)name[i];
    if (getExtensionInfo(length, units, &start) != 0) return -2;
    return start == 0xFFFFFFFFul ? -1 : (long)start;
}

// The answers are those of macOS 27.0.1 for the same names.
static void extensions(void) {
    getExtensionInfo = find("LSGetExtensionInfo");
    if (failures) return;
    check(extension("Notes.txt") == 6 && extension("archive.tar.gz") == 12 && extension("a.b") == 2 && extension("My Notes.txt") == 9,
          "LSGetExtensionInfo: an extension");
    check(extension("") == -1 && extension("Notes") == -1 && extension("Notes.") == -1 && extension(".") == -1,
          "LSGetExtensionInfo: no extension");
    check(extension(".profile") == -1 && extension("..a") == -1 && extension("...a") == -1 && extension(".hidden.txt") == 8
          && extension("....a") == 4, "LSGetExtensionInfo: leading periods");
    check(extension("Version 1.0 final") == -1 && extension("a. b") == -1 && extension("a.b/c") == -1 && extension("a.\tb") == 2
          && extension("a.b:c") == 2, "LSGetExtensionInfo: spaces and slashes");
    // No buffer is an error that leaves the index alone; no index isn't one.
    uint16_t name[3] = { 'a', '.', 'b' };
    unsigned long start = 777;
    check(getExtensionInfo(0, NULL, &start) == -50 && start == 777, "LSGetExtensionInfo: no buffer");
    check(getExtensionInfo(0, name, &start) == 0 && start == 0xFFFFFFFFul, "LSGetExtensionInfo: no characters");
    check(getExtensionInfo(3, name, NULL) == 0, "LSGetExtensionInfo: no index");
}

// No application is found, and what would name one is cleared.
static void applications(void) {
    int32_t (*init)(uint32_t) = find("LSInit"), (*term)(void) = find("LSTerm");
    int32_t (*forItem)(const FSRef *, uint32_t, FSRef *, void **) = find("LSGetApplicationForItem");
    int32_t (*forInfo)(uint32_t, uint32_t, void *, uint32_t, FSRef *, void **) = find("LSGetApplicationForInfo");
    int32_t (*forURL)(void *, uint32_t, FSRef *, void **) = find("LSGetApplicationForURL");
    int32_t (*forMIME)(void *, uint32_t, void **) = find("LSCopyApplicationForMIMEType");
    int32_t (*findForInfo)(uint32_t, void *, void *, FSRef *, void **) = find("LSFindApplicationForInfo");
    void *(*copyURLs)(void *, uint32_t) = find("LSCopyApplicationURLsForURL");
    int32_t (*refAccepts)(const FSRef *, const FSRef *, uint32_t, uint32_t, Boolean *) = find("LSCanRefAcceptItem");
    int32_t (*urlAccepts)(void *, void *, uint32_t, uint32_t, Boolean *) = find("LSCanURLAcceptURL");
    if (failures) return;
    check(init(1) == 0 && term() == 0, "LSInit and LSTerm");

    int thing = 0;
    FSRef item, zero, application;
    memset(&item, 7, sizeof item);
    memset(&zero, 0, sizeof zero);
    void *url = &thing;
    memset(&application, 7, sizeof application);
    check(forItem(&item, 0xFFFFFFFFu, &application, &url) == -10814 && memcmp(&application, &zero, sizeof zero) == 0 && url == NULL
          && forItem(&item, 0xFFFFFFFFu, NULL, NULL) == -10814 && forItem(NULL, 0xFFFFFFFFu, NULL, NULL) == -50, "LSGetApplicationForItem");
    url = &thing;
    memset(&application, 7, sizeof application);
    check(forInfo('TEXT', 'ttxt', NULL, 0xFFFFFFFFu, &application, &url) == -10814 && memcmp(&application, &zero, sizeof zero) == 0
          && url == NULL && forInfo(0, 0, NULL, 0xFFFFFFFFu, NULL, NULL) == -10814, "LSGetApplicationForInfo");
    url = &thing;
    memset(&application, 7, sizeof application);
    check(forURL(&thing, 0xFFFFFFFFu, &application, &url) == -10814 && memcmp(&application, &zero, sizeof zero) == 0 && url == NULL
          && forURL(NULL, 0xFFFFFFFFu, NULL, NULL) == -50, "LSGetApplicationForURL");
    url = &thing;
    check(forMIME(&thing, 0xFFFFFFFFu, &url) == -10814 && url == NULL && forMIME(NULL, 0xFFFFFFFFu, NULL) == -50,
          "LSCopyApplicationForMIMEType");
    url = &thing;
    memset(&application, 7, sizeof application);
    check(findForInfo('ttxt', NULL, NULL, &application, &url) == -10814 && memcmp(&application, &zero, sizeof zero) == 0 && url == NULL
          && findForInfo(0, &thing, NULL, NULL, NULL) == -10814 && findForInfo(0, NULL, &thing, NULL, NULL) == -10814
          && findForInfo(0, NULL, NULL, NULL, NULL) == -50, "LSFindApplicationForInfo");
    check(copyURLs(&thing, 0xFFFFFFFFu) == NULL, "LSCopyApplicationURLsForURL");

    Boolean accepts = 1;
    check(refAccepts(&item, &item, 0xFFFFFFFFu, 0, &accepts) == 0 && accepts == 0 && refAccepts(NULL, &item, 0xFFFFFFFFu, 0, &accepts) == -50
          && refAccepts(&item, &item, 0xFFFFFFFFu, 0, NULL) == -50, "LSCanRefAcceptItem");
    accepts = 1;
    check(urlAccepts(&thing, &thing, 0xFFFFFFFFu, 0, &accepts) == 0 && accepts == 0 && urlAccepts(&thing, NULL, 0xFFFFFFFFu, 0, &accepts) == -50,
          "LSCanURLAcceptURL");
}

// An OSType as a string and back. The answers are those of macOS 27.0.1.
static void *(*createString)(uint32_t);
static long (*stringLength)(void *);
static uint16_t (*characterAt)(void *, long);
static void (*releaseObject)(void *);

static int typeIs(uint32_t type, long length, uint16_t a, uint16_t b, uint16_t c, uint16_t d) {
    void *string = createString(type);
    if (string == NULL) return 0;
    const uint16_t expected[4] = { a, b, c, d };
    int same = stringLength(string) == length;
    for (long i = 0; same && i < length; i++) same = characterAt(string, i) == expected[i];
    releaseObject(string);
    return same;
}

static void typeStrings(void) {
    createString = find("UTCreateStringForOSType");
    uint32_t (*typeFromString)(void *) = find("UTGetOSTypeFromString");
    // Core Foundation's, which the library brings with it.
    stringLength = find("CFStringGetLength");
    characterAt = find("CFStringGetCharacterAtIndex");
    releaseObject = find("CFRelease");
    void *(*makeString)(void *, const uint16_t *, long) = find("CFStringCreateWithCharacters");
    void *(*makeArray)(void *, const void **, long, const void *) = find("CFArrayCreate");
    if (failures) return;
    check(typeIs('TEXT', 4, 'T', 'E', 'X', 'T') && typeIs(0x20202020, 4, ' ', ' ', ' ', ' '), "UTCreateStringForOSType: letters");
    check(typeIs(0, 0, 0, 0, 0, 0), "UTCreateStringForOSType: zero");
    check(typeIs(0x61620000, 4, 'a', 'b', 0, 0) && typeIs(0x00006162, 4, 0, 0, 'a', 'b') && typeIs(0x01020304, 4, 1, 2, 3, 4),
          "UTCreateStringForOSType: zero bytes and controls");
    check(typeIs(0x80818283, 4, 0xC4, 0xC5, 0xC7, 0xC9) && typeIs(0xDBF0D9AA, 4, 0x20AC, 0xF8FF, 0x178, 0x2122)
          && typeIs(0xFFFFFFFF, 4, 0x2C7, 0x2C7, 0x2C7, 0x2C7), "UTCreateStringForOSType: MacRoman");

    const uint16_t text[5] = { 'a', 'b', 'c', 'd', 'e' }, accented[2] = { 0xE9, 'a' }, symbols[4] = { 'a', 0x20AC, 0x3C0, 0x2122 };
    const uint16_t chinese[4] = { 0x4E2D, 'a', 'b', 'c' };
    void *two = makeString(NULL, text, 2), *three = makeString(NULL, text, 3), *four = makeString(NULL, text, 4);
    void *five = makeString(NULL, text, 5), *empty = makeString(NULL, text, 0), *withAccent = makeString(NULL, accented, 2);
    void *withSymbols = makeString(NULL, symbols, 4), *outside = makeString(NULL, chinese, 4), *array = makeArray(NULL, NULL, 0, NULL);
    check(typeFromString(four) == 'abcd' && typeFromString(two) == 0x61620000 && typeFromString(three) == 0x61626300
          && typeFromString(five) == 'abcd', "UTGetOSTypeFromString: short and long strings");
    check(typeFromString(withAccent) == 0x8E610000 && typeFromString(withSymbols) == 0x61DBB9AA, "UTGetOSTypeFromString: MacRoman");
    check(typeFromString(outside) == 0 && typeFromString(empty) == 0 && typeFromString(NULL) == 0 && typeFromString(array) == 0,
          "UTGetOSTypeFromString: no type");
    void *back = createString(0x6100DB00);
    check(back != NULL && typeFromString(back) == 0x6100DB00, "UTGetOSTypeFromString: a created string");
    void *objects[] = { two, three, four, five, empty, withAccent, withSymbols, outside, array, back };
    for (size_t i = 0; i < sizeof objects / sizeof *objects; i++) if (objects[i]) releaseObject(objects[i]);
}

// An item's display name and information record. The answers are those of
// macOS 27.0.1 for items of the same names and kinds.
typedef struct { uint32_t flags, filetype, creator; void *extension, *iconFileName; uint32_t kindID; } LSItemInfoRecord;

static char folder[64];
static int32_t (*nameForURL)(void *, void **), (*nameForRef)(const FSRef *, void **);
static int32_t (*infoForURL)(void *, uint32_t, LSItemInfoRecord *), (*infoForRef)(const FSRef *, uint32_t, LSItemInfoRecord *);
static int32_t (*pathMakeRef)(const char *, FSRef *, Boolean *);
static void *(*makeURL)(void *, const char *, long, Boolean);
static void *(*makeCString)(void *, const char *, uint32_t);
static unsigned char (*equalObjects)(void *, void *);

static int same(void *string, const char *expected) {
    if (expected == NULL) return string == NULL;
    if (string == NULL) return 0;
    void *text = makeCString(NULL, expected, 0x0600);
    int result = equalObjects(string, text);
    releaseObject(text);
    return result;
}

// Whether an item of the folder has a display name, flags and extension, by URL and by FSRef.
static int itemIs(const char *name, const char *shown, uint32_t flags, const char *extension) {
    char path[256];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    void *url = makeURL(NULL, path, (long)strlen(path), 0);
    void *byURL = NULL, *byRef = NULL;
    LSItemInfoRecord urlRecord, refRecord;
    memset(&urlRecord, 0x55, sizeof urlRecord);
    memset(&refRecord, 0x55, sizeof refRecord);
    int good = nameForURL(url, &byURL) == 0 && same(byURL, shown) && infoForURL(url, 0xFFFFFFFFu, &urlRecord) == 0
        && urlRecord.flags == flags && same(urlRecord.extension, extension) && urlRecord.filetype == 0 && urlRecord.creator == 0
        && urlRecord.iconFileName == NULL && urlRecord.kindID == 0;
    // CarbonCore follows a link to make a reference, so a link is asked about by URL alone.
    FSRef reference;
    if (good && !(flags & 0x20)) {
        good = pathMakeRef(path, &reference, NULL) == 0 && nameForRef(&reference, &byRef) == 0 && same(byRef, shown)
            && infoForRef(&reference, 0xFFFFFFFFu, &refRecord) == 0 && refRecord.flags == flags && same(refRecord.extension, extension);
        if (refRecord.extension != NULL && good) releaseObject(refRecord.extension);
    }
    if (!good) printf("  item %s: flags %08X\n", name, (unsigned)urlRecord.flags);
    if (byURL) releaseObject(byURL);
    if (byRef) releaseObject(byRef);
    if (good && urlRecord.extension) releaseObject(urlRecord.extension);
    releaseObject(url);
    return good;
}

static void makeFile(const char *name) {
    char path[256];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    FILE *file = fopen(path, "w");
    if (file) fclose(file);
}

static void makeFolder(const char *name) {
    char path[256];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    mkdir(path, 0700);
}

static void makeLink(const char *name) {
    char path[256];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    if (symlink("Notes.txt", path) != 0) printf("  no link %s\n", name);
}

static int32_t (*kindForURL)(void *, void **), (*kindForRef)(const FSRef *, void **);

// Whether an item of the folder is of a kind, by URL and, unless it is a link, by FSRef.
static int kindIs(const char *name, const char *expected, int link) {
    char path[256];
    snprintf(path, sizeof path, "%s/%s", folder, name);
    void *url = makeURL(NULL, path, (long)strlen(path), 0), *byURL = NULL, *byRef = NULL;
    FSRef reference;
    int good = kindForURL(url, &byURL) == 0 && same(byURL, expected);
    if (good && !link) good = pathMakeRef(path, &reference, NULL) == 0 && kindForRef(&reference, &byRef) == 0 && same(byRef, expected);
    if (!good) printf("  kind of %s\n", name);
    if (byURL) releaseObject(byURL);
    if (byRef) releaseObject(byRef);
    releaseObject(url);
    return good;
}

// The kinds of the items, while they are there. The answers are those of
// macOS 27.0.1 for items whose extension no application claims.
static void kinds(void) {
    kindForURL = find("LSCopyKindStringForURL");
    kindForRef = find("LSCopyKindStringForRef");
    int32_t (*kindForInfo)(uint32_t, uint32_t, void *, void **) = find("LSCopyKindStringForTypeInfo");
    int32_t (*kindForMIME)(void *, void **) = find("LSCopyKindStringForMIMEType");
    if (failures) return;
    check(kindIs("Notes.txt", "Document", 0) && kindIs("no extension", "Document", 0) && kindIs("trailing.", "Document", 0)
          && kindIs(".hidden", "Document", 0), "kinds: documents");
    check(kindIs("Folder", "Folder", 0) && kindIs("Dir.txt", "Folder", 0) && kindIs("Some.framework", "Folder", 0)
          && kindIs(".dotdir", "Folder", 0), "kinds: folders");
    check(kindIs("Thing.app", "Application", 0) && kindIs("file.app", "Application", 0), "kinds: applications");
    check(kindIs("link-to-file", "Alias", 1), "kinds: a link");

    char path[256];
    int thing = 0;
    void *untouched = &thing, *kind = untouched;
    snprintf(path, sizeof path, "%s/missing.txt", folder);
    void *missing = makeURL(NULL, path, (long)strlen(path), 0), *root = makeURL(NULL, "/", 1, 1);
    check(kindForURL(missing, &kind) == -43 && kind == untouched, "LSCopyKindStringForURL: nothing there");
    check(kindForURL(NULL, &kind) == -50 && kind == untouched && kindForURL(root, NULL) == -50 && kindForRef(NULL, &kind) == -50,
          "kinds: missing arguments");
    kind = NULL;
    check(kindForURL(root, &kind) == 0 && same(kind, "Volume"), "LSCopyKindStringForURL: the root");
    if (kind) releaseObject(kind);
    releaseObject(missing);
    releaseObject(root);

    void *unknown = makeCString(NULL, "qqzz", 0x0600), *application = makeCString(NULL, "APP", 0x0600), *mime = makeCString(NULL, "text/plain", 0x0600);
    void *document = NULL, *program = NULL, *typed = NULL, *ofMIME = NULL;
    check(kindForInfo(0, 0, unknown, &document) == 0 && same(document, "Document") && kindForInfo(0, 0, application, &program) == 0
          && same(program, "Application") && kindForInfo('TEXT', 'ttxt', NULL, &typed) == 0 && same(typed, "Document"),
          "LSCopyKindStringForTypeInfo");
    kind = untouched;
    check(kindForInfo(0, 0, NULL, &kind) == -50 && kind == untouched && kindForInfo('TEXT', 0, NULL, NULL) == -50,
          "LSCopyKindStringForTypeInfo: nothing to go by");
    check(kindForMIME(mime, &ofMIME) == 0 && same(ofMIME, "Document") && kindForMIME(NULL, &kind) == -50 && kind == untouched
          && kindForMIME(mime, NULL) == -50, "LSCopyKindStringForMIMEType");
    void *objects[] = { unknown, application, mime, document, program, typed, ofMIME };
    for (size_t i = 0; i < sizeof objects / sizeof *objects; i++) if (objects[i]) releaseObject(objects[i]);
}

// Hiding an extension, which is a Finder flag of the item, and registering
// an application. The answers are those of macOS 27.0.1.
static void hidingAndRegistering(void) {
    int32_t (*hideForURL)(void *, Boolean) = find("LSSetExtensionHiddenForURL"), (*hideForRef)(const FSRef *, Boolean) = find("LSSetExtensionHiddenForRef");
    int32_t (*registerURL)(void *, Boolean) = find("LSRegisterURL"), (*registerRef)(const FSRef *, Boolean) = find("LSRegisterFSRef");
    // CarbonCore's, which the library brings with it.
    int16_t (*getCatalogInfo)(const FSRef *, uint32_t, void *, void *, void *, void *) = find("FSGetCatalogInfo");
    if (failures) return;
    char path[256];
    uint8_t info[144];
    uint16_t finderFlags = 0xFFFF;
    FSRef notesRef, folderRef, plainRef, applicationRef;
    snprintf(path, sizeof path, "%s/Notes.txt", folder);
    void *notes = makeURL(NULL, path, (long)strlen(path), 0);
    check(pathMakeRef(path, &notesRef, NULL) == 0, "a reference to the notes");
    snprintf(path, sizeof path, "%s/Dir.txt", folder);
    check(pathMakeRef(path, &folderRef, NULL) == 0, "a reference to the folder");
    snprintf(path, sizeof path, "%s/no extension", folder);
    check(pathMakeRef(path, &plainRef, NULL) == 0, "a reference to the file with no extension");
    snprintf(path, sizeof path, "%s/Thing.app", folder);
    void *application = makeURL(NULL, path, (long)strlen(path), 1);
    check(pathMakeRef(path, &applicationRef, NULL) == 0, "a reference to the application");
    snprintf(path, sizeof path, "%s/missing.txt", folder);
    void *missing = makeURL(NULL, path, (long)strlen(path), 0);
    if (failures) return;

    check(hideForURL(notes, 1) == 0 && itemIs("Notes.txt", "Notes", 0x00100001, "txt"), "LSSetExtensionHiddenForURL: hiding");
    memset(info, 0, sizeof info);
    check(getCatalogInfo(&notesRef, 0x800, info, NULL, NULL, NULL) == 0 && (memcpy(&finderFlags, info + 80, 2), finderFlags) == 0x0010,
          "LSSetExtensionHiddenForURL: the Finder flag");
    check(hideForURL(notes, 1) == 0 && itemIs("Notes.txt", "Notes", 0x00100001, "txt"), "LSSetExtensionHiddenForURL: hiding again");
    check(hideForURL(notes, 0) == 0 && itemIs("Notes.txt", "Notes.txt", 0x1, "txt"), "LSSetExtensionHiddenForURL: showing");
    memset(info, 0xFF, sizeof info);
    check(getCatalogInfo(&notesRef, 0x800, info, NULL, NULL, NULL) == 0 && (memcpy(&finderFlags, info + 80, 2), finderFlags) == 0,
          "LSSetExtensionHiddenForURL: the Finder flag cleared");
    check(hideForRef(&folderRef, 1) == 0 && itemIs("Dir.txt", "Dir", 0x00100008, "txt") && hideForRef(&folderRef, 0) == 0
          && itemIs("Dir.txt", "Dir.txt", 0x8, "txt"), "LSSetExtensionHiddenForRef: a folder");
    check(hideForRef(&plainRef, 1) == 0 && itemIs("no extension", "no extension", 0x00100001, NULL) && hideForRef(&plainRef, 0) == 0
          && itemIs("no extension", "no extension", 0x1, NULL), "LSSetExtensionHiddenForRef: no extension");
    check(hideForRef(&applicationRef, 1) == 0 && itemIs("Thing.app", "Thing", 0x0050008E, "app") && hideForRef(&applicationRef, 0) == 0,
          "LSSetExtensionHiddenForRef: an application");
    check(hideForURL(missing, 1) == -43 && hideForURL(missing, 0) == -43 && hideForURL(NULL, 1) == -50 && hideForRef(NULL, 1) == -50,
          "LSSetExtensionHidden: nothing to hide it of");

    check(registerURL(notes, 0) == -10811 && registerRef(&notesRef, 1) == -10811 && registerRef(&folderRef, 0) == -10811,
          "LSRegister: not an application");
    check(registerURL(missing, 0) == -43 && registerURL(NULL, 0) == -50 && registerRef(NULL, 0) == -50, "LSRegister: nothing to register");
    check(registerURL(application, 0) == 0 && registerRef(&applicationRef, 1) == 0, "LSRegister: an application");
    releaseObject(notes);
    releaseObject(application);
    releaseObject(missing);
}

// How many lines the file at a path has once it has at least so many, or
// after ten seconds.
static int linesOf(const char *path, int wanted, char *text, size_t size) {
    int lines = 0;
    for (int tries = 0; tries < 100; tries++) {
        lines = 0;
        text[0] = 0;
        FILE *file = fopen(path, "r");
        if (file != NULL) {
            size_t length = fread(text, 1, size - 1, file);
            text[length] = 0;
            fclose(file);
            for (size_t i = 0; i < length; i++) lines += text[i] == '\n';
        }
        if (lines >= wanted) break;
        usleep(100000);
    }
    return lines;
}

// Opening: an item goes to the desktop's opener, xdg-open, found along PATH.
// What is said of a request that names nothing, or what isn't there, is what
// LSOpenCFURLRef and LSOpenFromURLSpec say on macOS 27.0.1.
static void opening(void) {
    int32_t (*openRef)(const FSRef *, FSRef *) = find("LSOpenFSRef"), (*openURL)(void *, void **) = find("LSOpenCFURLRef");
    int32_t (*openRefSpec)(const void *, FSRef *) = find("LSOpenFromRefSpec"), (*openURLSpec)(const void *, void **) = find("LSOpenFromURLSpec");
    // Core Foundation's, which the library brings with it.
    void *(*makeURLFromString)(void *, void *, void *) = find("CFURLCreateWithString");
    void *(*makeArray)(void *, const void **, long, const void *) = find("CFArrayCreate");
    const void *arrayCallBacks = find("kCFTypeArrayCallBacks");
    if (failures) return;
    struct { const FSRef *appRef; uint32_t numDocs; const FSRef *itemRefs; const void *passThruParams; uint32_t launchFlags; void *asyncRefCon; } refSpec;
    struct { void *appURL; void *itemURLs; const void *passThruParams; uint32_t launchFlags; void *asyncRefCon; } urlSpec;
    check(sizeof refSpec == 24 && sizeof urlSpec == 20, "the launch specifications' layout");

    char notesPath[256], upperPath[256], gonePath[256], tools[256], program[300], log[256], script[600], text[2048];
    snprintf(notesPath, sizeof notesPath, "%s/Notes.txt", folder);
    snprintf(upperPath, sizeof upperPath, "%s/Upper.TXT", folder);
    snprintf(gonePath, sizeof gonePath, "%s/Gone.txt", folder);
    snprintf(tools, sizeof tools, "%s/tools", folder);
    snprintf(program, sizeof program, "%s/xdg-open", tools);
    snprintf(log, sizeof log, "%s/opened", folder);
    mkdir(tools, 0755);
    void *notes = makeURL(NULL, notesPath, (long)strlen(notesPath), 0), *gone = makeURL(NULL, gonePath, (long)strlen(gonePath), 0);
    void *address = makeCString(NULL, "http://example.com/a%20page", 0x08000100);
    void *page = makeURLFromString(NULL, address, NULL);
    FSRef notesRef, both[2], launchedRef;
    void *launched = &launchedRef;
    check(pathMakeRef(notesPath, &notesRef, NULL) == 0 && pathMakeRef(upperPath, &both[0], NULL) == 0, "opening: the references");
    both[1] = notesRef;
    char *oldPath = getenv("PATH") ? strdup(getenv("PATH")) : NULL;

    // What names nothing, or what isn't there, whatever the opener.
    setenv("PATH", tools, 1);
    memset(&launchedRef, 0x55, sizeof launchedRef);
    check(openURL(NULL, &launched) == -50 && launched == NULL && openURL(address, NULL) == -50, "LSOpenCFURLRef with no URL");
    check(openRef(NULL, &launchedRef) == -50 && launchedRef.hidden[0] == 0 && launchedRef.hidden[79] == 0, "LSOpenFSRef with no reference");
    launched = &launchedRef;
    check(openURL(gone, &launched) == -43 && launched == NULL, "LSOpenCFURLRef: a missing item");
    memset(&urlSpec, 0, sizeof urlSpec);
    urlSpec.launchFlags = 1;
    launched = &launchedRef;
    check(openURLSpec(&urlSpec, &launched) == -50 && launched == NULL && openURLSpec(NULL, NULL) == -50, "LSOpenFromURLSpec: nothing to open");
    const void *none[1] = { NULL }, *oneGone[2] = { notes, gone }, *three[3] = { notes, page, notes };
    void *emptyArray = makeArray(NULL, none, 0, arrayCallBacks), *goneArray = makeArray(NULL, oneGone, 2, arrayCallBacks);
    void *threeArray = makeArray(NULL, three, 3, arrayCallBacks);
    urlSpec.itemURLs = emptyArray;
    check(openURLSpec(&urlSpec, NULL) == -50, "LSOpenFromURLSpec: an empty array");
    urlSpec.itemURLs = goneArray;
    check(openURLSpec(&urlSpec, NULL) == -43, "LSOpenFromURLSpec: a missing item");
    urlSpec.itemURLs = NULL;
    urlSpec.appURL = gone;
    check(openURLSpec(&urlSpec, NULL) == -43, "LSOpenFromURLSpec: a missing application");
    urlSpec.itemURLs = notes;
    urlSpec.appURL = NULL;
    check(openURLSpec(&urlSpec, NULL) == -50, "LSOpenFromURLSpec: items that are no array");
    memset(&refSpec, 0, sizeof refSpec);
    refSpec.launchFlags = 1;
    check(openRefSpec(&refSpec, &launchedRef) == -50 && openRefSpec(NULL, NULL) == -50, "LSOpenFromRefSpec: nothing to open");
    refSpec.numDocs = 2;
    check(openRefSpec(&refSpec, NULL) == -50, "LSOpenFromRefSpec: a count with no items");

    // No opener along PATH: nothing can open the item.
    launched = &launchedRef;
    check(openURL(notes, &launched) == -10814 && launched == NULL && openRef(&notesRef, NULL) == -10814, "opening with no opener");

    // An opener of our own, which writes down what it is given.
    snprintf(script, sizeof script, "#!/bin/sh\necho \"$1\" >> '%s'\n", log);
    FILE *file = fopen(program, "w");
    if (file != NULL) { fputs(script, file); fclose(file); }
    chmod(program, 0755);
    // An application can't be told to open anything, and nothing prints.
    urlSpec.appURL = notes;
    urlSpec.itemURLs = threeArray;
    check(openURLSpec(&urlSpec, NULL) == -10814, "LSOpenFromURLSpec: an application named");
    urlSpec.appURL = NULL;
    urlSpec.launchFlags = 3;
    check(openURLSpec(&urlSpec, NULL) == -10814, "LSOpenFromURLSpec: printing");
    refSpec.appRef = &notesRef;
    refSpec.itemRefs = both;
    check(openRefSpec(&refSpec, NULL) == -10814, "LSOpenFromRefSpec: an application named");
    check(linesOf(log, 0, text, sizeof text) == 0, "opening: nothing reached the opener");

    // One at a time, so that the order they are written down in is known.
    launched = &launchedRef;
    check(openURL(notes, &launched) == 0 && launched == NULL, "LSOpenCFURLRef");
    check(linesOf(log, 1, text, sizeof text) == 1 && strstr(text, notesPath) == text, "LSOpenCFURLRef: the item reached the opener");
    check(openURL(page, NULL) == 0 && linesOf(log, 2, text, sizeof text) == 2 && strstr(text, "\nhttp://example.com/a%20page\n") != NULL,
          "LSOpenCFURLRef: a URL that is no file's");
    memset(&launchedRef, 0x55, sizeof launchedRef);
    check(openRef(&both[0], &launchedRef) == 0 && launchedRef.hidden[0] == 0 && launchedRef.hidden[79] == 0, "LSOpenFSRef");
    check(linesOf(log, 3, text, sizeof text) == 3 && strstr(text, upperPath) != NULL, "LSOpenFSRef: the item reached the opener");
    refSpec.appRef = NULL;
    check(openRefSpec(&refSpec, NULL) == 0 && linesOf(log, 5, text, sizeof text) == 5, "LSOpenFromRefSpec");
    urlSpec.launchFlags = 1;
    check(openURLSpec(&urlSpec, &launched) == 0 && launched == NULL && linesOf(log, 8, text, sizeof text) == 8, "LSOpenFromURLSpec");

    if (oldPath != NULL) { setenv("PATH", oldPath, 1); free(oldPath); } else unsetenv("PATH");
    releaseObject(notes);
    releaseObject(gone);
    releaseObject(page);
    releaseObject(address);
    releaseObject(emptyArray);
    releaseObject(goneArray);
    releaseObject(threeArray);
    unlink(program);
    unlink(log);
    rmdir(tools);
}

// Uniform type identifiers. The answers are those of macOS 27.0.1, except
// where the test says otherwise.
static void *constant(const char *name) {
    void **address = find(name);
    return address ? *address : NULL;
}

static void uniformTypes(void) {
    void *(*preferred)(void *, void *, void *) = find("UTTypeCreatePreferredIdentifierForTag");
    void *(*all)(void *, void *, void *) = find("UTTypeCreateAllIdentifiersForTag");
    void *(*tagOf)(void *, void *) = find("UTTypeCopyPreferredTagWithClass");
    Boolean (*equal)(void *, void *) = find("UTTypeEqual"), (*conforms)(void *, void *) = find("UTTypeConformsTo");
    void *(*description)(void *) = find("UTTypeCopyDescription"), *(*declaration)(void *) = find("UTTypeCopyDeclaration");
    void *(*bundle)(void *) = find("UTTypeCopyDeclaringBundleURL");
    // Core Foundation's, which the library brings with it.
    long (*arrayCount)(void *) = find("CFArrayGetCount"), (*dictionaryCount)(void *) = find("CFDictionaryGetCount");
    void *(*arrayValue)(void *, long) = find("CFArrayGetValueAtIndex"), *(*dictionaryValue)(void *, void *) = find("CFDictionaryGetValue");
    if (failures) return;
    void *extension = constant("kUTTagClassFilenameExtension"), *mime = constant("kUTTagClassMIMEType");
    void *osType = constant("kUTTagClassOSType"), *pasteboard = constant("kUTTagClassNSPboardType");
    check(same(extension, "public.filename-extension") && same(mime, "public.mime-type") && same(osType, "com.apple.ostype")
          && same(pasteboard, "com.apple.nspboard-type"), "the tag classes");
    void *identifierKey = constant("kUTTypeIdentifierKey"), *tagsKey = constant("kUTTypeTagSpecificationKey");
    void *conformsKey = constant("kUTTypeConformsToKey"), *descriptionKey = constant("kUTTypeDescriptionKey");
    check(same(constant("kUTExportedTypeDeclarationsKey"), "UTExportedTypeDeclarations")
          && same(constant("kUTImportedTypeDeclarationsKey"), "UTImportedTypeDeclarations") && same(identifierKey, "UTTypeIdentifier")
          && same(tagsKey, "UTTypeTagSpecification") && same(conformsKey, "UTTypeConformsTo") && same(descriptionKey, "UTTypeDescription")
          && same(constant("kUTTypeIconFileKey"), "UTTypeIconFile") && same(constant("kUTTypeReferenceURLKey"), "UTTypeReferenceURL")
          && same(constant("kUTTypeVersionKey"), "UTTypeVersion"), "the declaration keys");

#define TEXT(name, value) void *name = makeCString(NULL, value, 0x0600)
    TEXT(txt, "txt"); TEXT(upperTxt, "TXT"); TEXT(unknown, "qqzz"); TEXT(plist, "plist"); TEXT(empty, ""); TEXT(plainMime, "text/plain");
    TEXT(textType, "TEXT"); TEXT(lowerType, "text"); TEXT(ownClass, "my.class"); TEXT(abc, "abc");
    TEXT(data, "public.data"); TEXT(directory, "public.directory"); TEXT(text, "public.text"); TEXT(upperText, "PUBLIC.TEXT");
    TEXT(plain, "public.plain-text"); TEXT(mixedPlain, "Public.Plain-Text"); TEXT(item, "public.item"); TEXT(content, "public.content");
    TEXT(none, "com.example.none"); TEXT(upperNone, "COM.example.none");

    // A tag to its types.
    void *made = preferred(extension, txt, NULL);
    check(same(made, "public.plain-text"), "UTTypeCreatePreferredIdentifierForTag: an extension");
    releaseObject(made);
    made = preferred(extension, upperTxt, NULL);
    check(same(made, "public.plain-text"), "UTTypeCreatePreferredIdentifierForTag: an extension in capitals");
    releaseObject(made);
    made = preferred(mime, plainMime, NULL);
    check(same(made, "public.plain-text"), "UTTypeCreatePreferredIdentifierForTag: a MIME type");
    releaseObject(made);
    made = preferred(osType, textType, NULL);
    check(same(made, "com.apple.traditional-mac-plain-text"), "UTTypeCreatePreferredIdentifierForTag: an OSType");
    releaseObject(made);
    made = preferred(osType, lowerType, NULL);
    check(same(made, "dyn.agk81k3p2su"), "UTTypeCreatePreferredIdentifierForTag: an OSType in small letters");
    releaseObject(made);
    made = preferred(ownClass, abc, NULL);
    check(same(made, "dyn.arz6w625qqf31gtpbqmvu"), "UTTypeCreatePreferredIdentifierForTag: a class of the program's own");
    releaseObject(made);
    made = preferred(extension, txt, directory);
    check(same(made, "dyn.ah62d4vm4ge81k8dy"), "UTTypeCreatePreferredIdentifierForTag: no type that conforms");
    releaseObject(made);
    void *dynamic = preferred(extension, unknown, NULL), *dynamicData = preferred(extension, unknown, data);
    check(same(dynamic, "dyn.age81c6p4tk") && same(dynamicData, "dyn.ah62d4rv4ge81c6p4tk"), "UTTypeCreatePreferredIdentifierForTag: dynamic types");
    check(preferred(NULL, txt, NULL) == NULL && preferred(extension, NULL, NULL) == NULL,
          "UTTypeCreatePreferredIdentifierForTag: missing arguments");
    // Our own: an empty tag has no type. macOS answers with whatever type an installed program declares with no extension.
    check(preferred(extension, empty, NULL) == NULL && all(extension, empty, NULL) == NULL, "an empty tag");

    void *list = all(extension, plist, NULL);
    check(list != NULL && arrayCount(list) == 4 && same(arrayValue(list, 0), "com.apple.property-list")
          && same(arrayValue(list, 1), "com.apple.xml-property-list") && same(arrayValue(list, 2), "com.apple.binary-property-list")
          && same(arrayValue(list, 3), "com.apple.ascii-property-list"), "UTTypeCreateAllIdentifiersForTag");
    if (list) releaseObject(list);
    list = all(extension, unknown, NULL);
    check(list != NULL && arrayCount(list) == 1 && same(arrayValue(list, 0), "dyn.age81c6p4tk"), "UTTypeCreateAllIdentifiersForTag: a dynamic type");
    if (list) releaseObject(list);
    check(all(extension, NULL, NULL) == NULL && all(NULL, txt, NULL) == NULL, "UTTypeCreateAllIdentifiersForTag: missing arguments");

    // A type to its tags.
    made = tagOf(plain, extension);
    check(same(made, "txt"), "UTTypeCopyPreferredTagWithClass: an extension");
    if (made) releaseObject(made);
    made = tagOf(mixedPlain, mime);
    check(same(made, "text/plain"), "UTTypeCopyPreferredTagWithClass: a MIME type, for an identifier in mixed case");
    if (made) releaseObject(made);
    made = tagOf(dynamic, extension);
    check(same(made, "qqzz"), "UTTypeCopyPreferredTagWithClass: a dynamic type");
    if (made) releaseObject(made);
    check(tagOf(plain, osType) == NULL && tagOf(data, extension) == NULL && tagOf(none, extension) == NULL && tagOf(dynamic, mime) == NULL
          && tagOf(NULL, extension) == NULL && tagOf(plain, NULL) == NULL, "UTTypeCopyPreferredTagWithClass: no tag");

    check(equal(text, text) == 1 && equal(text, upperText) == 1 && equal(text, data) == 0 && equal(none, upperNone) == 1
          && equal(dynamic, dynamic) == 1 && equal(dynamic, dynamicData) == 0, "UTTypeEqual");
    check(equal(NULL, text) == 0 && equal(text, NULL) == 0 && equal(NULL, NULL) == 0, "UTTypeEqual with no identifier");
    check(conforms(plain, text) == 1 && conforms(text, plain) == 0 && conforms(text, text) == 1 && conforms(mixedPlain, upperText) == 1
          && conforms(plain, item) == 1 && conforms(plain, content) == 1, "UTTypeConformsTo");
    check(conforms(none, none) == 1 && conforms(none, data) == 0 && conforms(dynamicData, data) == 1 && conforms(dynamic, data) == 0
          && conforms(dynamic, dynamic) == 1, "UTTypeConformsTo: types nothing declares");
    check(conforms(NULL, text) == 0 && conforms(text, NULL) == 0 && conforms(NULL, NULL) == 0, "UTTypeConformsTo with no identifier");

    made = description(plain);
    check(same(made, "text"), "UTTypeCopyDescription");
    if (made) releaseObject(made);
    check(description(none) == NULL && description(dynamic) == NULL && description(NULL) == NULL, "UTTypeCopyDescription: no description");

    void *declared = declaration(plain);
    check(declared != NULL && dictionaryCount(declared) == 4 && same(dictionaryValue(declared, identifierKey), "public.plain-text")
          && same(dictionaryValue(declared, descriptionKey), "text"), "UTTypeCopyDeclaration");
    if (declared) {
        void *parents = dictionaryValue(declared, conformsKey), *tags = dictionaryValue(declared, tagsKey);
        check(parents != NULL && arrayCount(parents) == 1 && same(arrayValue(parents, 0), "public.text"), "UTTypeCopyDeclaration: what it conforms to");
        void *extensions = tags ? dictionaryValue(tags, extension) : NULL, *mimes = tags ? dictionaryValue(tags, mime) : NULL;
        check(tags != NULL && dictionaryCount(tags) == 2 && extensions != NULL && arrayCount(extensions) == 2 && same(arrayValue(extensions, 0), "txt")
              && same(arrayValue(extensions, 1), "text") && mimes != NULL && arrayCount(mimes) == 1 && same(arrayValue(mimes, 0), "text/plain"),
              "UTTypeCopyDeclaration: the tags");
        releaseObject(declared);
    }
    // A type that conforms to nothing has no such key, and its tags are an empty dictionary.
    declared = declaration(item);
    check(declared != NULL && dictionaryValue(declared, conformsKey) == NULL && dictionaryValue(declared, tagsKey) != NULL
          && dictionaryCount(dictionaryValue(declared, tagsKey)) == 0 && same(dictionaryValue(declared, descriptionKey), "item"),
          "UTTypeCopyDeclaration: a type with no tags");
    if (declared) releaseObject(declared);
    check(declaration(none) == NULL && declaration(dynamicData) == NULL && declaration(NULL) == NULL, "UTTypeCopyDeclaration: not declared");
    // Our own for a declared type: no bundle declares the system's types here.
    check(bundle(plain) == NULL && bundle(none) == NULL && bundle(dynamic) == NULL && bundle(NULL) == NULL, "UTTypeCopyDeclaringBundleURL");

    void *texts[] = { txt, upperTxt, unknown, plist, empty, plainMime, textType, lowerType, ownClass, abc, data, directory, text, upperText, plain,
        mixedPlain, item, content, none, upperNone, dynamic, dynamicData };
    for (size_t i = 0; i < sizeof texts / sizeof *texts; i++) if (texts[i]) releaseObject(texts[i]);
#undef TEXT
}

static void items(void) {
    nameForURL = find("LSCopyDisplayNameForURL");
    nameForRef = find("LSCopyDisplayNameForRef");
    infoForURL = find("LSCopyItemInfoForURL");
    infoForRef = find("LSCopyItemInfoForRef");
    // CarbonCore's and Core Foundation's, which the library brings with it.
    pathMakeRef = find("FSPathMakeRef");
    makeURL = find("CFURLCreateFromFileSystemRepresentation");
    makeCString = find("CFStringCreateWithCString");
    equalObjects = find("CFEqual");
    if (failures) return;
    strcpy(folder, "/tmp/LaunchServicesLoad32.XXXXXX");
    if (mkdtemp(folder) == NULL) {
        check(0, "a folder for the items");
        return;
    }
    makeFile("Notes.txt"); makeFile("Upper.TXT"); makeFile("no extension"); makeFile("trailing."); makeFile(".hidden"); makeFile(".a.txt");
    makeFile("a:b.txt"); makeFile("file.app");
    makeFolder("Folder"); makeFolder("Dir.txt"); makeFolder(".dotdir"); makeFolder("Plain.bundle"); makeFolder("Some.framework");
    makeFolder("Thing.app"); makeFolder("Thing2.APP"); makeFolder(".Hid.app");
    makeLink("link-to-file"); makeLink("link.txt"); makeLink(".dotlink");

    check(itemIs("Notes.txt", "Notes.txt", 0x1, "txt") && itemIs("Upper.TXT", "Upper.TXT", 0x1, "TXT")
          && itemIs("no extension", "no extension", 0x1, NULL) && itemIs("trailing.", "trailing.", 0x1, NULL), "items: plain files");
    check(itemIs(".hidden", ".hidden", 0x41, NULL) && itemIs(".a.txt", ".a.txt", 0x41, "txt") && itemIs(".dotdir", ".dotdir", 0x48, NULL)
          && itemIs(".dotlink", ".dotlink", 0x70, NULL), "items: invisible items");
    check(itemIs("Folder", "Folder", 0x8, NULL) && itemIs("Dir.txt", "Dir.txt", 0x8, "txt")
          && itemIs("Some.framework", "Some.framework", 0x8, "framework") && itemIs("Plain.bundle", "Plain.bundle", 0xA, "bundle"),
          "items: folders");
    check(itemIs("link-to-file", "link-to-file", 0x30, NULL) && itemIs("link.txt", "link.txt", 0x30, "txt"), "items: symbolic links");
    check(itemIs("Thing.app", "Thing", 0x0050008E, "app") && itemIs("Thing2.APP", "Thing2", 0x0050008E, "app")
          && itemIs("file.app", "file", 0x00500085, "app") && itemIs(".Hid.app", ".Hid", 0x005000CE, "app"), "items: applications");
    check(itemIs("a:b.txt", "a/b.txt", 0x1, "txt"), "items: a colon");

    char path[256];
    int thing = 0;
    void *untouched = &thing, *name = untouched;
    LSItemInfoRecord record;
    snprintf(path, sizeof path, "%s/missing.txt", folder);
    void *missing = makeURL(NULL, path, (long)strlen(path), 0);
    memset(&record, 0x55, sizeof record);
    check(nameForURL(missing, &name) == -43 && name == untouched, "LSCopyDisplayNameForURL: nothing there");
    check(infoForURL(missing, 0xFFFFFFFFu, &record) == -43 && record.flags == 0 && record.filetype == 0 && record.extension == NULL,
          "LSCopyItemInfoForURL: nothing there");
    releaseObject(missing);

    snprintf(path, sizeof path, "%s/Notes.txt", folder);
    void *notes = makeURL(NULL, path, (long)strlen(path), 0);
    memset(&record, 0x55, sizeof record);
    check(infoForURL(notes, 0x4, &record) == 0 && record.flags == 0x1 && record.extension == NULL && record.filetype == 0,
          "LSCopyItemInfoForURL: the flags alone");
    memset(&record, 0x55, sizeof record);
    check(infoForURL(notes, 0x1, &record) == 0 && record.flags == 0x1 && same(record.extension, "txt"), "LSCopyItemInfoForURL: the extension alone");
    if (record.extension) releaseObject(record.extension);
    check(nameForURL(NULL, &name) == -50 && name == untouched && nameForURL(notes, NULL) == -50 && infoForURL(notes, 0xFFFFFFFFu, NULL) == -50
          && infoForURL(NULL, 0xFFFFFFFFu, &record) == -50 && nameForRef(NULL, &name) == -50 && infoForRef(NULL, 0xFFFFFFFFu, &record) == -50,
          "items: missing arguments");
    releaseObject(notes);
    void *root = makeURL(NULL, "/", 1, 1);
    memset(&record, 0x55, sizeof record);
    check(infoForURL(root, 0xFFFFFFFFu, &record) == 0 && record.flags == 0x1008 && record.extension == NULL, "LSCopyItemInfoForURL: the root");
    releaseObject(root);

    kinds();
    hidingAndRegistering();
    opening();
    uniformTypes();

    static const char *const made[] = { "Notes.txt", "Upper.TXT", "no extension", "trailing.", ".hidden", ".a.txt", "a:b.txt", "file.app",
        "link-to-file", "link.txt", ".dotlink" };
    static const char *const madeFolders[] = { "Folder", "Dir.txt", ".dotdir", "Plain.bundle", "Some.framework", "Thing.app", "Thing2.APP", ".Hid.app" };
    for (size_t i = 0; i < sizeof made / sizeof *made; i++) { snprintf(path, sizeof path, "%s/%s", folder, made[i]); unlink(path); }
    for (size_t i = 0; i < sizeof madeFolders / sizeof *madeFolders; i++) { snprintf(path, sizeof path, "%s/%s", folder, madeFolders[i]); rmdir(path); }
    rmdir(folder);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: Load32 <libLaunchServices.so>\n");
        return 2;
    }
    library = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    if (library == NULL) {
        printf("dlopen: %s\n", dlerror());
        return 1;
    }
    for (size_t i = 0; i < sizeof exports / sizeof *exports; i++) find(exports[i]);
    if (failures) return 1;
    extensions();
    applications();
    typeStrings();
    items();
    if (failures) return 1;
    printf("LaunchServices: the file name extensions, the searches for an application, the type strings, the items, their kinds and hidden extensions, opening, and the uniform types passed\n");
    return 0;
}
