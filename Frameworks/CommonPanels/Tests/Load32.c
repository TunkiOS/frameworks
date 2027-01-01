// Opens the 32-bit Linux CommonPanels as a loader would, by its path, and
// calls the color picker and the Fonts panel, neither of which is there to
// show: a color is never chosen, and the panel is never visible.
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef int16_t OSErr;
typedef unsigned char Boolean;
typedef struct { int16_t v, h; } Point;
typedef struct { uint16_t red, green, blue; } RGBColor;
#pragma pack(push, 2)
typedef struct {
    struct { void *profile; uint8_t color[8]; } theColor;
    void *dstProfile;
    uint32_t flags;
    int16_t placeWhere;
    Point dialogOrigin;
    uint32_t pickerType;
    void *eventProc, *colorProc;
    uint32_t colorProcData;
    unsigned char prompt[256];
    int16_t menuItems[6];
    Boolean newColorChosen;
    uint8_t reserved;
} ColorPickerInfo;
#pragma pack(pop)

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

static long changedData;
static void *changedColor;
static void changed(long userData, void *newColor) {
    changedData = userData;
    changedColor = newColor;
}
static Boolean handled(void *event) { return event != NULL; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    check(sizeof(ColorPickerInfo) == 312 && offsetof(ColorPickerInfo, newColorChosen) == 310, "the color picker record's layout");

    Boolean (*getColor)(Point, const unsigned char *, const RGBColor *, RGBColor *) = find("GetColor");
    OSErr (*pickColor)(ColorPickerInfo *) = find("PickColor"), (*nPickColor)(ColorPickerInfo *) = find("NPickColor");
    Boolean (*panelVisible)(void) = find("FPIsFontPanelVisible");
    int32_t (*showHidePanel)(void) = find("FPShowHideFontPanel");
    int32_t (*setFontInfo)(uint32_t, uint32_t, void *, void *) = find("SetFontInfoForSelection");
    void *(*newChanged)(void *) = find("NewColorChangedUPP"), *(*newNChanged)(void *) = find("NewNColorChangedUPP");
    void *(*newEvent)(void *) = find("NewUserEventUPP");
    void (*disposeChanged)(void *) = find("DisposeColorChangedUPP"), (*disposeNChanged)(void *) = find("DisposeNColorChangedUPP");
    void (*disposeEvent)(void *) = find("DisposeUserEventUPP");
    void (*invokeChanged)(long, void *, void *) = find("InvokeColorChangedUPP"), (*invokeNChanged)(long, void *, void *) = find("InvokeNColorChangedUPP");
    Boolean (*invokeEvent)(void *, void *) = find("InvokeUserEventUPP");
    if (failures) return 1;

    // GetColor: not chosen, and the color out is the color in.
    Point where = { 0, 0 };
    RGBColor in = { 0x1111, 0x2222, 0x3333 }, out = { 9, 9, 9 };
    check(getColor(where, (const unsigned char *)"\004Pick", &in, &out) == 0 && memcmp(&in, &out, sizeof in) == 0, "GetColor");
    check(getColor(where, NULL, NULL, &out) == 0 && getColor(where, NULL, &in, NULL) == 0, "GetColor with no colors");

    // PickColor and NPickColor: cancelled, with the record's color left alone.
    ColorPickerInfo info;
    memset(&info, 0, sizeof info);
    memset(info.theColor.color, 0x5A, sizeof info.theColor.color);
    info.newColorChosen = 1;
    info.reserved = 7;
    check(pickColor(&info) == -128 && info.newColorChosen == 0 && info.reserved == 7 && info.theColor.color[0] == 0x5A
          && info.theColor.color[7] == 0x5A && info.menuItems[5] == 0, "PickColor");
    info.newColorChosen = 1;
    check(nPickColor(&info) == -128 && info.newColorChosen == 0 && info.reserved == 7 && info.theColor.color[0] == 0x5A, "NPickColor");
    check(pickColor(NULL) == -128 && nPickColor(NULL) == -128, "PickColor with no record");

    // The Fonts panel: never visible, and can't be shown.
    check(panelVisible() == 0 && showHidePanel() == -8880 && panelVisible() == 0, "the Fonts panel");
    check(setFontInfo('astl', 0, NULL, NULL) == 0 && setFontInfo('qstl', 0, NULL, NULL) == 0 && setFontInfo('zzzz', 0, NULL, NULL) == -8881,
          "SetFontInfoForSelection");

    // Universal procedure pointers are their procedures.
    void *upp = newChanged(changed), *nUPP = newNChanged(changed), *eventUPP = newEvent(handled);
    check(upp == (void *)changed && nUPP == (void *)changed && eventUPP == (void *)handled, "the color picker's UPPs");
    invokeChanged(5, &in, upp);
    check(changedData == 5 && changedColor == &in, "InvokeColorChangedUPP");
    invokeNChanged(6, &out, nUPP);
    check(changedData == 6 && changedColor == &out, "InvokeNColorChangedUPP");
    invokeChanged(7, &in, NULL);
    check(changedData == 6, "InvokeColorChangedUPP with no procedure");
    check(invokeEvent(&in, eventUPP) == 1 && invokeEvent(NULL, eventUPP) == 0 && invokeEvent(&in, NULL) == 0, "InvokeUserEventUPP");
    disposeChanged(upp);
    disposeNChanged(nUPP);
    disposeEvent(eventUPP);

    if (failures) return 1;
    printf("CommonPanels: the color picker and the Fonts panel passed\n");
    return 0;
}
