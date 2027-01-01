// Opens the 32-bit Linux QD as a loader would, by its path, and finds its
// functions through the library: Graphite's QuickDraw behind it answers the
// ones it implements, QD's own work with CarbonCore's handles, and the others
// resolve to placeholders. A graphics world's pixel map has Carbon's 32-bit
// layout, two-byte aligned.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// Carbon's 32-bit records and the functions called, declared here: QD's
// headers carry only the 64-bit interface.
typedef struct Rect { int16_t top, left, bottom, right; } Rect;
typedef void *GWorldPtr;
typedef char **PixMapHandle;

typedef void (*SetRectProc)(Rect *, int16_t, int16_t, int16_t, int16_t);
typedef void (*OffsetRectProc)(Rect *, int16_t, int16_t);
typedef unsigned char (*EqualRectProc)(const Rect *, const Rect *);
typedef int16_t (*NewGWorldProc)(GWorldPtr *, int16_t, const Rect *, void *, void *, uint32_t);
typedef PixMapHandle (*GetGWorldPixMapProc)(GWorldPtr);
typedef void (*DisposeGWorldProc)(GWorldPtr);

// A short in a record, at any even offset.
static uint16_t host16(const char *bytes) {
    uint16_t value;
    __builtin_memcpy(&value, bytes, 2);
    return value;
}

static int failures = 0;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("%s\n", what);
    failures++;
}

// A function of the library's, or of one it needs; reported when missing.
static void *find(void *qd, const char *name) {
    void *found = dlsym(qd, name);
    if (found == NULL) {
        printf("%s: not found\n", name);
        failures++;
    }
    return found;
}

// A region goes into a handle of CarbonCore's, and comes back.
static void regions(void *qd) {
    char **(*newRgn)(void) = find(qd, "NewRgn");
    void (*disposeRgn)(char **) = find(qd, "DisposeRgn");
    void (*setRectRgn)(char **, int16_t, int16_t, int16_t, int16_t) = find(qd, "SetRectRgn");
    void (*unionRgn)(char **, char **, char **) = find(qd, "UnionRgn");
    unsigned char (*equalRgn)(char **, char **) = find(qd, "EqualRgn");
    void (*handleToRgn)(char **, char **) = find(qd, "HandleToRgn");
    void (*rgnToHandle)(char **, char **) = find(qd, "RgnToHandle");
    char **(*newHandle)(long) = find(qd, "NewHandle");
    void (*disposeHandle)(char **) = find(qd, "DisposeHandle");
    long (*getHandleSize)(char **) = find(qd, "GetHandleSize");
    void (*setHandleSize)(char **, long) = find(qd, "SetHandleSize");
    if (!newRgn || !disposeRgn || !setRectRgn || !unionRgn || !equalRgn || !handleToRgn || !rgnToHandle || !newHandle || !disposeHandle ||
        !getHandleSize || !setHandleSize) return;

    char **region = newRgn(), **other = newRgn(), **handle = newHandle(0);
    setRectRgn(region, 1, 2, 30, 40);
    rgnToHandle(region, handle);
    check(getHandleSize(handle) == 10 && host16(*handle) == 10, "RgnToHandle: a rectangle takes 10 bytes");
    handleToRgn(handle, other);
    check(equalRgn(region, other), "HandleToRgn: a rectangle");

    setRectRgn(other, 20, 30, 60, 70);
    unionRgn(region, other, region);
    rgnToHandle(region, handle);
    check(getHandleSize(handle) == host16(*region) && getHandleSize(handle) > 10, "RgnToHandle: two rectangles");
    handleToRgn(handle, other);
    check(equalRgn(region, other), "HandleToRgn: two rectangles");

    // A block cut short is no region.
    setHandleSize(handle, 12);
    setRectRgn(other, 0, 0, 5, 5);
    handleToRgn(handle, other);
    setRectRgn(region, 0, 0, 5, 5);
    check(equalRgn(region, other), "HandleToRgn: a short block changes nothing");
    disposeHandle(handle);
    disposeRgn(region);
    disposeRgn(other);
}

