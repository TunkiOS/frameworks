// Opens the 32-bit Linux QD as a loader would, by its path, and finds its
// functions through the library: Graphite's QuickDraw behind it answers the
// ones it implements, QD's own work with CarbonCore's handles, and the others
// resolve to placeholders. A graphics world's pixel map has Carbon's 32-bit
// layout, two-byte aligned. Core Graphics' functions are found through the
// library too, which needs ours.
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

// The least a TrueType font file can be and still be read as one: a directory of four tables, of which 'head' says
// how many units its em has. It has no names and no glyphs.
static int writeFont(const char *path) {
    uint8_t font[144] = { 0, 1, 0, 0, 0, 4 };
    static const struct { const char *tag; uint8_t offset, length; } tables[] = {
        { "cmap", 132, 4 }, { "glyf", 136, 4 }, { "head", 76, 54 }, { "loca", 140, 4 } };
    for (int index = 0; index < 4; index++) {
        uint8_t *entry = font + 12 + 16 * index;
        memcpy(entry, tables[index].tag, 4);
        entry[11] = tables[index].offset;
        entry[15] = tables[index].length;
    }
    font[76 + 18] = 0x03;                                               // 1000 units to the em
    font[76 + 19] = 0xE8;
    FILE *file = fopen(path, "wb");
    if (file == NULL) return 0;
    size_t written = fwrite(font, 1, sizeof font, file);
    fclose(file);
    return written == sizeof font;
}

// A program's own font file is activated, found among the fonts by its file, and deactivated.
static void fontFiles(void *qd) {
    int32_t (*pathMakeRef)(const char *, void *, unsigned char *) = find(qd, "FSPathMakeRef");
    int16_t (*getCatalogInfo)(const void *, uint32_t, void *, void *, void *, void *) = find(qd, "FSGetCatalogInfo");
    int32_t (*activate)(const void *, const void *, void *, uint32_t) = find(qd, "FMActivateFonts");
    int32_t (*deactivate)(const void *, const void *, void *, uint32_t) = find(qd, "FMDeactivateFonts");
    int32_t (*container)(uint32_t, void *) = find(qd, "FMGetFontContainer");
    int32_t (*containerOfInstance)(int16_t, int16_t, int16_t, void *) = find(qd, "FMGetFontContainerFromFontFamilyInstance");
    int32_t (*instanceOfFont)(uint32_t, int16_t *, int16_t *) = find(qd, "FMGetFontFamilyInstanceFromFont");
    int32_t (*createIterator)(const void *, void *, uint32_t, void *) = find(qd, "FMCreateFontIterator");
    int32_t (*nextFont)(void *, uint32_t *) = find(qd, "FMGetNextFont");
    int32_t (*disposeIterator)(void *) = find(qd, "FMDisposeFontIterator");
    uint32_t (*generation)(void) = find(qd, "FMGetGeneration");
    if (!pathMakeRef || !getCatalogInfo || !activate || !deactivate || !container || !containerOfInstance || !instanceOfFont
        || !createIterator || !nextFont || !disposeIterator || !generation) return;

    char folder[] = "/dev/shm/QDLoad32.XXXXXX", path[64], other[64];
    uint8_t reference[80], spec[70], notAFont[70], missing[70], found[70];
    if (mkdtemp(folder) == NULL) {
        check(0, "FMActivateFonts: no folder to work in");
        return;
    }
    snprintf(path, sizeof path, "%s/Own.ttf", folder);
    snprintf(other, sizeof other, "%s/Notes", folder);
    FILE *notes = fopen(other, "wb");
    if (notes) { fputs("not a font", notes); fclose(notes); }
    check(writeFont(path) && notes != NULL, "FMActivateFonts: the files can't be made");
    check(pathMakeRef(path, reference, NULL) == 0 && getCatalogInfo(reference, 0, NULL, NULL, spec, NULL) == 0, "FMActivateFonts: no file");
    check(pathMakeRef(other, reference, NULL) == 0 && getCatalogInfo(reference, 0, NULL, NULL, notAFont, NULL) == 0, "FMActivateFonts: no notes");
    memcpy(missing, spec, sizeof missing);
    memcpy(missing + 6, "\004Gone", 5);                                 // the name, after the volume and the folder

    uint32_t before = generation();
    check(activate(NULL, NULL, NULL, 0) == -50 && deactivate(NULL, NULL, NULL, 0) == -50, "FMActivateFonts: no file given");
    check(activate(missing, NULL, NULL, 0) == -43, "FMActivateFonts: a file that isn't there");
    check(activate(notAFont, NULL, NULL, 0) == -985 && generation() == before, "FMActivateFonts: a file that is no font");
    check(deactivate(spec, NULL, NULL, 0) == -985, "FMDeactivateFonts: a file not activated");
    check(activate(spec, NULL, NULL, 0) == 0 && generation() == before + 1, "FMActivateFonts");
    check(activate(spec, NULL, NULL, 0) == -985 && generation() == before + 1, "FMActivateFonts: twice");

    // The font is among the Font Manager's, and its file is the one activated.
    uint32_t iterator[16] = { 0 }, font = 0, own = 0;
    check(createIterator(NULL, NULL, 0, iterator) == 0, "FMCreateFontIterator");
    while (own == 0 && nextFont(iterator, &font) == 0) {
        memset(found, 0, sizeof found);
        if (container(font, found) == 0 && memcmp(found, spec, 6 + 1 + spec[6]) == 0) own = font;
    }
    disposeIterator(iterator);
    check(own != 0, "FMGetFontContainer: the activated font's file");
    int16_t family = -1, style = -1;
    memset(found, 0, sizeof found);
    check(instanceOfFont(own, &family, &style) == 0 && containerOfInstance(family, style, 12, found) == 0
          && memcmp(found, spec, 6 + 1 + spec[6]) == 0, "FMGetFontContainerFromFontFamilyInstance");
    check(container(own, NULL) == -50 && container(0, found) == -50 && containerOfInstance(family, style, 12, NULL) == -50,
          "FMGetFontContainer: no font, or nowhere to put its file");
    check(containerOfInstance(31999, 0, 12, found) == -981, "FMGetFontContainerFromFontFamilyInstance: no such family");

    check(deactivate(spec, NULL, NULL, 0) == 0 && generation() == before + 2, "FMDeactivateFonts");
    check(container(own, found) == -50, "FMGetFontContainer: a deactivated font");
    check(deactivate(spec, NULL, NULL, 0) == -985, "FMDeactivateFonts: twice");
    // A folder's font files are activated together.
    check(pathMakeRef(folder, reference, NULL) == 0 && getCatalogInfo(reference, 0, NULL, NULL, found, NULL) == 0
          && activate(found, NULL, NULL, 0) == 0 && container(own, found) == 0, "FMActivateFonts: a folder");
    check(pathMakeRef(folder, reference, NULL) == 0 && getCatalogInfo(reference, 0, NULL, NULL, found, NULL) == 0
          && deactivate(found, NULL, NULL, 0) == 0, "FMDeactivateFonts: a folder");
    unlink(path);
    unlink(other);
    rmdir(folder);
}

