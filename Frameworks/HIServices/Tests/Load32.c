// Opens the Linux HIServices as a loader would, by its path, and makes,
// combines and changes shapes. What is expected is what macOS 27.0.1's library
// does with the same program, its CGFloats doubles.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// A CGFloat is a double where pointers are of 64 bits, and a float elsewhere.
#if defined(__LP64__)
typedef double CGFloat;
#else
typedef float CGFloat;
#endif

typedef struct { CGFloat x, y, width, height; } CGRect;
typedef struct { CGFloat x, y; } CGPoint;
typedef struct { int16_t top, left, bottom, right; } Rect;
typedef const void *Shape;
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

// A promise keeper: puts the text "kept" for the flavor asked for, and counts.
static int kept;
static const void *keptContext;
static int32_t (*putFlavor)(const void *, void *, const void *, const void *, uint32_t);
static const void *(*makeData)(const void *, const uint8_t *, long);
static int32_t keepPromise(const void *pasteboard, void *item, const void *flavor, void *context) {
    kept++;
    keptContext = context;
    const void *data = makeData(NULL, (const uint8_t *)"kept", 4);
    return putFlavor(pasteboard, item, flavor, data, 0);
}

// The Pasteboard Manager: references of a name share contents, which one of them owns.
static void pasteboards(void) {
    int32_t (*create)(const void *, const void **) = find("PasteboardCreate");
    uint32_t (*synchronize)(const void *) = find("PasteboardSynchronize");
    int32_t (*clear)(const void *) = find("PasteboardClear");
    int32_t (*copyName)(const void *, const void **) = find("PasteboardCopyName");
    int32_t (*itemCount)(const void *, unsigned long *) = find("PasteboardGetItemCount");
    int32_t (*itemIdentifier)(const void *, long, void **) = find("PasteboardGetItemIdentifier");
    int32_t (*copyFlavors)(const void *, void *, const void **) = find("PasteboardCopyItemFlavors");
    int32_t (*flavorFlags)(const void *, void *, const void *, uint32_t *) = find("PasteboardGetItemFlavorFlags");
    int32_t (*copyData)(const void *, void *, const void *, const void **) = find("PasteboardCopyItemFlavorData");
    int32_t (*setKeeper)(const void *, int32_t (*)(const void *, void *, const void *, void *), void *) = find("PasteboardSetPromiseKeeper");
    int32_t (*resolve)(const void *) = find("PasteboardResolvePromises");
    int32_t (*setLocation)(const void *, const void *) = find("PasteboardSetPasteLocation");
    int32_t (*copyLocation)(const void *, const void **) = find("PasteboardCopyPasteLocation");
    unsigned long (*typeOf)(const void *) = find("CFGetTypeID");
    unsigned long (*pasteboardType)(void) = find("PasteboardGetTypeID");
    const void *(*string)(const void *, const char *, uint32_t) = find("CFStringCreateWithCString");
    Boolean (*equal)(const void *, const void *) = find("CFEqual");
    void (*release)(const void *) = find("CFRelease");
    long (*dataLength)(const void *) = find("CFDataGetLength");
    const uint8_t *(*dataBytes)(const void *) = find("CFDataGetBytePtr");
    long (*arrayCount)(const void *) = find("CFArrayGetCount");
    const void *(*arrayValue)(const void *, long) = find("CFArrayGetValueAtIndex");
    const void *(*makeURL)(const void *, const void *, const void *) = find("CFURLCreateWithString");
    putFlavor = find("PasteboardPutItemFlavor");
    makeData = find("CFDataCreate");
    if (failures) return;

    // kCFStringEncodingUTF8.
    const void *name = string(NULL, "org.tunki.test.board", 0x08000100), *text = string(NULL, "public.utf8-plain-text", 0x08000100);
    const void *late = string(NULL, "org.tunki.late", 0x08000100), *other = string(NULL, "org.tunki.other", 0x08000100);
    const void *writer = NULL, *reader = NULL, *unique = NULL, *gotName = NULL;
    check(create(name, &writer) == 0 && create(name, &reader) == 0 && create(NULL, &unique) == 0 && writer && reader && unique
          && writer != reader && create(name, NULL) == -50, "PasteboardCreate");
    check(typeOf(writer) == pasteboardType(), "PasteboardGetTypeID");
    check(copyName(reader, &gotName) == 0 && equal(gotName, name), "PasteboardCopyName");
    release(gotName);

    void *first = (void *)1, *second = (void *)2, *found = NULL;
    const void *hello = makeData(NULL, (const uint8_t *)"hello", 5);
    check(putFlavor(writer, first, text, hello, 0) == -25135, "putting before clearing");
    check(clear(writer) == 0 && synchronize(writer) == 2, "PasteboardClear");
    check(putFlavor(writer, first, text, hello, 1) == 0 && putFlavor(writer, second, other, hello, 0) == 0
          && putFlavor(writer, first, text, hello, 0) == -25134, "PasteboardPutItemFlavor");
    check(putFlavor(writer, first, late, NULL, 0) == -25136, "a promise with no keeper");

    unsigned long count = 99;
    check(itemCount(reader, &count) == -25130, "reading before synchronizing");
    check(synchronize(reader) == 1 && synchronize(reader) == 0, "PasteboardSynchronize");
    check(itemCount(reader, &count) == 0 && count == 2, "PasteboardGetItemCount");
    check(itemIdentifier(reader, 2, &found) == 0 && found == second && itemIdentifier(reader, 3, &found) == -25131
          && itemIdentifier(reader, 0, &found) == -25131, "PasteboardGetItemIdentifier");
    uint32_t flags = 99;
    check(flavorFlags(reader, first, text, &flags) == 0 && flags == 1 && flavorFlags(reader, first, other, &flags) == -25133
          && flavorFlags(reader, (void *)3, text, &flags) == -25132, "PasteboardGetItemFlavorFlags");
    const void *data = NULL, *flavors = NULL;
    check(copyData(reader, first, text, &data) == 0 && data && dataLength(data) == 5 && memcmp(dataBytes(data), "hello", 5) == 0,
          "PasteboardCopyItemFlavorData");
    if (data) release(data);

    // A promised flavor's data comes from the owner's keeper when it is first asked for.
    int context = 0;
    check(setKeeper(writer, keepPromise, &context) == 0 && putFlavor(writer, first, late, NULL, 0) == 0, "PasteboardSetPromiseKeeper");
    // After the item's own flavors come the other plain text flavors its text can be given in.
    const void *unicode = string(NULL, "public.utf16-plain-text", 0x08000100), *roman = string(NULL, "com.apple.traditional-mac-plain-text", 0x08000100);
    check(copyFlavors(reader, first, &flavors) == 0 && flavors && arrayCount(flavors) == 5 && equal(arrayValue(flavors, 0), text)
          && equal(arrayValue(flavors, 1), late) && equal(arrayValue(flavors, 2), unicode) && equal(arrayValue(flavors, 4), roman),
          "PasteboardCopyItemFlavors");
    if (flavors) release(flavors);
    // kPasteboardFlavorSystemTranslated is 1 << 8. The second item has no text, so none of these.
    const void *translated = NULL;
    flags = 99;
    check(flavorFlags(reader, first, roman, &flags) == 0 && flags == 0x100 && flavorFlags(reader, second, roman, &flags) == -25133,
          "a translated flavor's flags");
    check(copyData(reader, first, roman, &translated) == 0 && translated && dataLength(translated) == 5
          && memcmp(dataBytes(translated), "hello", 5) == 0, "text in another plain text flavor");
    if (translated) release(translated);
    translated = NULL;
    check(copyData(reader, first, unicode, &translated) == 0 && translated && dataLength(translated) == 10
          && ((const uint8_t *)dataBytes(translated))[0] + ((const uint8_t *)dataBytes(translated))[1] == 'h', "text as UTF-16");
    if (translated) release(translated);
    release(unicode);
    release(roman);
    // kPasteboardFlavorPromised is 1 << 9.
    check(flavorFlags(reader, first, late, &flags) == 0 && flags == 1 << 9 && kept == 0, "a promised flavor's flags");
    data = NULL;
    check(copyData(reader, first, late, &data) == 0 && data && dataLength(data) == 4 && memcmp(dataBytes(data), "kept", 4) == 0
          && kept == 1 && keptContext == &context, "a promise kept");
    if (data) release(data);
    check(putFlavor(writer, second, late, NULL, 0) == 0 && resolve(NULL) == 0 && kept == 2 && resolve(writer) == 0 && kept == 2,
          "PasteboardResolvePromises");

    // Another reference that clears takes the contents from their owner.
    check(clear(reader) == 0 && synchronize(reader) == 2 && synchronize(writer) == 1 && itemCount(writer, &count) == 0 && count == 0
          && putFlavor(writer, first, text, hello, 0) == -25135, "clearing from another reference");
    check(itemCount(unique, &count) == 0 && count == 0, "a pasteboard of a unique name");

    const void *place = string(NULL, "file:///tmp/", 0x08000100), *url = makeURL(NULL, place, NULL), *gotURL = NULL;
    check(copyLocation(reader, &gotURL) == -50 && gotURL == NULL, "no paste location");
    check(setLocation(reader, url) == 0 && copyLocation(writer, &gotURL) == 0 && gotURL && equal(gotURL, url), "PasteboardSetPasteLocation");
    if (gotURL) release(gotURL);
    release(url);
    release(place);
    release(hello);
    release(writer);
    release(reader);
    release(unique);
    release(name);
    release(text);
    release(late);
    release(other);
}