// The one display: ID 0x100, whose device is the main one.
static void displays(void *qd) {
    void **(*getMainDevice)(void) = find(qd, "GetMainDevice");
    int16_t (*displayOfDevice)(void **, uint32_t *, unsigned char) = find(qd, "DMGetDisplayIDByGDevice");
    int16_t (*deviceOfDisplay)(uint32_t, void ***, unsigned char) = find(qd, "DMGetGDeviceByDisplayID");
    if (!getMainDevice || !displayOfDevice || !deviceOfDisplay) return;
    uint32_t display = 0;
    void **device = NULL;
    check(displayOfDevice(getMainDevice(), &display, 1) == 0 && display == 0x100, "DMGetDisplayIDByGDevice");
    check(deviceOfDisplay(display, &device, 1) == 0 && device == getMainDevice(), "DMGetGDeviceByDisplayID");
    check(deviceOfDisplay(99, &device, 0) == -6229, "DMGetGDeviceByDisplayID: an unknown display");
    device = NULL;
    check(deviceOfDisplay(99, &device, 1) == 0 && device == getMainDevice(), "DMGetGDeviceByDisplayID: the main display instead");
}

// Families by name and number.
static void fonts(void *qd) {
    void (*getFNum)(const unsigned char *, int16_t *) = find(qd, "GetFNum");
    void (*getFontName)(int16_t, unsigned char *) = find(qd, "GetFontName");
    if (!getFNum || !getFontName) return;
    int16_t family = -1;
    unsigned char name[256] = { 0 };
    getFNum((const unsigned char *)"\005Times", &family);
    check(family == 20, "GetFNum: Times");
    getFontName(3, name);
    check(memcmp(name, "\006Geneva", 7) == 0, "GetFontName: Geneva");
}

// The records of ATSUI that a program makes, two-byte aligned.
typedef struct ATSUTab { int32_t position; uint16_t type; } __attribute__((packed, aligned(2))) ATSUTab;
typedef struct ATSUAttributeInfo { uint32_t tag; unsigned long size; } ATSUAttributeInfo;

// A style and a layout, measured and drawn in the current port.
static void atsui(void *qd) {
    int32_t (*createStyle)(void **) = find(qd, "ATSUCreateStyle");
    int32_t (*disposeStyle)(void *) = find(qd, "ATSUDisposeStyle");
    int32_t (*setAttributes)(void *, unsigned long, const uint32_t *, const unsigned long *, void *const *) = find(qd, "ATSUSetAttributes");
    int32_t (*getAllAttributes)(void *, ATSUAttributeInfo *, unsigned long, unsigned long *) = find(qd, "ATSUGetAllAttributes");
    int32_t (*createLayout)(const uint16_t *, unsigned long, unsigned long, unsigned long, unsigned long, const unsigned long *, void *const *,
                            void **) = find(qd, "ATSUCreateTextLayoutWithTextPtr");
    int32_t (*disposeLayout)(void *) = find(qd, "ATSUDisposeTextLayout");
    int32_t (*setTabs)(void *, const ATSUTab *, unsigned long) = find(qd, "ATSUSetTabArray");
    int32_t (*getTabs)(void *, unsigned long, ATSUTab *, unsigned long *) = find(qd, "ATSUGetTabArray");
    int32_t (*bounds)(void *, unsigned long, unsigned long, int32_t *, int32_t *, int32_t *, int32_t *) = find(qd, "ATSUGetUnjustifiedBounds");
    int32_t (*glyphInfo)(void *, unsigned long, unsigned long, unsigned long *, void *) = find(qd, "ATSUGetGlyphInfo");
    int32_t (*drawText)(void *, unsigned long, unsigned long, int32_t, int32_t) = find(qd, "ATSUDrawText");
    if (!createStyle || !disposeStyle || !setAttributes || !getAllAttributes || !createLayout || !disposeLayout || !setTabs || !getTabs ||
        !bounds || !glyphInfo || !drawText) return;

    void *style = NULL, *layout = NULL;
    check(createStyle(&style) == 0 && style != NULL, "ATSUCreateStyle");
    uint32_t tag = 262;                                                 // kATSUSizeTag
    unsigned long size = 4, count = 0;
    int32_t points = 24 << 16;
    void *value = &points;
    check(setAttributes(style, 1, &tag, &size, &value) == 0, "ATSUSetAttributes");
    ATSUAttributeInfo info = { 0, 0 };
    check(getAllAttributes(style, &info, 1, &count) == 0 && count == 1 && info.tag == 262 && info.size == 4, "ATSUGetAllAttributes");

    static const uint16_t text[] = { 'H', 'e', 'l', 'l', 'o' };
    unsigned long length = 5;
    check(createLayout(text, 0, 5, 5, 1, &length, &style, &layout) == 0 && layout != NULL, "ATSUCreateTextLayoutWithTextPtr");
    ATSUTab tabs[2] = { { 10 << 16, 0 }, { 20 << 16, 1 } }, found[2] = { { 0, 0 }, { 0, 0 } };
    check(setTabs(layout, tabs, 2) == 0 && getTabs(layout, 2, found, &count) == 0 && count == 2, "ATSUSetTabArray");
    check(found[1].position == 20 << 16 && found[1].type == 1, "ATSUGetTabArray: 6 bytes a tab");
    int32_t before = -1, after = 0, ascent = 0, descent = 0;
    check(bounds(layout, 0xFFFFFFFF, 0xFFFFFFFF, &before, &after, &ascent, &descent) == 0 && after > 0 && ascent > 0, "ATSUGetUnjustifiedBounds");
    check(glyphInfo(layout, 0xFFFFFFFF, 0xFFFFFFFF, &size, NULL) == 0 && size == 8 + 5 * 28, "ATSUGetGlyphInfo: 28 bytes a glyph");
    check(drawText(layout, 0xFFFFFFFF, 0xFFFFFFFF, 2 << 16, 30 << 16) == 0, "ATSUDrawText");
    check(disposeLayout(layout) == 0 && disposeLayout(layout) == -8790, "ATSUDisposeTextLayout");
    check(disposeStyle(style) == 0, "ATSUDisposeStyle");
}

