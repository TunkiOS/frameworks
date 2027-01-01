// Opens the Linux Core Graphics as a loader would, by its path, and
// draws with it: into a program's memory, through masks, patterns, layers and
// images, with Core Foundation's calls on its objects and its own on Core
// Foundation's. What is expected is what macOS 27.0.1's library does with the
// same program, its CGFloats doubles.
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

// Core Graphics' types, declared here.
typedef struct { CGFloat x, y; } CGPoint;
typedef struct { CGFloat width, height; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;
typedef struct { CGFloat a, b, c, d, tx, ty; } CGAffineTransform;
typedef const void *Ref;
typedef struct { unsigned int version; void (*draw)(void *, Ref); void (*release)(void *); } PatternCallbacks;

enum { premultipliedLast = 1, premultipliedFirst = 2, skipFirst = 6, big32 = 4 << 12, little32 = 2 << 12 };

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

static CGRect rect(CGFloat x, CGFloat y, CGFloat width, CGFloat height) { return (CGRect) { { x, y }, { width, height } }; }

static Ref (*createRGB)(void);
static Ref (*createBitmap)(void *, size_t, size_t, size_t, size_t, Ref, uint32_t);
static void (*setFill)(Ref, CGFloat, CGFloat, CGFloat, CGFloat);
static void (*fillRect)(Ref, CGRect);
static void (*save)(Ref), (*restore)(Ref);
static Ref (*CFRetain)(Ref);
static void (*CFRelease)(Ref);
static long (*CFGetRetainCount)(Ref);
static unsigned long (*CFGetTypeID)(Ref);
static unsigned char (*CFEqual)(Ref, Ref);
static unsigned long (*CFHash)(Ref);
static Ref space;

static void expectPixel(const uint8_t *pixel, int a, int b, int c, int d, const char *what) {
    const int expected[] = { a, b, c, d };
    for (int i = 0; i < 4; i++) {
        int difference = pixel[i] - expected[i];
        if (difference < -2 || difference > 2) {
            printf("FAIL %s: %d %d %d %d\n", what, pixel[0], pixel[1], pixel[2], pixel[3]);
            failures++;
            return;
        }
    }
}

// Memory of the program's is drawn into, with its row length and byte order, and its own changes are kept.
static void bitmaps(void) {
    static uint8_t memory[4 * 40];
    Ref context = createBitmap(memory, 4, 4, 8, 40, space, premultipliedFirst | big32);
    check(context != NULL, "CGBitmapContextCreate");
    setFill(context, 1, 0, 0, 1);
    fillRect(context, rect(0, 0, 2, 1));
    expectPixel(memory + 3 * 40, 255, 255, 0, 0, "a rectangle at the bottom left");
    expectPixel(memory, 0, 0, 0, 0, "nothing at the top");
    memory[0] = memory[1] = memory[2] = memory[3] = 255;
    fillRect(context, rect(3, 3, 1, 1));
    expectPixel(memory, 255, 255, 255, 255, "the program's own pixel");
    expectPixel(memory + 12, 255, 255, 0, 0, "the top right");
    check(memory[16] == 0, "past a row's pixels");
    void *(*data)(Ref) = find("CGBitmapContextGetData");
    size_t (*rowBytes)(Ref) = find("CGBitmapContextGetBytesPerRow");
    check(data(context) == memory && rowBytes(context) == 40, "the context's memory");

    Ref (*snapshot)(Ref) = find("CGBitmapContextCreateImage");
    void (*drawImage)(Ref, CGRect, Ref) = find("CGContextDrawImage");
    Ref image = snapshot(context);
    static uint8_t other[4 * 4 * 4];
    Ref second = createBitmap(other, 4, 4, 8, 16, space, premultipliedFirst | little32);
    drawImage(second, rect(0, 0, 4, 4), image);
    expectPixel(other + 3 * 16, 0, 0, 255, 255, "the image in the other byte order");
    size_t (*width)(Ref) = find("CGImageGetWidth");
    check(width(image) == 4, "CGImageGetWidth");
    CFRelease(image);
    CFRelease(second);
    CFRelease(context);
}

// Core Foundation's calls work on the objects.
static void objects(void) {
    Ref (*createPath)(void) = find("CGPathCreateMutable");
    void (*addRect)(Ref, const CGAffineTransform *, CGRect) = find("CGPathAddRect");
    unsigned long (*pathType)(void) = find("CGPathGetTypeID"), (*contextType)(void) = find("CGContextGetTypeID");
    unsigned long (*spaceType)(void) = find("CGColorSpaceGetTypeID");
    Ref path = createPath(), same = createPath();
    addRect(path, NULL, rect(1, 2, 3, 4));
    check(!CFEqual(path, same), "paths that differ");
    addRect(same, NULL, rect(1, 2, 3, 4));
    check(CFEqual(path, same) && CFHash(path) == CFHash(same), "paths that are equal");
    check(CFGetTypeID(path) == pathType(), "a path's type");
    check(CFGetTypeID(space) == spaceType() && spaceType() != pathType(), "a color space's type");
    Ref context = createBitmap(NULL, 1, 1, 8, 0, space, premultipliedLast);
    check(CFGetTypeID(context) == contextType() && contextType() != pathType(), "a context's type");
    CFRelease(context);
    long count = CFGetRetainCount ? CFGetRetainCount(path) : 0;
    Ref (*retainPath)(Ref) = find("CGPathRetain");
    void (*releasePath)(Ref) = find("CGPathRelease");
    check(retainPath(path) == path && (!CFGetRetainCount || CFGetRetainCount(path) == count + 1), "CGPathRetain");
    check(CFRetain(path) == path && (!CFGetRetainCount || CFGetRetainCount(path) == count + 2), "CFRetain");
    releasePath(path);
    CFRelease(path);
    CGRect (*bounds)(Ref) = find("CGPathGetBoundingBox");
    CGRect box = bounds(path);
    check(box.origin.x == 1 && box.origin.y == 2 && box.size.width == 3 && box.size.height == 4, "CGPathGetBoundingBox");
    releasePath(path);
    CFRelease(same);
}

static int ended;
static void endData(void *info, const void *data, size_t size) {
    ended += info == &ended && data != NULL && size == 16;
}

// Core Graphics takes and gives Core Foundation's strings, data and arrays, and lets a program's memory go.
static void foundation(void) {
    Ref (*named)(Ref) = find("CGColorSpaceCreateWithName"), (*nameOf)(Ref) = find("CGColorSpaceCopyName");
    Ref *sRGB = find("kCGColorSpaceSRGB");
    Ref srgb = named(*sRGB);
    check(srgb != NULL, "CGColorSpaceCreateWithName");
    Ref name = nameOf(srgb);
    check(name && CFEqual(name, *sRGB), "CGColorSpaceCopyName");
    if (name) CFRelease(name);

    Ref (*makeProvider)(void *, const void *, size_t, void (*)(void *, const void *, size_t)) = find("CGDataProviderCreateWithData");
    Ref (*copyData)(Ref) = find("CGDataProviderCopyData");
    long (*length)(Ref) = find("CFDataGetLength");
    const uint8_t *(*bytes)(Ref) = find("CFDataGetBytePtr");
    static const uint8_t pixels[16] = { 1, 2, 3, 4 };
    Ref provider = makeProvider(&ended, pixels, 16, endData);
    Ref data = copyData(provider);
    check(data && length(data) == 16 && bytes(data)[3] == 4, "CGDataProviderCopyData");
    Ref (*fromData)(Ref) = find("CGDataProviderCreateWithCFData");
    Ref again = fromData(data), copy = copyData(again);
    check(copy && CFEqual(copy, data), "CGDataProviderCreateWithCFData");
    CFRelease(copy);
    CFRelease(again);
    CFRelease(data);
    check(ended == 0, "a provider in use");
    CFRelease(provider);
    check(ended == 1, "the last release of a provider");

    Ref (*createColor)(Ref, const CGFloat *) = find("CGColorCreate");
    const CGFloat red[] = { 1, 0, 0, 1 }, blue[] = { 0, 0, 1, 1 };
    Ref first = createColor(srgb, red), last = createColor(srgb, blue), twin = createColor(srgb, red);
    check(CFEqual(first, twin) && !CFEqual(first, last), "colors");
    Ref (*createArray)(const void *, const void **, long, const void *) = find("CFArrayCreate");
    Ref (*gradient)(Ref, Ref, const CGFloat *) = find("CGGradientCreateWithColors");
    void (*drawGradient)(Ref, Ref, CGPoint, CGPoint, uint32_t) = find("CGContextDrawLinearGradient");
    const void *ends[] = { first, last };
    Ref colors = createArray(NULL, ends, 2, find("kCFTypeArrayCallBacks"));
    Ref fade = gradient(srgb, colors, NULL);
    check(fade != NULL, "CGGradientCreateWithColors");
    static uint8_t memory[100 * 4];
    Ref context = createBitmap(memory, 100, 1, 8, 400, space, premultipliedLast);
    if (fade) drawGradient(context, fade, (CGPoint) { 0, 0 }, (CGPoint) { 100, 0 }, 0);
    check(memory[0] > 245 && memory[2] < 10 && memory[396] < 10 && memory[398] > 245, "CGContextDrawLinearGradient");
    CFRelease(context);
    if (fade) CFRelease(fade);
    CFRelease(colors);
    CFRelease(first);
    CFRelease(last);
    CFRelease(twin);
    CFRelease(srgb);
}

// A cell two across: the left one red.
static void drawCell(void *info, Ref context) {
    *(int *)info += 1;
    setFill(context, 1, 0, 0, 1);
    fillRect(context, rect(0, 0, 1, 2));
}

// Masks, patterns and layers.
static void painting(void) {
    static uint8_t memory[8 * 8 * 4];
    Ref context = createBitmap(memory, 8, 8, 8, 32, space, premultipliedLast);

    Ref (*makePattern)(void *, CGRect, CGAffineTransform, CGFloat, CGFloat, int, _Bool, const PatternCallbacks *) = find("CGPatternCreate");
    Ref (*patternSpace)(Ref) = find("CGColorSpaceCreatePattern");
    void (*setFillSpace)(Ref, Ref) = find("CGContextSetFillColorSpace");
    void (*setPattern)(Ref, Ref, const CGFloat *) = find("CGContextSetFillPattern");
    int drawn = 0;
    const PatternCallbacks callbacks = { 0, drawCell, NULL };
    Ref pattern = makePattern(&drawn, rect(0, 0, 2, 2), (CGAffineTransform) { 1, 0, 0, 1, 0, 0 }, 2, 2, 0, 1, &callbacks);
    Ref patterns = patternSpace(NULL);
    const CGFloat whole = 1;
    save(context);
    setFillSpace(context, patterns);
    setPattern(context, pattern, &whole);
    fillRect(context, rect(0, 0, 8, 4));
    restore(context);
    check(drawn > 0, "a pattern's function");
    expectPixel(memory + 7 * 32, 255, 0, 0, 255, "a pattern's red");
    expectPixel(memory + 7 * 32 + 4, 0, 0, 0, 0, "a pattern's gap");
    expectPixel(memory + 7 * 32 + 8, 255, 0, 0, 255, "a pattern's next cell");
    CFRelease(pattern);
    CFRelease(patterns);

    Ref (*provider)(void *, const void *, size_t, void *) = find("CGDataProviderCreateWithData");
    Ref (*makeMask)(size_t, size_t, size_t, size_t, size_t, Ref, const CGFloat *, _Bool) = find("CGImageMaskCreate");
    void (*clipToMask)(Ref, CGRect, Ref) = find("CGContextClipToMask");
    // A mask's 0 lets through and its 255 doesn't.
    static const uint8_t samples[] = { 0, 255 };
    Ref source = provider(NULL, samples, 2, NULL), mask = makeMask(2, 1, 8, 8, 2, source, NULL, 0);
    save(context);
    clipToMask(context, rect(0, 4, 8, 4), mask);
    setFill(context, 0, 0, 1, 1);
    fillRect(context, rect(0, 0, 8, 8));
    restore(context);
    expectPixel(memory + 4, 0, 0, 255, 255, "through a mask");
    expectPixel(memory + 24, 0, 0, 0, 0, "behind a mask");
    expectPixel(memory + 7 * 32 + 4, 0, 0, 0, 0, "beside a mask");
    CFRelease(mask);
    CFRelease(source);

    Ref (*makeLayer)(Ref, CGSize, Ref) = find("CGLayerCreateWithContext"), (*layerContext)(Ref) = find("CGLayerGetContext");
    void (*drawLayer)(Ref, CGPoint, Ref) = find("CGContextDrawLayerAtPoint");
    Ref layer = makeLayer(context, (CGSize) { 2, 2 }, NULL);
    setFill(layerContext(layer), 0, 1, 0, 1);
    fillRect(layerContext(layer), rect(0, 0, 2, 2));
    drawLayer(context, (CGPoint) { 6, 6 }, layer);
    expectPixel(memory + 28, 0, 255, 0, 255, "a layer");
    CFRelease(layer);
    CFRelease(context);
}

int main(int argc, char **argv) {
    library = dlopen(argc > 1 ? argv[1] : "libCoreGraphics.so", RTLD_NOW);
    if (library == NULL) {
        printf("%s\n", dlerror());
        return 1;
    }
    setvbuf(stdout, NULL, _IONBF, 0);
    createRGB = find("CGColorSpaceCreateDeviceRGB");
    createBitmap = find("CGBitmapContextCreate");
    setFill = find("CGContextSetRGBFillColor");
    fillRect = find("CGContextFillRect");
    save = find("CGContextSaveGState");
    restore = find("CGContextRestoreGState");
    CFRetain = find("CFRetain");
    CFRelease = find("CFRelease");
    // The portable Core Foundation doesn't export this one: where it is missing, the counts aren't compared.
    CFGetRetainCount = dlsym(library, "CFGetRetainCount");
    CFGetTypeID = find("CFGetTypeID");
    CFEqual = find("CFEqual");
    CFHash = find("CFHash");
    if (failures) return 1;
    space = createRGB();
    bitmaps();
    objects();
    foundation();
    painting();
    printf(failures ? "%d failures\n" : "Core Graphics loads and draws\n", failures);
    return failures != 0;
}