static int32_t (*enumerate)(Shape, uint32_t, int32_t (*)(int, Shape, const CGRect *, void *), void *);

typedef struct { char text[256]; int failAt; } Heard;

static int32_t hear(int message, Shape shape, const CGRect *rect, void *data) {
    Heard *heard = data;
    size_t used = strlen(heard->text);
    (void)shape;
    if (message == 2) snprintf(heard->text + used, sizeof heard->text - used, "[%g %g %g %g]", rect->x, rect->y, rect->width, rect->height);
    else snprintf(heard->text + used, sizeof heard->text - used, "%d%s", message, rect ? "!" : "");
    return message == heard->failAt ? -7 : 0;
}

static void expectShape(Shape shape, uint32_t options, const char *expected, const char *what) {
    Heard heard = { "", 0 };
    int32_t status = enumerate(shape, options, hear, &heard);
    if (status == 0 && strcmp(heard.text, expected) == 0) return;
    printf("FAIL %s: %d %s\n", what, status, heard.text);
    failures++;
}

#if !defined(__LP64__)
// The Icon Utilities, which only the 32-bit library has: a suite with one
// 'ICN#', black in its top left quarter and masked there.
typedef struct { int16_t v, h; } Point;
typedef struct { uint16_t red, green, blue; } RGBColor;
typedef void **Handle;

static int visits;
static uint32_t visited[4];
static Handle visitedWith[4];
static int16_t visit(uint32_t type, Handle *icon, void *data) {
    if (visits < 4) {
        visited[visits] = type;
        visitedWith[visits] = *icon;
    }
    visits++;
    return data != NULL && visits == 1 ? -7 : 0;
}

static Handle cached;
static int asked;
static Handle give(uint32_t type, void *data) {
    asked++;
    return type == 'ICN#' && data == &cached ? cached : NULL;
}