static short shielded[4];

static void shield(short left, short top, short right, short bottom) {
    shielded[0] = left;
    shielded[1] = top;
    shielded[2] = right;
    shielded[3] = bottom;
}

static int32_t glyphs(void *stream, unsigned long size) { return stream == shielded ? (int32_t)size : -1; }

// A routine is called through the pointer made for it.
static void routines(void *qd) {
    void *(*newShield)(void (*)(short, short, short, short)) = find(qd, "NewQDJShieldCursorUPP");
    void (*invokeShield)(short, short, short, short, void *) = find(qd, "InvokeQDJShieldCursorUPP");
    void (*disposeShield)(void *) = find(qd, "DisposeQDJShieldCursorUPP");
    void *(*newGlyphs)(int32_t (*)(void *, unsigned long)) = find(qd, "NewQDStdGlyphsUPP");
    int32_t (*invokeGlyphs)(void *, unsigned long, void *) = find(qd, "InvokeQDStdGlyphsUPP");
    if (!newShield || !invokeShield || !disposeShield || !newGlyphs || !invokeGlyphs) return;
    void *pointer = newShield(shield);
    invokeShield(1, 2, 3, 4, pointer);
    disposeShield(pointer);
    check(shielded[0] == 1 && shielded[1] == 2 && shielded[2] == 3 && shielded[3] == 4, "InvokeQDJShieldCursorUPP");
    check(invokeGlyphs(shielded, 12, newGlyphs(glyphs)) == 12, "InvokeQDStdGlyphsUPP");
}

