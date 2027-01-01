// Opens the Linux HIServices as a loader would, by its path, and makes,
// combines and changes shapes. What is expected is what macOS 27.0.1's library
// does with the same program, its CGFloats doubles.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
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

    printf(failures ? "%d failures\n" : "HIServices loads, makes shapes and keeps pasteboards\n", failures);
    return failures != 0;
}