static void icons(void) {
    Handle (*newHandle)(long) = find("NewHandle");
    void (*disposeHandle)(Handle) = find("DisposeHandle");
    long (*handleSize)(Handle) = find("GetHandleSize");
    int16_t (*newSuite)(Handle *) = find("NewIconSuite");
    int16_t (*add)(Handle, Handle, uint32_t) = find("AddIconToSuite");
    int16_t (*get)(Handle *, Handle, uint32_t) = find("GetIconFromSuite");
    int16_t (*forEach)(Handle, uint32_t, void *, void *) = find("ForEachIconDo");
    int16_t (*disposeSuite)(Handle, Boolean) = find("DisposeIconSuite");
    int16_t (*suiteLabel)(Handle) = find("GetSuiteLabel");
    int16_t (*setSuiteLabel)(Handle, int16_t) = find("SetSuiteLabel");
    int16_t (*label)(int16_t, RGBColor *, unsigned char *) = find("GetLabel");
    int16_t (*suiteOfID)(Handle *, int16_t, uint32_t) = find("GetIconSuite");
    Handle (*icon)(int16_t) = find("GetIcon");
    int16_t (*makeCache)(Handle *, void *, void *) = find("MakeIconCache");
    int16_t (*loadCache)(const Rect *, int16_t, int16_t, Handle) = find("LoadIconCache");
    int16_t (*cacheData)(Handle, void **) = find("GetIconCacheData");
    int16_t (*setCacheData)(Handle, void *) = find("SetIconCacheData");
    int16_t (*cacheProc)(Handle, void **) = find("GetIconCacheProc");
    int16_t (*setCacheProc)(Handle, void *) = find("SetIconCacheProc");
    void *(*newActionUPP)(void *) = find("NewIconActionUPP");
    void *(*newGetterUPP)(void *) = find("NewIconGetterUPP");
    int16_t (*invokeAction)(uint32_t, Handle *, void *, void *) = find("InvokeIconActionUPP");
    Handle (*invokeGetter)(uint32_t, void *, void *) = find("InvokeIconGetterUPP");
    int16_t (*plotSuite)(const Rect *, int16_t, int16_t, Handle) = find("PlotIconSuite");
    int16_t (*plotMethod)(const Rect *, int16_t, int16_t, void *, void *) = find("PlotIconMethod");
    int16_t (*plotID)(const Rect *, int16_t, int16_t, int16_t) = find("PlotIconID");
    int16_t (*plotHandle)(const Rect *, int16_t, int16_t, Handle) = find("PlotIconHandle");
    int16_t (*plotSmall)(const Rect *, int16_t, int16_t, Handle) = find("PlotSICNHandle");
    void (*plotIcon)(const Rect *, Handle) = find("PlotIcon");
    Boolean (*pointInSuite)(Point, const Rect *, int16_t, Handle) = find("PtInIconSuite");
    Boolean (*pointInMethod)(Point, const Rect *, int16_t, void *, void *) = find("PtInIconMethod");
    Boolean (*pointInID)(Point, const Rect *, int16_t, int16_t) = find("PtInIconID");
    Boolean (*rectInSuite)(const Rect *, const Rect *, int16_t, Handle) = find("RectInIconSuite");
    Boolean (*rectInMethod)(const Rect *, const Rect *, int16_t, void *, void *) = find("RectInIconMethod");
    Boolean (*rectInID)(const Rect *, const Rect *, int16_t, int16_t) = find("RectInIconID");
    int16_t (*suiteRegion)(void *, const Rect *, int16_t, Handle) = find("IconSuiteToRgn");
    int16_t (*methodRegion)(void *, const Rect *, int16_t, void *, void *) = find("IconMethodToRgn");
    int16_t (*idRegion)(void *, const Rect *, int16_t, int16_t) = find("IconIDToRgn");
    int16_t (*suiteFamily)(Handle, uint32_t, Handle *) = find("IconSuiteToIconFamily");
    int16_t (*familySuite)(Handle, uint32_t, Handle *) = find("IconFamilyToIconSuite");
    int16_t (*familyData)(Handle, uint32_t, Handle) = find("GetIconFamilyData");
    int16_t (*setFamilyData)(Handle, uint32_t, Handle) = find("SetIconFamilyData");
    void *(*newRegion)(void) = find("NewRgn");
    void (*disposeRegion)(void *) = find("DisposeRgn");
    Rect *(*regionBounds)(void *, Rect *) = find("GetRegionBounds");
    int16_t (*newWorld)(void **, int16_t, const Rect *, void *, void *, uint32_t) = find("NewGWorld");
    void (*disposeWorld)(void *) = find("DisposeGWorld");
    void (*getPort)(void **) = find("GetPort");
    void (*setPort)(void *) = find("SetPort");
    void (*eraseRect)(const Rect *) = find("EraseRect");
    void (*pixel)(int16_t, int16_t, RGBColor *) = find("GetCPixel");
    if (failures) return;

    const Rect whole = { 0, 0, 32, 32 }, inside = { 4, 4, 8, 8 }, outside = { 20, 20, 30, 30 };
    const Point in = { 5, 5 }, out = { 20, 20 };
    Handle large = newHandle(256), suite = NULL, found = (Handle)&suite, none = NULL;
    memset(*large, 0, 256);
    for (int row = 0; row < 16; row++) {
        memset((uint8_t *)*large + row * 4, 0xFF, 2);
        memset((uint8_t *)*large + 128 + row * 4, 0xFF, 2);
    }

    // Suites: a handle of 76 bytes, which holds the types of icons and no other.
    check(newSuite(&suite) == 0 && suite != NULL && handleSize(suite) == 76 && newSuite(NULL) == -50, "NewIconSuite");
    check(suiteLabel(suite) == 0 && setSuiteLabel(suite, 8) == -50 && setSuiteLabel(suite, 3) == 0 && suiteLabel(suite) == 3
          && setSuiteLabel(large, 1) == -50, "SetSuiteLabel");
    check(add(large, suite, 'ICN#') == 0 && add(large, suite, 'junk') == -50 && add(large, large, 'ICN#') == -50, "AddIconToSuite");
    check(get(&found, suite, 'ICN#') == 0 && found == large, "GetIconFromSuite");
    check(get(&found, suite, 'icl8') == 0 && found == NULL, "GetIconFromSuite: a type the suite hasn't");
    found = large;
    check(get(&found, suite, 'junk') == -50 && found == NULL && get(&found, large, 'ICN#') == -50, "GetIconFromSuite: no such type");
    // Each type of the selector in order, with NULL for what the suite hasn't; an error stops the walk.
    check(forEach(suite, 0x00000003, visit, NULL) == 0 && visits == 2 && visited[0] == 'ICN#' && visitedWith[0] == large
          && visited[1] == 'icl4' && visitedWith[1] == NULL, "ForEachIconDo");
    visits = 0;
    check(forEach(suite, 0x00000003, visit, &visits) == -7 && visits == 1 && forEach(suite, 3, NULL, NULL) == -50, "ForEachIconDo: an error stops it");
    check(newActionUPP(visit) == (void *)visit && newGetterUPP(give) == (void *)give, "NewIconActionUPP");
    visits = 0;
    check(invokeAction('ICN#', &large, NULL, visit) == 0 && visits == 1 && invokeAction('ICN#', &large, NULL, NULL) == -50, "InvokeIconActionUPP");

    // The labels.
    RGBColor tint = { 1, 2, 3 };
    unsigned char name[256] = { 0 };
    check(label(8, &tint, name) == -50 && tint.red == 1 && name[0] == 0 && label(-1, &tint, name) == -50, "GetLabel: past the last");
    check(label(1, &tint, name) == 0 && name[0] > 0 && (tint.red != 1 || tint.green != 2 || tint.blue != 3) && label(0, NULL, NULL) == 0, "GetLabel");

    // The mask: the top left quarter of the icon where it is plotted.
    void *region = newRegion();
    Rect bounds = { 9, 9, 9, 9 };
    check(suiteRegion(region, &whole, 0, suite) == 0, "IconSuiteToRgn");
    regionBounds(region, &bounds);
    check(bounds.top == 0 && bounds.left == 0 && bounds.bottom == 16 && bounds.right == 16, "IconSuiteToRgn: the mask");
    check(pointInSuite(in, &whole, 0, suite) && !pointInSuite(out, &whole, 0, suite) && !pointInSuite(in, &whole, 0, large), "PtInIconSuite");
    check(rectInSuite(&inside, &whole, 0, suite) && !rectInSuite(&outside, &whole, 0, suite), "RectInIconSuite");

    // Plotting in the current port, which is white: black where the icon is, and nothing past its mask.
    void *world = NULL, *before = NULL;
    RGBColor at = { 1, 1, 1 }, past = { 1, 1, 1 };
    getPort(&before);
    check(newWorld(&world, 32, &whole, NULL, NULL, 0) == 0 && world != NULL, "NewGWorld");
    setPort(world);
    eraseRect(&whole);
    check(plotSuite(&whole, 0, 0, suite) == 0 && plotSuite(NULL, 0, 0, suite) == -50 && plotSuite(&whole, 0, 0, large) == -50, "PlotIconSuite");
    pixel(5, 5, &at);
    pixel(20, 20, &past);
    check(at.red == 0 && at.green == 0 && at.blue == 0 && past.red == 0xFFFF && past.green == 0xFFFF && past.blue == 0xFFFF, "PlotIconSuite: the pixels");
    eraseRect(&whole);
    check(plotHandle(&whole, 0, 0, large) == 0 && plotHandle(&whole, 0, 0, NULL) == -50, "PlotIconHandle");
    pixel(5, 5, &at);
    pixel(20, 20, &past);
    check(at.red == 0 && past.red == 0xFFFF, "PlotIconHandle: the pixels");
    // An 'ICON' has no mask: PlotIcon shows all of it, white too.
    Handle plain = newHandle(128), scrap = newHandle(10);
    memset(*plain, 0, 128);
    memset(*plain, 0xFF, 2);
    eraseRect(&whole);
    plotIcon(&whole, plain);
    pixel(5, 0, &at);
    pixel(20, 20, &past);
    check(at.red == 0 && past.red == 0xFFFF, "PlotIcon");
    check(plotHandle(&whole, 0, 0, plain) == 0 && plotHandle(&whole, 0, 0, scrap) == 0, "PlotIconHandle: an 'ICON', and too little for one");
    check(plotSmall(&whole, 0, 0, scrap) == 0 && plotSmall(&whole, 0, 0, NULL) == -50, "PlotSICNHandle");

    // An icon cache asks its getter for what it hasn't, and LoadIconCache keeps what it gives.
    Handle cache = NULL;
    void *data = NULL, *procedure = NULL;
    cached = large;
    check(makeCache(&cache, give, &cached) == 0 && cache != NULL && makeCache(NULL, give, NULL) == -50, "MakeIconCache");
    check(cacheData(cache, &data) == 0 && data == &cached && cacheProc(cache, &procedure) == 0 && procedure == (void *)give
          && cacheData(suite, &data) == -50 && cacheProc(suite, &procedure) == -50, "GetIconCacheData");
    check(get(&found, cache, 'ICN#') == 0 && found == NULL && asked == 0, "GetIconFromSuite: a cache's getter isn't asked");
    check(pointInSuite(in, &whole, 0, cache) && asked > 0, "PtInIconSuite: a cache");
    check(get(&found, cache, 'ICN#') == 0 && found == NULL, "PtInIconSuite: keeps nothing");
    check(loadCache(&whole, 0, 0, cache) == 0 && get(&found, cache, 'ICN#') == 0 && found == large && loadCache(&whole, 0, 0, suite) == 0
          && loadCache(NULL, 0, 0, cache) == -50, "LoadIconCache");
    check(setCacheData(cache, NULL) == 0 && cacheData(cache, &data) == 0 && data == NULL && setCacheProc(cache, NULL) == 0
          && cacheProc(cache, &procedure) == 0 && procedure == NULL && setCacheData(suite, NULL) == -50, "SetIconCacheData");
    check(disposeSuite(cache, 0) == 0, "DisposeIconSuite: a cache");

    // A getter alone.
    check(plotMethod(&whole, 0, 0, give, &cached) == 0 && plotMethod(&whole, 0, 0, give, NULL) == -1000 && plotMethod(&whole, 0, 0, NULL, NULL) == -50,
          "PlotIconMethod");
    check(pointInMethod(in, &whole, 0, give, &cached) && !pointInMethod(out, &whole, 0, give, &cached) && !pointInMethod(in, &whole, 0, give, NULL),
          "PtInIconMethod");
    check(rectInMethod(&inside, &whole, 0, give, &cached) && !rectInMethod(&outside, &whole, 0, give, &cached), "RectInIconMethod");
    check(methodRegion(region, &whole, 0, give, &cached) == 0 && methodRegion(region, &whole, 0, give, NULL) == -1000, "IconMethodToRgn");
    check(invokeGetter('ICN#', &cached, give) == large && invokeGetter('ICN#', &cached, NULL) == NULL, "InvokeIconGetterUPP");

    // Resources: there is no resource file here, so an ID has no icon.
    Handle ofID = NULL;
    check(icon(128) == NULL && suiteOfID(&ofID, 128, 0xFFFFFFFF) == 0 && ofID != NULL, "GetIconSuite: no resources");
    check(get(&found, ofID, 'ICN#') == 0 && found == NULL && plotSuite(&whole, 0, 0, ofID) == -1000 && suiteRegion(region, &whole, 0, ofID) == -1000,
          "PlotIconSuite: an empty suite");
    check(disposeSuite(ofID, 1) == 0, "DisposeIconSuite: an empty suite");
    check(plotID(&whole, 0, 0, 128) == -1000 && idRegion(region, &whole, 0, 128) == -1000 && !pointInID(in, &whole, 0, 128)
          && !rectInID(&inside, &whole, 0, 128), "PlotIconID: no resources");
    setPort(before);
    disposeWorld(world);
    disposeRegion(region);

    // Icon families: the suite's members as an 'icns', and back as new handles.
    Handle family = NULL, copy = newHandle(0), fromFamily = NULL, member = NULL;
    check(suiteFamily(suite, 0xFFFFFFFF, &family) == 0 && family != NULL && handleSize(family) >= 8 + 8 + 256
          && memcmp(*family, "icns", 4) == 0 && suiteFamily(large, 0xFFFFFFFF, &none) == -50, "IconSuiteToIconFamily");
    check(familyData(family, 'ICN#', copy) == 0 && handleSize(copy) == 256 && memcmp(*copy, *large, 256) == 0, "GetIconFamilyData");
    check(familyData(family, 'icl8', copy) == -50 && handleSize(copy) == 0 && familyData(large, 'ICN#', copy) == -50, "GetIconFamilyData: no such member");
    check(familySuite(family, 0xFFFFFFFF, &fromFamily) == 0 && fromFamily != NULL && get(&member, fromFamily, 'ICN#') == 0 && member != NULL
          && member != large && handleSize(member) == 256 && memcmp(*member, *large, 256) == 0 && familySuite(large, 0xFFFFFFFF, &none) == -50,
          "IconFamilyToIconSuite");
    check(setFamilyData(family, 'ICN#', NULL) == 0 && familyData(family, 'ICN#', copy) == -50 && setFamilyData(family, 'ICN#', large) == 0
          && familyData(family, 'ICN#', copy) == 0 && handleSize(copy) == 256 && setFamilyData(large, 'ICN#', large) == -50, "SetIconFamilyData");
    check(disposeSuite(fromFamily, 1) == 0 && disposeSuite(suite, 0) == 0 && disposeSuite(suite, 0) == -50 && disposeSuite(NULL, 0) == -50,
          "DisposeIconSuite");
    disposeHandle(family);
    disposeHandle(copy);
    disposeHandle(plain);
    disposeHandle(scrap);
    disposeHandle(large);
}