// The pixels of the current port that aren't white.
// Core Graphics' 32-bit types: a CGFloat is a float.
typedef struct { float x, y, width, height; } CGRect;
typedef const void *Ref;

static int isRect(CGRect rect, float x, float y, float width, float height) {
    return rect.x == x && rect.y == y && rect.width == width && rect.height == height;
}

// A Core Graphics context draws in a port between QDBeginCGContext and
// QDEndCGContext, its y upwards from the port's height; and a region clips a
// context the same way up, as macOS 27.0.1's Carbon does it, which still has
// ClipCGContextToRegion.
static void contexts(void *qd) {
    int16_t (*newGWorld)(GWorldPtr *, int16_t, const Rect *, void *, void *, uint32_t) = find(qd, "NewGWorld");
    void (*disposeGWorld)(GWorldPtr) = find(qd, "DisposeGWorld");
    void (*setGWorld)(GWorldPtr, void *) = find(qd, "SetGWorld");
    void (*eraseRect)(const Rect *) = find(qd, "EraseRect");
    void (*setOrigin)(int16_t, int16_t) = find(qd, "SetOrigin");
    void (*getCPixel)(int16_t, int16_t, uint16_t *) = find(qd, "GetCPixel");
    int32_t (*begin)(GWorldPtr, Ref *) = find(qd, "QDBeginCGContext");
    int32_t (*end)(GWorldPtr, Ref *) = find(qd, "QDEndCGContext");
    int32_t (*create)(GWorldPtr, Ref *) = find(qd, "CreateCGContextForPort");
    int32_t (*sync)(Ref, GWorldPtr) = find(qd, "SyncCGContextOriginWithPort");
    int32_t (*clip)(Ref, const Rect *, char **) = find(qd, "ClipCGContextToRegion");
    char **(*newRgn)(void) = find(qd, "NewRgn");
    void (*disposeRgn)(char **) = find(qd, "DisposeRgn");
    void (*rectRgn)(char **, const Rect *) = find(qd, "RectRgn");
    void (*unionRgn)(char **, char **, char **) = find(qd, "UnionRgn");
    void (*setFill)(Ref, float, float, float, float) = find(qd, "CGContextSetRGBFillColor");
    void (*fillRect)(Ref, CGRect) = find(qd, "CGContextFillRect");
    void (*translate)(Ref, float, float) = find(qd, "CGContextTranslateCTM");
    void (*releaseContext)(Ref) = find(qd, "CGContextRelease");
    CGRect (*clipBox)(Ref) = find(qd, "CGContextGetClipBoundingBox");
    Ref (*createRGB)(void) = find(qd, "CGColorSpaceCreateDeviceRGB");
    Ref (*createBitmap)(void *, size_t, size_t, size_t, size_t, Ref, uint32_t) = find(qd, "CGBitmapContextCreate");
    if (!newGWorld || !disposeGWorld || !setGWorld || !eraseRect || !setOrigin || !getCPixel || !begin || !end || !create || !sync || !clip ||
        !newRgn || !disposeRgn || !rectRgn || !unionRgn || !setFill || !fillRect || !translate || !releaseContext || !clipBox ||
        !createRGB || !createBitmap) return;

    const Rect page = { 0, 0, 40, 100 };
    GWorldPtr world = NULL;
    if (newGWorld(&world, 32, &page, NULL, NULL, 0) != 0 || world == NULL) { check(0, "NewGWorld for a context"); return; }
    setGWorld(world, NULL);
    eraseRect(&page);
    Ref context = NULL, second = (Ref)&page;
    uint16_t in[3] = { 0 }, above[3] = { 0 }, beside[3] = { 0 };
    check(begin(world, &context) == 0 && context != NULL, "QDBeginCGContext");
    check(begin(world, &second) == -50 && second == NULL, "QDBeginCGContext: twice in a port");
    check(begin(NULL, &second) == -50 && begin(world, NULL) == -50, "QDBeginCGContext: nothing to begin with");
    if (context) {
        // 10 points up from the bottom of 40: rows 25 to 35 from the top.
        setFill(context, 1, 0, 0, 1);
        fillRect(context, (CGRect) { 10, 5, 20, 10 });
        Ref other = NULL;
        check(end(world, &other) == -50, "QDEndCGContext: no context");
        check(end(world, &context) == 0 && context == NULL, "QDEndCGContext");
        check(end(world, &context) == -50, "QDEndCGContext: twice");
        getCPixel(15, 30, in);
        getCPixel(15, 20, above);
        getCPixel(35, 30, beside);
        check(in[0] == 0xFFFF && in[1] == 0 && in[2] == 0 && above[1] == 0xFFFF && beside[1] == 0xFFFF, "QDBeginCGContext: what the context drew");
    }
    // The port's point (h, v) is at (h, 40 - v) wherever its origin is.
    setOrigin(50, 100);
    if (begin(world, &context) == 0 && context) {
        setFill(context, 0, 0, 1, 1);
        fillRect(context, (CGRect) { 60, 40 - 130, 10, 10 });
        translate(context, 500, 500);
        check(sync(context, world) == 0, "SyncCGContextOriginWithPort");
        fillRect(context, (CGRect) { 100, 40 - 130, 10, 10 });
        end(world, &context);
        getCPixel(65, 125, in);
        getCPixel(105, 125, above);
        getCPixel(85, 125, beside);
        check(in[2] == 0xFFFF && in[0] == 0 && above[2] == 0xFFFF && above[0] == 0 && beside[0] == 0xFFFF, "QDBeginCGContext: a port whose origin moved");
    } else check(0, "QDBeginCGContext: a second time");
    check(sync(NULL, world) == -50 && sync((Ref)&page, NULL) == -50, "SyncCGContextOriginWithPort: nothing to move");
    setOrigin(0, 0);
    // A context on the port's own pixels, which draws at once.
    check(create(world, &context) == 0 && context != NULL, "CreateCGContextForPort");
    check(create(NULL, &second) == -50 && second == NULL, "CreateCGContextForPort: no port");
    if (context) {
        setFill(context, 0, 1, 0, 1);
        fillRect(context, (CGRect) { 80, 30, 10, 5 });
        getCPixel(85, 7, in);
        getCPixel(85, 12, above);
        check(in[1] == 0xFFFF && in[0] == 0 && above[0] == 0xFFFF, "CreateCGContextForPort: what the context drew");
        releaseContext(context);
    }
    disposeGWorld(world);

    // Regions as clips.
    const Rect inside = { 5, 6, 25, 46 }, lower = { 40, 50, 60, 90 }, whole = { 0, 0, 100, 200 }, part = { 15, 30, 75, 180 }, none = { 0, 0, 0, 0 };
    char **region = newRgn(), **other = newRgn();
    Ref space = createRGB();
    static uint8_t pixels[100][200][4];
    Ref bitmap = createBitmap(pixels, 200, 100, 8, 800, space, 1);
    if (bitmap == NULL) { check(0, "CGBitmapContextCreate for a clip"); return; }
    rectRgn(region, &inside);
    check(clip(bitmap, &whole, region) == 0 && isRect(clipBox(bitmap), 6, 75, 40, 20), "ClipCGContextToRegion");
    // The next one replaces it, and only the rectangle's height counts.
    rectRgn(other, &lower);
    unionRgn(region, other, region);
    check(clip(bitmap, &part, region) == 0 && isRect(clipBox(bitmap), 6, 0, 84, 55), "ClipCGContextToRegion: a second region, in a port elsewhere");
    check(clip(bitmap, &whole, NULL) == 0 && clip(NULL, &whole, region) == 0 && clip(bitmap, NULL, region) == 0 && isRect(clipBox(bitmap), 6, 0, 84, 55),
          "ClipCGContextToRegion: nothing to clip with");
    setFill(bitmap, 1, 1, 1, 1);
    fillRect(bitmap, (CGRect) { 0, 0, 200, 100 });
    check(pixels[99 - 10][60][3] == 255 && pixels[99 - 40][20][3] == 255 && pixels[99 - 30][30][3] == 0 && pixels[99 - 70][60][3] == 0,
          "ClipCGContextToRegion: what gets through");
    // An empty region lets nothing through.
    rectRgn(region, &none);
    memset(pixels, 0, sizeof pixels);
    check(clip(bitmap, &whole, region) == 0, "ClipCGContextToRegion: an empty region");
    fillRect(bitmap, (CGRect) { 0, 0, 200, 100 });
    check(pixels[50][100][3] == 0 && pixels[0][0][3] == 0, "ClipCGContextToRegion: nothing gets through an empty region");
    releaseContext(bitmap);
    disposeRgn(region);
    disposeRgn(other);
}