// A style goes through a handle of CarbonCore's.
static void styleHandles(void *qd) {
    int32_t (*createStyle)(void **) = find(qd, "ATSUCreateStyle");
    int32_t (*disposeStyle)(void *) = find(qd, "ATSUDisposeStyle");
    int32_t (*setAttributes)(void *, unsigned long, const uint32_t *, const unsigned long *, void *const *) = find(qd, "ATSUSetAttributes");
    int32_t (*getAttribute)(void *, uint32_t, unsigned long, void *, unsigned long *) = find(qd, "ATSUGetAttribute");
    int32_t (*copyToHandle)(void *, char **) = find(qd, "ATSUCopyToHandle");
    int32_t (*pasteFromHandle)(void *, char **) = find(qd, "ATSUPasteFromHandle");
    char **(*newHandle)(long) = find(qd, "NewHandle");
    void (*disposeHandle)(char **) = find(qd, "DisposeHandle");
    long (*getHandleSize)(char **) = find(qd, "GetHandleSize");
    if (!createStyle || !disposeStyle || !setAttributes || !getAttribute || !copyToHandle || !pasteFromHandle || !newHandle || !disposeHandle ||
        !getHandleSize) return;
    void *style = NULL, *other = NULL;
    createStyle(&style);
    createStyle(&other);
    uint32_t tag = 262;                                                 // kATSUSizeTag
    unsigned long size = 4;
    int32_t points = 24 << 16, found = 0;
    void *value = &points;
    setAttributes(style, 1, &tag, &size, &value);
    char **handle = newHandle(0);
    // Twenty bytes of counts, then the one attribute's tag, size and value.
    check(copyToHandle(style, handle) == 0 && getHandleSize(handle) == 32, "ATSUCopyToHandle");
    check(pasteFromHandle(other, handle) == 0 && getAttribute(other, 262, 4, &found, NULL) == 0 && found == points, "ATSUPasteFromHandle");
    check(copyToHandle(style, NULL) == -50 && pasteFromHandle(other, NULL) == -50, "ATSUCopyToHandle: no handle");
    disposeHandle(handle);
    disposeStyle(style);
    disposeStyle(other);
}

// A font profile's file is made, changed and opened again. There are no fonts
// to add on the machine this runs on.
static void fontProfiles(void *qd) {
    int16_t (*pathMakeRef)(const char *, void *, unsigned char *) = find(qd, "FSPathMakeRef");
    int16_t (*getCatalogInfo)(const void *, uint32_t, void *, void *, void *, void *) = find(qd, "FSGetCatalogInfo");
    int16_t (*getFInfo)(const void *, void *) = find(qd, "FSpGetFInfo");
    int32_t (*create)(const void *, uint32_t, unsigned long, uint32_t, void **) = find(qd, "FNSProfileCreate");
    int32_t (*createWithRef)(const void *, unsigned long, const uint16_t *, uint32_t, unsigned long, uint32_t, void **) =
        find(qd, "FNSProfileCreateWithFSRef");
    int32_t (*openWithRef)(const void *, unsigned char, void **) = find(qd, "FNSProfileOpenWithFSRef");
    int32_t (*clear)(void *) = find(qd, "FNSProfileClear");
    int32_t (*count)(void *, unsigned long *) = find(qd, "FNSProfileCountReferences");
    int32_t (*closeProfile)(void *) = find(qd, "FNSProfileClose");
    if (!pathMakeRef || !getCatalogInfo || !getFInfo || !create || !createWithRef || !openWithRef || !clear || !count || !closeProfile) return;

    char folder[] = "/dev/shm/QDLoad32.XXXXXX", path[64];
    uint8_t parent[80], file[80], spec[70];
    if (mkdtemp(folder) == NULL || pathMakeRef(folder, parent, NULL) != 0) {
        check(0, "FNSProfileCreateWithFSRef: no folder to work in");
        return;
    }
    static const uint16_t name[] = { 'F', 'o', 'n', 't', 's' };
    void *profile = NULL;
    unsigned long references = 9;
    check(createWithRef(parent, 5, name, 0, 0, 2, &profile) == -29583, "FNSProfileCreateWithFSRef: version 2");
    check(createWithRef(parent, 5, name, 0, 0, 0, &profile) == 0 && profile != NULL, "FNSProfileCreateWithFSRef");
    snprintf(path, sizeof path, "%s/Fonts", folder);
    check(pathMakeRef(path, file, NULL) == 0 && getCatalogInfo(file, 0, NULL, NULL, spec, NULL) == 0, "FNSProfileCreateWithFSRef: no file");
    uint32_t info[4] = { 0 };
    check(getFInfo(spec, info) == 0 && info[0] == 0x666E7370 && info[1] == 0x666E7320, "FNSProfileCreateWithFSRef: the file's type");
    void *again = NULL;
    check(openWithRef(file, 0, &again) == -29582 && again == NULL, "FNSProfileOpen: one nothing was added to");
    check(clear(profile) == 0 && count(profile, &references) == 0 && references == 0, "FNSProfileClear");
    check(closeProfile(profile) == 0 && closeProfile(profile) == -29582, "FNSProfileClose");
    check(create(spec, 0, 0, 0, &profile) == -48, "FNSProfileCreate: a file there already");
    check(openWithRef(file, 0, &again) == 0 && count(again, &references) == 0 && references == 0, "FNSProfileOpenWithFSRef");
    check(clear(again) == -54 && closeProfile(again) == 0, "FNSProfileOpenWithFSRef: only to be read");
    unlink(path);
    snprintf(path, sizeof path, "%s/._Fonts", folder);
    unlink(path);
    rmdir(folder);
}