// A 2 by 2 'cicn' of 8 bits a pixel: red and blue in its table, its mask the left column, and the pixels red, blue,
// blue, red.
static const uint8_t colorIcon[] = {
    0, 0, 0, 0,  0x80, 2,  0, 0, 0, 0, 0, 2, 0, 2,  0, 0,  0, 0,  0, 0, 0, 0,  0, 0x48, 0, 0,  0, 0x48, 0, 0,
    0, 0,  0, 8,  0, 1,  0, 8,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,
    0, 0, 0, 0,  0, 2,  0, 0, 0, 0, 0, 2, 0, 2,
    0, 0, 0, 0,  0, 2,  0, 0, 0, 0, 0, 2, 0, 2,
    0, 0, 0, 0,
    0x80, 0, 0x80, 0,
    0, 0, 0, 0,
    0, 0, 0, 0,  0, 0,  0, 1,  0, 0, 0xFF, 0xFF, 0, 0, 0, 0,  0, 1, 0, 0, 0, 0, 0xFF, 0xFF,
    0, 1, 1, 0,
};

typedef struct { unsigned char bytes[80]; } FileRef;
typedef struct { uint16_t length, characters[255]; } UnicodeName;

// Color icons, from a 'cicn' resource in a file made for the test.
static void colorIcons(void) {
    Handle (*newHandle)(long) = find("NewHandle");
    int32_t (*fromPath)(const char *, FileRef *, unsigned char *) = find("FSPathMakeRef");
    int16_t (*forkName)(UnicodeName *) = find("FSGetResourceForkName");
    int16_t (*createFile)(const FileRef *, uint32_t, const uint16_t *, uint32_t, const void *, uint32_t, const uint16_t *, FileRef *, void *)
        = find("FSCreateResourceFile");
    int16_t (*openFile)(const FileRef *, uint32_t, const uint16_t *, int8_t, int16_t *) = find("FSOpenResourceFile");
    void (*addResource)(Handle, uint32_t, int16_t, const unsigned char *) = find("AddResource");
    void (*closeFile)(int16_t) = find("CloseResFile");
    int16_t (*resourceError)(void) = find("ResError");
    Handle (*getIcon)(int16_t) = find("GetCIcon");
    void (*disposeIcon)(Handle) = find("DisposeCIcon");
    void (*plot)(const Rect *, Handle) = find("PlotCIcon");
    int16_t (*plotHandle)(const Rect *, int16_t, int16_t, Handle) = find("PlotCIconHandle");
    int16_t (*newWorld)(void **, int16_t, const Rect *, void *, void *, uint32_t) = find("NewGWorld");
    void (*disposeWorld)(void *) = find("DisposeGWorld");
    void (*getPort)(void **) = find("GetPort");
    void (*setPort)(void *) = find("SetPort");
    void (*eraseRect)(const Rect *) = find("EraseRect");
    void (*pixel)(int16_t, int16_t, RGBColor *) = find("GetCPixel");
    if (failures) return;

    check(getIcon(128) == NULL, "GetCIcon: no such resource");

    char folder[] = "/dev/shm/Load32.XXXXXX";
    FileRef place, file;
    UnicodeName name = { 5, { 'I', 'c', 'o', 'n', 's' } }, fork;
    unsigned char isFolder = 0;
    int16_t reference = -1;
    check(mkdtemp(folder) != NULL && fromPath(folder, &place, &isFolder) == 0 && forkName(&fork) == 0, "a folder for the resource file");
    check(createFile(&place, name.length, name.characters, 0, NULL, fork.length, fork.characters, &file, NULL) == 0
          && openFile(&file, fork.length, fork.characters, 3, &reference) == 0, "a resource file");
    Handle resource = newHandle(sizeof colorIcon), shortResource = newHandle(60);
    memcpy(*resource, colorIcon, sizeof colorIcon);
    memcpy(*shortResource, colorIcon, 60);
    addResource(resource, 'cicn', 128, NULL);
    check(resourceError() == 0, "AddResource: a color icon");
    addResource(shortResource, 'cicn', 129, NULL);

    // The record: the resource's numbers, a handle of the color table, the two bitmaps' bits after the record, and a
    // handle of the pixels.
    Handle icon = getIcon(128);
    check(icon != NULL && icon != resource && getIcon(129) == NULL, "GetCIcon");
    if (icon != NULL) {
        const uint8_t *record = *icon;
        int16_t bounds[4], depth, rowBytes, count;
        uint16_t colors[4];
        void *table, *mask, *bits, *pixels;
        memcpy(&rowBytes, record + 4, 2);
        memcpy(bounds, record + 6, 8);
        memcpy(&depth, record + 32, 2);
        memcpy(&table, record + 42, 4);
        memcpy(&mask, record + 50, 4);
        memcpy(&bits, record + 64, 4);
        memcpy(&pixels, record + 78, 4);
        check((uint16_t)rowBytes == 0x8002 && bounds[0] == 0 && bounds[1] == 0 && bounds[2] == 2 && bounds[3] == 2 && depth == 8,
              "GetCIcon: the pixel map");
        check(mask == record + 82 && memcmp(mask, "\x80\0\x80\0", 4) == 0 && bits == record + 86, "GetCIcon: the bitmaps");
        check(table != NULL && pixels != NULL && memcmp(*(Handle)pixels, "\0\1\1\0", 4) == 0, "GetCIcon: the pixels");
        if (table != NULL) {
            memcpy(&count, (const uint8_t *)*(Handle)table + 6, 2);
            memcpy(colors, (const uint8_t *)*(Handle)table + 8, 8);
            check(count == 1 && colors[0] == 0 && colors[1] == 0xFFFF && colors[2] == 0 && colors[3] == 0, "GetCIcon: the color table");
        }
    }

    // Plotted at twice its size in a white port: the left half has the icon's colors, the right half isn't in its mask.
    const Rect whole = { 0, 0, 32, 32 }, twice = { 0, 0, 4, 4 };
    void *world = NULL, *before = NULL;
    RGBColor top = { 1, 1, 1 }, bottom = { 1, 1, 1 }, past = { 1, 1, 1 };
    getPort(&before);
    check(newWorld(&world, 32, &whole, NULL, NULL, 0) == 0 && world != NULL, "NewGWorld for a color icon");
    setPort(world);
    eraseRect(&whole);
    plot(&twice, icon);
    pixel(1, 1, &top);
    pixel(0, 3, &bottom);
    pixel(2, 1, &past);
    check(top.red == 0xFFFF && top.green == 0 && top.blue == 0 && bottom.red == 0 && bottom.green == 0 && bottom.blue == 0xFFFF
          && past.red == 0xFFFF && past.green == 0xFFFF && past.blue == 0xFFFF, "PlotCIcon");
    eraseRect(&whole);
    plot(NULL, icon);
    plot(&twice, NULL);
    plot(&twice, resource);
    pixel(1, 1, &top);
    check(top.red == 0xFFFF && top.green == 0xFFFF && top.blue == 0xFFFF, "PlotCIcon: nothing without a rectangle or an icon of GetCIcon's");
    check(plotHandle(&twice, 0, 0, icon) == 0 && plotHandle(NULL, 0, 0, icon) == -50 && plotHandle(&twice, 0, 0, resource) == -50
          && plotHandle(&twice, 1, 0, icon) == -4 && plotHandle(&twice, 0, 1, icon) == -4, "PlotCIconHandle");
    pixel(1, 1, &top);
    check(top.red == 0xFFFF && top.green == 0 && top.blue == 0, "PlotCIconHandle: the pixels");
    setPort(before);
    disposeWorld(world);

    disposeIcon(icon);
    disposeIcon(NULL);
    check(plotHandle(&twice, 0, 0, icon) == -50, "DisposeCIcon");
    closeFile(reference);
}

