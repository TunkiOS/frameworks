// Opens the 32-bit Linux LaunchServices as a loader would, by its path, and
// calls what it has: where a file name's extension starts, and the searches
// for an application, which find none because there is no database of them.
// Then an OSType as the string of a type's tag, and back.
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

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
    if (failures) return 1;
    printf("LaunchServices: the file name extensions, the searches for an application and the type strings passed\n");
    return 0;
}