// The pixels of the current port that aren't white.
static int drawn(void *qd, int width, int height) {
    void (*getCPixel)(int16_t, int16_t, uint16_t *) = find(qd, "GetCPixel");
    int count = 0;
    for (int y = 0; getCPixel && y < height; y++) {
        for (int x = 0; x < width; x++) {
            uint16_t color[3];
            getCPixel(x, y, color);
            if (color[0] != 0xFFFF || color[1] != 0xFFFF || color[2] != 0xFFFF) count++;
        }
    }
    return count;
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: Load32 <libQD.so>\n");
        return 2;
    }
    void *qd = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    if (qd == NULL) {
        printf("dlopen: %s\n", dlerror());
        return 1;
    }
    SetRectProc setRect = (SetRectProc)dlsym(qd, "SetRect");
    OffsetRectProc offsetRect = (OffsetRectProc)dlsym(qd, "OffsetRect");
    EqualRectProc equalRect = (EqualRectProc)dlsym(qd, "EqualRect");
    NewGWorldProc newGWorld = (NewGWorldProc)dlsym(qd, "NewGWorld");
    GetGWorldPixMapProc getGWorldPixMap = (GetGWorldPixMapProc)dlsym(qd, "GetGWorldPixMap");
    DisposeGWorldProc disposeGWorld = (DisposeGWorldProc)dlsym(qd, "DisposeGWorld");
    if (!setRect || !offsetRect || !equalRect || !newGWorld || !getGWorldPixMap || !disposeGWorld) {
        printf("QuickDraw's functions are not found through the library\n");
        return 1;
    }
    find(qd, "FMActivateFonts");                                        // a placeholder

    Rect rect, expected = { 15, 12, 25, 32 };
    setRect(&rect, 2, 5, 22, 15);
    offsetRect(&rect, 10, 10);
    if (!equalRect(&rect, &expected)) {
        printf("OffsetRect: %d %d %d %d\n", rect.top, rect.left, rect.bottom, rect.right);
        failures++;
    }

    // A 32-bit pixel map: pixelSize is at offset 32 when packSize, a long
    // after two shorts and a Rect, sits at 18 as Carbon has it.
    Rect bounds = { 0, 0, 10, 10 };
    GWorldPtr world = NULL;
    int16_t status = newGWorld(&world, 32, &bounds, NULL, NULL, 0);
    if (status != 0 || world == NULL) {
        printf("NewGWorld: %d\n", status);
        failures++;
    } else {
        PixMapHandle pixels = getGWorldPixMap(world);
        uint16_t rowBytes = pixels ? host16(*pixels + 4) : 0;
        uint16_t pixelSize = pixels ? host16(*pixels + 32) : 0;
        if (!(rowBytes & 0x8000) || (rowBytes & 0x3FFF) < 40 || pixelSize != 32) {
            printf("GetGWorldPixMap: rowBytes %#x, pixelSize %u\n", rowBytes, pixelSize);
            failures++;
        }
        disposeGWorld(world);
    }

    regions(qd);
    displays(qd);
    fonts(qd);
    routines(qd);
    styleHandles(qd);
    fontProfiles(qd);
    void (*setGWorld)(GWorldPtr, void *) = find(qd, "SetGWorld");
    void (*eraseRect)(const Rect *) = find(qd, "EraseRect");
    Rect page = { 0, 0, 40, 100 };
    if (setGWorld && eraseRect && newGWorld(&world, 32, &page, NULL, NULL, 0) == 0) {
        setGWorld(world, NULL);
        eraseRect(&page);
        check(drawn(qd, 100, 40) == 0, "EraseRect");
        atsui(qd);
        check(drawn(qd, 100, 40) > 20, "ATSUDrawText: nothing drawn");
        disposeGWorld(world);
    }
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