typedef struct __attribute__((packed)) { int16_t volume; int32_t folder; unsigned char name[64]; } FileSpec;

// Icon Services: IconRefs of an icon family whose one member, a 32 by 32 icon and mask, has its top left quarter set.
static void iconRefs(void) {
    Handle (*newHandle)(long) = find("NewHandle");
    void (*disposeHandle)(Handle) = find("DisposeHandle");
    long (*handleSize)(Handle) = find("GetHandleSize");
    int32_t (*fromPath)(const char *, FileRef *, unsigned char *) = find("FSPathMakeRef");
    int16_t (*getInfo)(const FileRef *, uint32_t, void *, UnicodeName *, FileSpec *, FileRef *) = find("FSGetCatalogInfo");
    int16_t (*forkName)(UnicodeName *) = find("FSGetResourceForkName");
    int16_t (*createFile)(const FileRef *, uint32_t, const uint16_t *, uint32_t, const void *, uint32_t, const uint16_t *, FileRef *, void *)
        = find("FSCreateResourceFile");
    int16_t (*openFile)(const FileRef *, uint32_t, const uint16_t *, int8_t, int16_t *) = find("FSOpenResourceFile");
    void (*addResource)(Handle, uint32_t, int16_t, const unsigned char *) = find("AddResource");
    void (*closeFile)(int16_t) = find("CloseResFile");
    int16_t (*registerFamily)(uint32_t, uint32_t, Handle, void **) = find("RegisterIconRefFromIconFamily");
    int16_t (*registerResource)(uint32_t, uint32_t, const FileSpec *, int16_t, void **) = find("RegisterIconRefFromResource");
    int32_t (*registerRef)(uint32_t, uint32_t, const FileRef *, void **) = find("RegisterIconRefFromFSRef");
    int16_t (*registerFile)(uint32_t, uint32_t, const FileSpec *, void **) = find("RegisterIconRefFromIconFile");
    int16_t (*unregister)(uint32_t, uint32_t) = find("UnregisterIconRef");
    int16_t (*get)(int16_t, uint32_t, uint32_t, void **) = find("GetIconRef");
    int16_t (*getOfType)(uint32_t, uint32_t, const void *, const void *, uint32_t, void **) = find("GetIconRefFromTypeInfo");
    int16_t (*getOfFolder)(int16_t, int32_t, int32_t, int8_t, int8_t, void **) = find("GetIconRefFromFolder");
    int32_t (*getOfComponent)(void *, void **) = find("GetIconRefFromComponent");
    int32_t (*getOfFileInfo)(const FileRef *, unsigned long, const uint16_t *, uint32_t, const void *, uint32_t, void **, int16_t *)
        = find("GetIconRefFromFileInfo");
    int16_t (*getOfFile)(const FileSpec *, void **, int16_t *) = find("GetIconRefFromFile");
    int32_t (*getOfBytes)(const void *, long, void **) = find("GetIconRefFromIconFamilyPtr");
    int16_t (*owners)(void *, uint16_t *) = find("GetIconRefOwners");
    int16_t (*acquire)(void *) = find("AcquireIconRef");
    int16_t (*release)(void *) = find("ReleaseIconRef");
    Boolean (*isValid)(void *) = find("IsValidIconRef");
    int16_t (*override)(void *, void *) = find("OverrideIconRef");
    int16_t (*overrideResource)(void *, const FileSpec *, int16_t) = find("OverrideIconRefFromResource");
    int16_t (*removeOverride)(void *) = find("RemoveIconRefOverride");
    int16_t (*update)(void *) = find("UpdateIconRef");
    int16_t (*composite)(void *, void *, void **) = find("CompositeIconRef");
    int16_t (*isComposite)(void *, void **, void **) = find("IsIconRefComposite");
    void *(*variant)(void *, uint32_t, int16_t *) = find("GetIconRefVariant");
    int16_t (*sizes)(uint32_t, uint32_t *, uint32_t, void *) = find("GetIconSizesFromIconRef");
    Boolean (*hasData)(uint32_t, void *) = find("IsDataAvailableInIconRef");
    Boolean (*maskEmpty)(void *) = find("IsIconRefMaskEmpty");
    int16_t (*toFamily)(void *, uint32_t, Handle *) = find("IconRefToIconFamily");
    int16_t (*plot)(const Rect *, int16_t, int16_t, uint32_t, void *) = find("PlotIconRef");
    Boolean (*pointIn)(const Point *, const Rect *, int16_t, uint32_t, void *) = find("PtInIconRef");
    Boolean (*rectIn)(const Rect *, const Rect *, int16_t, uint32_t, void *) = find("RectInIconRef");
    int16_t (*toRegion)(void *, const Rect *, int16_t, uint32_t, void *) = find("IconRefToRgn");
    Boolean (*containsPoint)(const CGPoint *, const CGRect *, int16_t, uint32_t, void *) = find("IconRefContainsCGPoint");
    Boolean (*intersectsRect)(const CGRect *, const CGRect *, int16_t, uint32_t, void *) = find("IconRefIntersectsCGRect");
    Shape (*toShape)(const CGRect *, int16_t, uint32_t, void *) = find("IconRefToHIShape");
    int32_t (*plotInContext)(const void *, const CGRect *, int16_t, int16_t, const RGBColor *, uint32_t, void *) = find("PlotIconRefInContext");
    int16_t (*readFile)(const FileSpec *, Handle *) = find("ReadIconFile");
    int32_t (*readRef)(const FileRef *, Handle *) = find("ReadIconFromFSRef");
    int16_t (*writeFile)(Handle, const FileSpec *) = find("WriteIconFile");
    int16_t (*flush)(uint32_t, uint32_t) = find("FlushIconRefs");
    int16_t (*flushVolume)(int16_t) = find("FlushIconRefsByVolume");
    int16_t (*customIcons)(int16_t, Boolean *) = find("GetCustomIconsEnabled");
    int16_t (*setCustomIcons)(int16_t, Boolean) = find("SetCustomIconsEnabled");
    void *(*newRegion)(void) = find("NewRgn");
    void (*disposeRegion)(void *) = find("DisposeRgn");
    Rect *(*regionBounds)(void *, Rect *) = find("GetRegionBounds");
    CGRect *(*shapeBounds)(Shape, CGRect *) = find("HIShapeGetBounds");
    void (*releaseObject)(const void *) = find("CFRelease");
    int16_t (*newWorld)(void **, int16_t, const Rect *, void *, void *, uint32_t) = find("NewGWorld");
    void (*disposeWorld)(void *) = find("DisposeGWorld");
    void (*getPort)(void **) = find("GetPort");
    void (*setPort)(void *) = find("SetPort");
    void (*eraseRect)(const Rect *) = find("EraseRect");
    void (*pixel)(int16_t, int16_t, RGBColor *) = find("GetCPixel");
    const void *(*space)(void) = find("CGColorSpaceCreateDeviceRGB");
    const void *(*bitmap)(void *, size_t, size_t, size_t, size_t, const void *, uint32_t) = find("CGBitmapContextCreate");
    if (failures) return;

    // The family: 'icns', its length, then 'ICN#', its length and the icon and its mask.
    enum { familySize = 8 + 8 + 256 };
    Handle family = newHandle(familySize);
    uint8_t *bytes = (uint8_t *)*family;
    memset(bytes, 0, familySize);
    memcpy(bytes, "icns\0\0\1\020ICN#\0\0\1\010", 16);
    for (int row = 0; row < 16; row++) {
        memset(bytes + 16 + row * 4, 0xFF, 2);
        memset(bytes + 16 + 128 + row * 4, 0xFF, 2);
    }

    // Registered by creator and type, and counted by its owners.
    void *icon = NULL, *again = NULL, *generic = NULL, *other = NULL;
    uint16_t count = 0;
    check(registerFamily('Test', 'one ', family, &icon) == 0 && icon != NULL && isValid(icon) && !isValid(NULL) && !isValid(family),
          "RegisterIconRefFromIconFamily");
    check(registerFamily('Test', 'bad ', newHandle(4), &other) == -2582, "RegisterIconRefFromIconFamily: not a family");
    check(owners(icon, &count) == 0 && count == 1 && owners(family, &count) == -2580, "GetIconRefOwners");
    check(get(0, 'Test', 'one ', &again) == 0 && again == icon && owners(icon, &count) == 0 && count == 2 && get(0, 'Test', 'one ', NULL) == -50,
          "GetIconRef: the registered one gains an owner");
    check(acquire(icon) == 0 && owners(icon, &count) == 0 && count == 3 && acquire(family) == -2580, "AcquireIconRef");
    check(release(icon) == 0 && release(icon) == 0 && owners(icon, &count) == 0 && count == 1 && release(family) == -2580, "ReleaseIconRef");
    check(get(0, 'Test', 'none', &generic) == 0 && generic != NULL && generic != icon && isValid(generic), "GetIconRef: a generic one");
    check(getOfType('Test', 'one ', NULL, NULL, 0, &again) == 0 && again == icon && release(icon) == 0, "GetIconRefFromTypeInfo");
    check(getOfFolder(0, 2, 3, 0, 0, &other) == 0 && other != NULL && release(other) == 0 && !isValid(other), "GetIconRefFromFolder");
    check(getOfComponent(NULL, &other) == 0 && other != NULL && release(other) == 0, "GetIconRefFromComponent");
    check(getOfBytes(*family, familySize, &other) == 0 && other != NULL && other != icon && release(other) == 0
          && getOfBytes("nothing here", 12, &other) == -2582 && getOfBytes(*family, familySize, NULL) == -50, "GetIconRefFromIconFamilyPtr");

    // What it has.
    uint32_t found = 7;
    Handle copy = NULL;
    check(sizes(0xFFFFFFFF, &found, 0, icon) == 0 && found == 1 && sizes(0x00000100, &found, 0, icon) == 0 && found == 0
          && sizes(0xFFFFFFFF, &found, 0, family) == -2580, "GetIconSizesFromIconRef");
    check(hasData('ICN#', icon) == 1 && hasData('icl8', icon) == 0 && hasData('ICN#', family) == 0, "IsDataAvailableInIconRef");
    check(maskEmpty(icon) == 0 && maskEmpty(generic) == 1 && maskEmpty(family) == 1, "IsIconRefMaskEmpty");
    check(toFamily(icon, 0xFFFFFFFF, &copy) == 0 && copy != NULL && handleSize(copy) == familySize && memcmp(*copy, *family, familySize) == 0,
          "IconRefToIconFamily");
    if (copy != NULL) disposeHandle(copy);
    check(toFamily(icon, 0x00000100, &copy) == 0 && copy != NULL && handleSize(copy) == 8 && toFamily(family, 0xFFFFFFFF, &copy) == -2580
          && copy == NULL && toFamily(icon, 0xFFFFFFFF, NULL) == -50, "IconRefToIconFamily: a selector's sizes");

    // Overrides, composites and variants.
    void *both = NULL, *back = icon, *front = icon;
    int16_t transform = -1;
    check(override(generic, icon) == 0 && maskEmpty(generic) == 0 && removeOverride(generic) == 0 && maskEmpty(generic) == 1
          && removeOverride(generic) == 0 && override(generic, family) == -2580 && override(family, icon) == -2580, "OverrideIconRef");
    check(update(icon) == -2581 && update(family) == -2580, "UpdateIconRef");
    check(isComposite(icon, &back, &front) == 0 && back == NULL && front == NULL, "IsIconRefComposite: not one");
    check(composite(icon, generic, &both) == 0 && both != NULL && both != icon && owners(icon, &count) == 0 && count == 2
          && composite(icon, family, &other) == -2580 && composite(icon, generic, NULL) == -50, "CompositeIconRef");
    check(isComposite(both, &back, &front) == 0 && back == icon && front == generic && isComposite(family, &back, &front) == -2580,
          "IsIconRefComposite");
    check(variant(icon, 'open', &transform) == icon && transform == 3 && owners(icon, &count) == 0 && count == 3 && release(icon) == 0
          && variant(family, 'open', &transform) == NULL, "GetIconRefVariant");
    other = variant(icon, 'tile', &transform);
    check(other != NULL && other != icon && transform == 0, "GetIconRefVariant: the tile is an icon of its own");

    // Plotting in the current port, which is white, and hit testing.
    const Rect whole = { 0, 0, 32, 32 }, inside = { 4, 4, 8, 8 }, outside = { 20, 20, 30, 30 };
    const Point in = { 5, 5 }, out = { 20, 20 };
    void *world = NULL, *before = NULL;
    RGBColor at = { 1, 1, 1 }, past = { 1, 1, 1 };
    getPort(&before);
    check(newWorld(&world, 32, &whole, NULL, NULL, 0) == 0 && world != NULL, "NewGWorld for IconRefs");
    setPort(world);
    eraseRect(&whole);
    check(plot(&whole, 0, 0, 0, icon) == 0 && plot(NULL, 0, 0, 0, icon) == -50 && plot(&whole, 0, 0, 0, family) == -2580
          && plot(&whole, 0, 0, 0, generic) == -1000, "PlotIconRef");
    pixel(5, 5, &at);
    pixel(20, 20, &past);
    check(at.red == 0 && at.green == 0 && at.blue == 0 && past.red == 0xFFFF && past.green == 0xFFFF && past.blue == 0xFFFF, "PlotIconRef: the pixels");
    eraseRect(&whole);
    check(plot(&whole, 0, 0, 0, both) == 0, "PlotIconRef: a composite");
    pixel(5, 5, &at);
    check(at.red == 0 && at.green == 0 && at.blue == 0, "PlotIconRef: a composite's background");
    setPort(before);
    disposeWorld(world);
    check(pointIn(&in, &whole, 0, 0, icon) == 1 && pointIn(&out, &whole, 0, 0, icon) == 0 && pointIn(&in, &whole, 0, 0, generic) == 0
          && pointIn(&in, &whole, 0, 0, both) == 1 && pointIn(NULL, &whole, 0, 0, icon) == 0 && pointIn(&in, &whole, 0, 0, family) == 0, "PtInIconRef");
    check(rectIn(&inside, &whole, 0, 0, icon) == 1 && rectIn(&outside, &whole, 0, 0, icon) == 0 && rectIn(&inside, NULL, 0, 0, icon) == 0,
          "RectInIconRef");
    void *region = newRegion();
    Rect box = { 9, 9, 9, 9 };
    check(toRegion(region, &whole, 0, 0, icon) == 0 && toRegion(NULL, &whole, 0, 0, icon) == -50 && toRegion(region, &whole, 0, 0, family) == -2580,
          "IconRefToRgn");
    regionBounds(region, &box);
    check(box.top == 0 && box.left == 0 && box.bottom == 16 && box.right == 16, "IconRefToRgn: the mask");
    check(toRegion(region, &whole, 0, 0, generic) == 0, "IconRefToRgn: an icon with no mask");
    regionBounds(region, &box);
    check(box.top == box.bottom && box.left == box.right, "IconRefToRgn: an empty region");
    disposeRegion(region);

    // Core Graphics' coordinates, and a context, whose rows are from the top.
    const CGRect all = { 0, 0, 32, 32 }, small = { 4.5f, 4.5f, 3, 3 }, far = { 20, 20, 8, 8 };
    const CGPoint on = { 5.5f, 5.5f }, off = { 20, 20 };
    CGRect bounds = { 1, 1, 1, 1 };
    check(containsPoint(&on, &all, 0, 0, icon) == 1 && containsPoint(&off, &all, 0, 0, icon) == 0 && containsPoint(NULL, &all, 0, 0, icon) == 0,
          "IconRefContainsCGPoint");
    check(intersectsRect(&small, &all, 0, 0, icon) == 1 && intersectsRect(&far, &all, 0, 0, icon) == 0, "IconRefIntersectsCGRect");
    Shape shape = toShape(&all, 0, 0, icon);
    check(shape != NULL && shapeBounds(shape, &bounds) == &bounds && bounds.x == 0 && bounds.y == 0 && bounds.width == 16 && bounds.height == 16
          && toShape(&all, 0, 0, family) == NULL && toShape(NULL, 0, 0, icon) == NULL, "IconRefToHIShape");
    if (shape != NULL) releaseObject(shape);
    static uint8_t pixels[32 * 32 * 4];
    const void *context = bitmap(pixels, 32, 32, 8, 128, space(), 1);
    check(plotInContext(context, &all, 0, 0, NULL, 0, icon) == 0 && plotInContext(NULL, &all, 0, 0, NULL, 0, icon) == -50
          && plotInContext(context, NULL, 0, 0, NULL, 0, icon) == -50 && plotInContext(context, &all, 0, 0, NULL, 0, family) == -2580
          && plotInContext(context, &all, 0, 0, NULL, 0, generic) == -2581, "PlotIconRefInContext");
    check(pixels[5 * 128 + 5 * 4 + 3] == 255 && pixels[5 * 128 + 5 * 4] == 0 && pixels[20 * 128 + 20 * 4 + 3] == 0 && pixels[20 * 128 + 5 * 4 + 3] == 0,
          "PlotIconRefInContext: the pixels");

    // Icon files, and a file's own icon.
    char folder[] = "/dev/shm/Load32.XXXXXX", path[64];
    FileRef place, file, resources;
    FileSpec spec = { 0 }, copySpec;
    unsigned char isFolder = 0;
    Handle read = NULL;
    void *fileIcon = NULL, *sameIcon = NULL, *own = NULL;
    int16_t label = 9;
    check(mkdtemp(folder) != NULL && fromPath(folder, &place, &isFolder) == 0, "a folder for icon files");
    snprintf(path, sizeof path, "%s/Test.icns", folder);
    FILE *stream = fopen(path, "wb");
    check(stream != NULL && fwrite(*family, 1, familySize, stream) == familySize && fclose(stream) == 0, "an icon file");
    check(fromPath(path, &file, NULL) == 0 && getInfo(&file, 0, NULL, NULL, &spec, NULL) == 0, "the icon file's FSRef and FSSpec");
    check(readRef(&file, &read) == 0 && read != NULL && handleSize(read) == familySize && readRef(&place, &read) != 0 && readRef(&file, NULL) == -50,
          "ReadIconFromFSRef");
    copySpec = spec;
    memcpy(copySpec.name, "\011Copy.icns", 10);
    check(writeFile(read, &copySpec) == 0 && writeFile(NULL, &copySpec) == -50 && writeFile(read, NULL) == -50, "WriteIconFile");
    if (read != NULL) disposeHandle(read);
    read = NULL;
    check(readFile(&copySpec, &read) == 0 && read != NULL && handleSize(read) == familySize && memcmp(*read, *family, familySize) == 0, "ReadIconFile");
    check(registerRef('Test', 'file', &file, &fileIcon) == 0 && fileIcon != NULL && registerRef('Test', 'more', &file, &sameIcon) == 0
          && sameIcon == fileIcon && owners(fileIcon, &count) == 0 && count == 2 && registerRef('Test', 'fold', &place, &other) != 0,
          "RegisterIconRefFromFSRef: a file registered before gives its IconRef again");
    check(registerFile('Test', 'spec', &copySpec, &other) == 0 && other != NULL && other != fileIcon && hasData('ICN#', other) == 1,
          "RegisterIconRefFromIconFile");
    check(getOfFileInfo(&file, 0, NULL, 0, NULL, 0, &own, &label) == 0 && own != NULL && label == 0 && hasData('ICN#', own) == 1
          && getOfFileInfo(&place, 0, NULL, 0, NULL, 0, &own, &label) == -2581 && own == NULL && getOfFileInfo(&file, 0, NULL, 0, NULL, 0, NULL, NULL) == -50,
          "GetIconRefFromFileInfo");
    check(getOfFile(&spec, &own, &label) == 0 && own != NULL && label == 0, "GetIconRefFromFile");

    // A file's icon resources of an ID.
    UnicodeName name = { 5, { 'I', 'c', 'o', 'n', 's' } }, fork;
    FileSpec resourceSpec;
    int16_t reference = -1;
    check(forkName(&fork) == 0 && createFile(&place, name.length, name.characters, 0, NULL, fork.length, fork.characters, &resources, NULL) == 0
          && openFile(&resources, fork.length, fork.characters, 3, &reference) == 0, "a resource file for IconRefs");
    Handle large = newHandle(256);
    memcpy(*large, bytes + 16, 256);
    addResource(large, 'ICN#', 128, NULL);
    closeFile(reference);
    check(getInfo(&resources, 0, NULL, NULL, &resourceSpec, NULL) == 0, "the resource file's FSSpec");
    check(registerResource('Test', 'rsrc', &resourceSpec, 128, &other) == 0 && other != NULL && hasData('ICN#', other) == 1
          && registerResource('Test', 'rsr2', &resourceSpec, 129, &other) == -5012, "RegisterIconRefFromResource");
    check(overrideResource(generic, &resourceSpec, 128) == 0 && maskEmpty(generic) == 0 && overrideResource(generic, &resourceSpec, 129) == -5012
          && overrideResource(family, &resourceSpec, 129) == -2580 && removeOverride(generic) == 0, "OverrideIconRefFromResource");

    // Unregistered, an IconRef is invalid whoever holds it.
    check(unregister('Test', 'one ') == 0 && !isValid(icon) && owners(icon, &count) == -2580 && unregister('Test', 'one ') == -2581,
          "UnregisterIconRef");
    Boolean enabled = 0;
    check(customIcons(0, &enabled) == 0 && enabled == 1 && setCustomIcons(0, 0) == 0 && customIcons(0, &enabled) == 0 && enabled == 0
          && setCustomIcons(0, 1) == 0 && customIcons(0, NULL) == -50, "SetCustomIconsEnabled");
    check(flush('Test', 'one ') == 0 && flushVolume(0) == 0, "FlushIconRefs");
    if (read != NULL) disposeHandle(read);
    disposeHandle(family);
}
#endif