// A picture of 30 by 20 that paints a red rectangle, at a resolution.
static size_t makePicture(uint8_t *to, int resolution) {
    static const uint8_t start[] = {
        0, 0, 0, 0, 0, 0, 0, 20, 0, 30,           // size, frame: 0, 0, 20, 30
        0, 0x11, 2, 0xFF, 0x0C, 0, 0xFF, 0xFE, 0, 0, // version 2, an extended header
    };
    static const uint8_t rest[] = {
        0, 0, 0, 0, 0, 20, 0, 30, 0, 0, 0, 0,     // the rectangle, reserved
        0, 0x1A, 0xFF, 0xFF, 0, 0, 0, 0,          // a red foreground
        0, 0x31, 0, 5, 0, 5, 0, 15, 0, 25,        // paint 5, 5, 15, 25
        0, 0xFF,                                  // the end
    };
    const uint8_t fixed[] = { resolution >> 8, resolution, 0, 0, resolution >> 8, resolution, 0, 0 };
    memcpy(to, start, sizeof start);
    memcpy(to + sizeof start, fixed, sizeof fixed);
    memcpy(to + sizeof start + sizeof fixed, rest, sizeof rest);
    return sizeof start + sizeof fixed + sizeof rest;
}

// A picture's data becomes a QDPict, which Core Graphics draws.
static void pictures(void *qd) {
    Ref (*providerOf)(void *, const void *, size_t, void *) = find(qd, "CGDataProviderCreateWithData");
    void (*releaseProvider)(Ref) = find(qd, "CGDataProviderRelease");
    void *(*createPict)(Ref) = find(qd, "QDPictCreateWithProvider");
    void *(*createFromURL)(Ref) = find(qd, "QDPictCreateWithURL");
    void *(*retain)(void *) = find(qd, "QDPictRetain");
    void (*release)(void *) = find(qd, "QDPictRelease");
    CGRect (*bounds)(void *) = find(qd, "QDPictGetBounds");
    void (*resolution)(void *, float *, float *) = find(qd, "QDPictGetResolution");
    int32_t (*draw)(Ref, CGRect, void *) = find(qd, "QDPictDrawToCGContext");
    Ref (*createRGB)(void) = find(qd, "CGColorSpaceCreateDeviceRGB");
    Ref (*createBitmap)(void *, size_t, size_t, size_t, size_t, Ref, uint32_t) = find(qd, "CGBitmapContextCreate");
    void (*releaseContext)(Ref) = find(qd, "CGContextRelease");
    if (!providerOf || !releaseProvider || !createPict || !createFromURL || !retain || !release || !bounds || !resolution || !draw ||
        !createRGB || !createBitmap || !releaseContext) return;

    static uint8_t data[512 + 64], fine[64], broken[64];
    size_t size = makePicture(data + 512, 72);
    Ref provider = providerOf(NULL, data + 512, size, NULL), inFile = providerOf(NULL, data, 512 + size, NULL);
    void *pict = createPict(provider), *fromFile = createPict(inFile);
    float across = 0, down = 0;
    check(pict != NULL && isRect(bounds(pict), 0, 0, 30, 20), "QDPictCreateWithProvider");
    check(fromFile != NULL && isRect(bounds(fromFile), 0, 0, 30, 20), "QDPictCreateWithProvider: after a file's 512 bytes");
    if (pict) resolution(pict, &across, &down);
    check(across == 72 && down == 72, "QDPictGetResolution");
    // Twice the pixels to the inch is half the points.
    size_t fineSize = makePicture(fine, 144);
    Ref fineProvider = providerOf(NULL, fine, fineSize, NULL);
    void *finePict = createPict(fineProvider);
    if (finePict) resolution(finePict, &across, &down);
    check(finePict != NULL && across == 144 && down == 144 && isRect(bounds(finePict), 0, 0, 15, 10), "QDPictGetResolution: 144 pixels an inch");
    // No picture: an empty frame, and no version.
    makePicture(broken, 72);
    broken[9] = 0;
    Ref emptyProvider = providerOf(NULL, broken, size, NULL);
    check(createPict(emptyProvider) == NULL, "QDPictCreateWithProvider: an empty frame");
    makePicture(broken, 72);
    broken[11] = 0x12;
    Ref wrongProvider = providerOf(NULL, broken, size, NULL);
    check(createPict(wrongProvider) == NULL && createPict(NULL) == NULL && createFromURL(NULL) == NULL, "QDPictCreateWithProvider: no picture");
    check(isRect(bounds(NULL), 0, 0, 0, 0) && draw(NULL, (CGRect) { 0, 0, 30, 20 }, pict) == -50, "QDPictGetBounds, QDPictDrawToCGContext: nothing");

    // Drawn the right way up, over what is there; and twice the size.
    static uint8_t pixels[40][60][4];
    Ref space = createRGB();
    Ref bitmap = createBitmap(pixels, 60, 40, 8, 240, space, 1);
    if (pict && bitmap) {
        check(retain(pict) == pict, "QDPictRetain");
        release(pict);
        check(draw(bitmap, (CGRect) { 0, 20, 30, 20 }, pict) == 0, "QDPictDrawToCGContext");
        const uint8_t *red = pixels[10][15], *clear = pixels[2][15], *outside = pixels[30][15];
        check(red[0] == 255 && red[1] == 0 && red[2] == 0 && red[3] == 255 && clear[3] == 0 && outside[3] == 0, "QDPictDrawToCGContext: its pixels");
        memset(pixels, 0, sizeof pixels);
        check(draw(bitmap, (CGRect) { 0, 0, 60, 40 }, pict) == 0, "QDPictDrawToCGContext: scaled");
        red = pixels[20][30];
        clear = pixels[5][30];
        check(red[0] == 255 && red[3] == 255 && pixels[28][48][3] == 255 && clear[3] == 0 && pixels[20][54][3] == 0, "QDPictDrawToCGContext: its pixels, scaled");
    } else check(0, "CGBitmapContextCreate for a picture");
    if (bitmap) releaseContext(bitmap);
    release(pict);
    release(fromFile);
    release(finePict);
    release(NULL);
    releaseProvider(provider);
    releaseProvider(inFile);
    releaseProvider(fineProvider);
    releaseProvider(emptyProvider);
    releaseProvider(wrongProvider);
}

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
    fontFiles(qd);
    contexts(qd);
    pictures(qd);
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
    // StandardGlyphs does nothing, and leaves what it is given alone.
    int32_t (*standardGlyphs)(void *, unsigned long) = find(qd, "StandardGlyphs");
    unsigned char stream[4] = { 1, 2, 3, 4 };
    check(standardGlyphs && standardGlyphs(stream, sizeof stream) == -4 && stream[0] == 1 && stream[3] == 4 && standardGlyphs(NULL, 0) == -4,
          "StandardGlyphs");
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