int main(int argc, char **argv) {
    library = dlopen(argc > 1 ? argv[1] : "libHIServices.so", RTLD_NOW);
    if (library == NULL) {
        printf("%s\n", dlerror());
        return 1;
    }
    setvbuf(stdout, NULL, _IONBF, 0);
    enumerate = find("HIShapeEnumerate");
    Shape (*withRect)(const CGRect *) = find("HIShapeCreateWithRect"), (*empty)(void) = find("HIShapeCreateEmpty");
    Shape (*unite)(Shape, Shape) = find("HIShapeCreateUnion"), (*exclude)(Shape, Shape) = find("HIShapeCreateXor");
    Shape (*intersect)(Shape, Shape) = find("HIShapeCreateIntersection"), (*subtract)(Shape, Shape) = find("HIShapeCreateDifference");
    Shape (*copy)(Shape) = find("HIShapeCreateCopy"), (*mutableCopy)(Shape) = find("HIShapeCreateMutableCopy");
    Shape (*mutable)(void) = find("HIShapeCreateMutable");
    Boolean (*isEmpty)(Shape) = find("HIShapeIsEmpty"), (*isRectangular)(Shape) = find("HIShapeIsRectangular");
    Boolean (*contains)(Shape, const CGPoint *) = find("HIShapeContainsPoint"), (*meets)(Shape, const CGRect *) = find("HIShapeIntersectsRect");
    CGRect *(*bounds)(Shape, CGRect *) = find("HIShapeGetBounds");
    int32_t (*offset)(Shape, CGFloat, CGFloat) = find("HIShapeOffset"), (*inset)(Shape, CGFloat, CGFloat) = find("HIShapeInset");
    int32_t (*clear)(Shape) = find("HIShapeSetEmpty"), (*set)(Shape, Shape) = find("HIShapeSetWithShape");
    int32_t (*uniteInto)(Shape, Shape, Shape) = find("HIShapeUnion"), (*uniteRect)(Shape, const CGRect *) = find("HIShapeUnionWithRect");
    unsigned long (*typeID)(void) = find("HIShapeGetTypeID"), (*typeOf)(Shape) = find("CFGetTypeID");
    Boolean (*equal)(Shape, Shape) = find("CFEqual");
    void (*release)(Shape) = find("CFRelease");
    // The portable Core Foundation doesn't export this one: where it is missing, the count isn't compared.
    long (*retainCount)(Shape) = dlsym(library, "CFGetRetainCount");
    if (failures) return 1;

    const CGRect first = { 0, 0, 10, 10 }, second = { 5, 5, 10, 10 }, fractions = { 0.25, 0.5, 10.5, 3.75 }, apart = { 100, 100, 5, 5 };
    Shape a = withRect(&first), b = withRect(&second), f = withRect(&fractions), x = exclude(a, b);
    check(typeOf(a) == typeID(), "HIShapeGetTypeID");
    expectShape(f, 0, "1[0.25 0.5 10.5 3.75]3", "a rectangle as given");
    expectShape(unite(a, b), 0, "1[0 0 10 5][0 5 15 5][5 10 10 5]3", "HIShapeCreateUnion");
    expectShape(intersect(a, b), 0, "1[5 5 5 5]3", "HIShapeCreateIntersection");
    expectShape(subtract(a, b), 0, "1[0 0 10 5][0 5 5 5]3", "HIShapeCreateDifference");
    expectShape(x, 0, "1[0 0 10 5][0 5 5 5][10 5 5 5][5 10 10 5]3", "HIShapeCreateXor");
    expectShape(x, 3, "1[5 10 10 5][10 5 5 5][0 5 5 5][0 0 10 5]3", "from the bottom right");
    expectShape(empty(), 0, "1[0 0 0 0]3", "an empty shape");
    expectShape(subtract(a, a), 0, "13", "nothing left");
    expectShape(unite(f, withRect(&apart)), 0, "1[0 0 11 5][100 100 5 5]3", "whole pixels");

    Heard heard = { "", 1 };
    check(enumerate(x, 0, hear, &heard) == -7 && strcmp(heard.text, "1") == 0, "an error at the start");
    heard = (Heard) { "", 2 };
    check(enumerate(x, 0, hear, &heard) == -7 && strcmp(heard.text, "1[0 0 10 5]3") == 0, "an error at a rectangle");
    check(enumerate(NULL, 0, hear, &heard) == -50, "no shape");

    check(!isEmpty(x) && !isRectangular(x) && isRectangular(a) && isEmpty(empty()) && isRectangular(empty()), "what shapes are");
    const CGPoint in = { 12, 7 }, hole = { 7, 7 };
    check(contains(x, &in) && !contains(x, &hole), "HIShapeContainsPoint");
    const CGRect inHole = { 5, 5, 5, 5 };
    check(!meets(x, &inHole) && meets(a, &inHole), "HIShapeIntersectsRect");
    CGRect box;
    check(bounds(x, &box) == &box && box.x == 0 && box.y == 0 && box.width == 15 && box.height == 15, "HIShapeGetBounds");

    check(copy(a) == a && (!retainCount || retainCount(a) == 2), "a copy is the shape itself");
    release(a);
    check(equal(x, exclude(b, a)) && !equal(x, a), "CFEqual");
    check(offset(a, 1, 1) == -50 && clear(a) == -50 && uniteInto(a, b, a) == -50 && set(a, b) == -50, "shapes that don't change");

    Shape m = mutableCopy(x);
    check(offset(m, 1.5f, -2) == 0, "HIShapeOffset");
    expectShape(m, 0, "1[1 -2 10 5][1 3 5 5][11 3 5 5][6 8 10 5]3", "moved");
    m = mutableCopy(x);
    check(inset(m, 2.5f, 0) == 0, "HIShapeInset");
    expectShape(m, 0, "1[2 0 6 5][2 5 1 5][12 5 1 5][7 10 6 5]3", "inset");
    check(set(m, f) == 0, "HIShapeSetWithShape");
    expectShape(m, 0, "1[0 0 11 5]3", "set to a rectangle");
    check(uniteInto(m, a, m) == 0, "HIShapeUnion");
    expectShape(m, 0, "1[0 0 11 5][0 5 10 5]3", "united with itself");
    m = mutable();
    check(uniteRect(m, &fractions) == 0 && uniteRect(m, NULL) == -50, "HIShapeUnionWithRect");
    expectShape(m, 0, "1[0 0 11 5]3", "united with a rectangle");
    check(copy(m) != m, "a copy of a shape that changes");

    void **(*newRgn)(void) = find("NewRgn");
    int32_t (*asRegion)(Shape, void *) = find("HIShapeGetAsQDRgn");
    Rect *(*regionBounds)(void *, Rect *) = find("GetRegionBounds");
    Shape (*withRegion)(void *) = find("HIShapeCreateWithQDRgn");
    void *region = newRgn();
    Rect r;
    check(asRegion(x, region) == 0, "HIShapeGetAsQDRgn");
    regionBounds(region, &r);
    check(r.top == 0 && r.left == 0 && r.bottom == 15 && r.right == 15, "a region's bounds");
    check(equal(withRegion(region), x), "HIShapeCreateWithQDRgn");

    const void *(*space)(void) = find("CGColorSpaceCreateDeviceRGB");
    const void *(*bitmap)(void *, size_t, size_t, size_t, size_t, const void *, uint32_t) = find("CGBitmapContextCreate");
    int32_t (*replacePath)(Shape, const void *) = find("HIShapeReplacePathInCGContext");
    void (*fillPath)(const void *) = find("CGContextFillPath");
    static uint8_t pixels[20 * 20 * 4];
    const void *context = bitmap(pixels, 20, 20, 8, 80, space(), 1);
    check(replacePath(x, context) == 0 && replacePath(x, NULL) == -50, "HIShapeReplacePathInCGContext");
    fillPath(context);
    // Rows are from the top, and Core Graphics' coordinates from the bottom.
    check(pixels[(19 - 2) * 80 + 2 * 4 + 3] == 255 && pixels[(19 - 7) * 80 + 7 * 4 + 3] == 0 && pixels[(19 - 12) * 80 + 12 * 4 + 3] == 255, "a shape filled");

    pasteboards();
#if !defined(__LP64__)
    icons();
    colorIcons();
    iconRefs();
#endif

    printf(failures ? "%d failures\n" : "HIServices loads, makes shapes and keeps pasteboards\n", failures);
    return failures != 0;
}
