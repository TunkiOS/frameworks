// Opens the 32-bit Linux CommonPanels as a loader would, by its path, and
// calls the color picker and the Fonts panel, neither of which is there to
// show: a color is never chosen, and the panel is never visible. Then the
// font collections, which are kept. Then the display calibrator and the
// dialog that picks a service on the network, neither of which is there.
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

// The font collections: named lists of font descriptors, none to start with.
static void fontCollections(void) {
    void *(*copyNames)(void) = find("FCCopyCollectionNames"), *(*copyDescriptors)(void *) = find("FCCopyFontDescriptorsInCollection");
    int32_t (*addCollection)(void *, uint32_t) = find("FCAddCollection"), (*removeCollection)(void *) = find("FCRemoveCollection");
    int32_t (*addDescriptor)(void *, void *) = find("FCAddFontDescriptorToCollection");
    int32_t (*removeDescriptor)(void *, void *) = find("FCRemoveFontDescriptorFromCollection");
    void *(*withAttributes)(void *) = find("FCFontDescriptorCreateWithFontAttributes"), *(*withName)(void *, float) = find("FCFontDescriptorCreateWithName");
    void **nameKey = find("kFCFontNameAttribute"), **sizeKey = find("kFCFontSizeAttribute"), **familyKey = find("kFCFontFamilyAttribute");
    void **faceKey = find("kFCFontFaceAttribute"), **visibleKey = find("kFCFontVisibleNameAttribute"), **colorKey = find("kFCFontCGColorAttribute");
    // Core Foundation's, which the library brings with it.
    void *(*makeString)(void *, const char *, uint32_t) = find("CFStringCreateWithCString");
    long (*arrayCount)(void *) = find("CFArrayGetCount");
    void *(*arrayValue)(void *, long) = find("CFArrayGetValueAtIndex");
    unsigned char (*equal)(void *, void *) = find("CFEqual");
    void (*releaseObject)(void *) = find("CFRelease");
    void *(*makeNumber)(void *, long, const void *) = find("CFNumberCreate");
    void *(*makeDictionary)(void *, const void **, const void **, long, const void *, const void *) = find("CFDictionaryCreate");
    void *keyCallBacks = find("kCFTypeDictionaryKeyCallBacks"), *valueCallBacks = find("kCFTypeDictionaryValueCallBacks");
    if (failures) return;

    const uint32_t ascii = 0x0600;
    void *project = makeString(NULL, "Project", ascii), *favorites = makeString(NULL, "Favorites", ascii), *other = makeString(NULL, "Other", ascii);
    void *helveticaName = makeString(NULL, "Helvetica", ascii), *nameText = makeString(NULL, "NSFontNameAttribute", ascii);
    check(*nameKey != NULL && equal(*nameKey, nameText) && *sizeKey != NULL && *familyKey != NULL && *faceKey != NULL && *visibleKey != NULL
          && *colorKey != NULL && !equal(*sizeKey, *nameKey), "the font attributes' keys");

    void *names = copyNames();
    check(names != NULL && arrayCount(names) == 0, "FCCopyCollectionNames with no collections");
    if (names) releaseObject(names);
    check(copyDescriptors(project) == NULL && copyDescriptors(NULL) == NULL, "FCCopyFontDescriptorsInCollection with no collection");

    check(addCollection(project, 0) == 0 && addCollection(favorites, 0) == 0 && addCollection(project, 0) == -48 && addCollection(NULL, 0) == -50,
          "FCAddCollection");
    names = copyNames();
    check(names != NULL && arrayCount(names) == 2 && equal(arrayValue(names, 0), project) && equal(arrayValue(names, 1), favorites),
          "FCCopyCollectionNames");
    if (names) releaseObject(names);

    // A descriptor of a name and a size, and the same font from a dictionary.
    double twelve = 12, eighteen = 18;
    void *twelvePoints = makeNumber(NULL, 13, &twelve), *eighteenPoints = makeNumber(NULL, 13, &eighteen);   // kCFNumberDoubleType
    const void *keys[2] = { *nameKey, *sizeKey }, *same[2] = { helveticaName, twelvePoints }, *larger[2] = { helveticaName, eighteenPoints };
    void *sameAttributes = makeDictionary(NULL, keys, same, 2, keyCallBacks, valueCallBacks);
    void *largerAttributes = makeDictionary(NULL, keys, larger, 2, keyCallBacks, valueCallBacks);
    void *emptyAttributes = makeDictionary(NULL, NULL, NULL, 0, keyCallBacks, valueCallBacks);
    void *named = withName(helveticaName, 12), *described = withAttributes(sameAttributes), *large = withAttributes(largerAttributes);
    check(named != NULL && described != NULL && large != NULL, "FCFontDescriptorCreateWithName, FCFontDescriptorCreateWithFontAttributes");
    check(withName(NULL, 12) == NULL && withAttributes(NULL) == NULL && withAttributes(emptyAttributes) == NULL && withAttributes(project) == NULL,
          "a font descriptor of nothing");
    if (failures) return;

    check(addDescriptor(named, project) == 0 && addDescriptor(large, project) == 0 && addDescriptor(described, project) == 0
          && addDescriptor(named, other) == -43 && addDescriptor(NULL, project) == -50 && addDescriptor(named, NULL) == -50
          && addDescriptor(project, project) == -50, "FCAddFontDescriptorToCollection");
    void *held = copyDescriptors(project), *none = copyDescriptors(favorites);
    check(held != NULL && arrayCount(held) == 2 && arrayValue(held, 0) == named && arrayValue(held, 1) == large,
          "FCCopyFontDescriptorsInCollection");
    check(none != NULL && arrayCount(none) == 0, "FCCopyFontDescriptorsInCollection of an empty collection");
    if (held) releaseObject(held);
    if (none) releaseObject(none);

    // The descriptor from the dictionary describes the one that was added by name.
    check(removeDescriptor(described, project) == 0 && removeDescriptor(described, project) == -43 && removeDescriptor(large, favorites) == -43
          && removeDescriptor(large, other) == -43 && removeDescriptor(NULL, project) == -50, "FCRemoveFontDescriptorFromCollection");
    held = copyDescriptors(project);
    check(held != NULL && arrayCount(held) == 1 && arrayValue(held, 0) == large, "a collection after a descriptor is removed");
    if (held) releaseObject(held);

    check(removeCollection(project) == 0 && removeCollection(project) == -43 && removeCollection(NULL) == -50 && copyDescriptors(project) == NULL,
          "FCRemoveCollection");
    names = copyNames();
    check(names != NULL && arrayCount(names) == 1 && equal(arrayValue(names, 0), favorites), "the collections after one is removed");
    if (names) releaseObject(names);
    check(removeCollection(favorites) == 0, "FCRemoveCollection of the last collection");

    releaseObject(named);
    releaseObject(described);
    releaseObject(large);
    releaseObject(sameAttributes);
    releaseObject(largerAttributes);
    releaseObject(emptyAttributes);
    releaseObject(twelvePoints);
    releaseObject(eighteenPoints);
    releaseObject(nameText);
    releaseObject(helveticaName);
    releaseObject(other);
    releaseObject(favorites);
    releaseObject(project);
}

// The display calibrator, which isn't there: calibrating is cancelled.
#pragma pack(push, 2)
typedef struct { uint32_t dataSize, displayID, profileLocationSize; void *profileLocationPtr, *eventProc; Boolean isGood; } CalibratorInfo;
typedef struct { uint16_t version; uint32_t dialogOptionFlags; unsigned char windowTitle[256], actionButtonLabel[256], cancelButtonLabel[256], message[256]; } NSLDialogOptions;
#pragma pack(pop)

static void *calibrateEventSeen;
static void calibrateEvent(void *event) { calibrateEventSeen = event; }
static Boolean canCalibrate(uint32_t displayID, unsigned char *message) { message[0] = 1; message[1] = 'x'; return displayID == 7; }
static OSErr calibrateProcedure(CalibratorInfo *info) { info->isGood = 1; return 12; }

static void calibrator(void) {
    OSErr (*calibrate)(CalibratorInfo *) = find("CMCalibrateDisplay");
    void *(*newEvent)(void *) = find("NewCalibrateEventUPP"), *(*newCan)(void *) = find("NewCanCalibrateUPP"), *(*newCalibrate)(void *) = find("NewCalibrateUPP");
    void (*disposeEvent)(void *) = find("DisposeCalibrateEventUPP"), (*disposeCan)(void *) = find("DisposeCanCalibrateUPP");
    void (*disposeCalibrate)(void *) = find("DisposeCalibrateUPP");
    void (*invokeEvent)(void *, void *) = find("InvokeCalibrateEventUPP");
    Boolean (*invokeCan)(uint32_t, unsigned char *, void *) = find("InvokeCanCalibrateUPP");
    OSErr (*invokeCalibrate)(CalibratorInfo *, void *) = find("InvokeCalibrateUPP");
    if (failures) return;
    check(sizeof(CalibratorInfo) == 22 && offsetof(CalibratorInfo, isGood) == 20, "the calibrator record's layout");
    int thing = 0;
    CalibratorInfo info = { sizeof info, 1, 0, &thing, NULL, 1 };
    check(calibrate(&info) == -128 && info.isGood == 0 && info.profileLocationPtr == &thing && info.displayID == 1, "CMCalibrateDisplay");
    // A record that says it is too short to hold isGood is left alone.
    info.dataSize = 20;
    info.isGood = 1;
    check(calibrate(&info) == -128 && info.isGood == 1 && calibrate(NULL) == -128, "CMCalibrateDisplay with a short record or none");

    void *eventUPP = newEvent(calibrateEvent), *canUPP = newCan(canCalibrate), *calibrateUPP = newCalibrate(calibrateProcedure);
    unsigned char message[256] = { 0 };
    invokeEvent(&thing, eventUPP);
    check(eventUPP != NULL && calibrateEventSeen == &thing, "InvokeCalibrateEventUPP");
    check(invokeCan(7, message, canUPP) == 1 && message[1] == 'x' && invokeCan(8, message, canUPP) == 0 && invokeCan(7, message, NULL) == 0,
          "InvokeCanCalibrateUPP");
    info.isGood = 0;
    check(invokeCalibrate(&info, calibrateUPP) == 12 && info.isGood == 1 && invokeCalibrate(&info, NULL) == -50, "InvokeCalibrateUPP");
    invokeEvent(&thing, NULL);
    disposeEvent(eventUPP);
    disposeCan(canUPP);
    disposeCalibrate(calibrateUPP);
}

// The dialog that picks a service on the network, which isn't there.
static int filterCalls;
static Boolean urlFilter(char *url, unsigned char *displayString) { filterCalls++; displayString[0] = (unsigned char)strlen(url); return url[0] == 'h'; }
static void *dialogEventSeen, *dialogContextSeen;
static void dialogEvent(void *event, void *context) { dialogEventSeen = event; dialogContextSeen = context; }

static void networkServices(void) {
    int32_t (*defaults)(NSLDialogOptions *) = find("NSLGetDefaultDialogOptions");
    int32_t (*getURL)(NSLDialogOptions *, void *, void *, void *, char *, char **) = find("NSLStandardGetURL");
    char *(*freeURL)(char *) = find("NSLFreeURL");
    OSErr (*saveAlias)(uint32_t, const char *, const char *) = find("NSLSaveURLAliasToFolder");
    void *(*newFilter)(void *) = find("NewNSLURLFilterUPP"), *(*newEvent)(void *) = find("NewNSLEventUPP");
    void (*disposeFilter)(void *) = find("DisposeNSLURLFilterUPP"), (*disposeEvent)(void *) = find("DisposeNSLEventUPP");
    Boolean (*invokeFilter)(char *, unsigned char *, void *) = find("InvokeNSLURLFilterUPP");
    void (*invokeEvent)(void *, void *, void *) = find("InvokeNSLEventUPP");
    if (failures) return;
    check(sizeof(NSLDialogOptions) == 1030 && offsetof(NSLDialogOptions, message) == 774, "the dialog options' layout");
    struct { NSLDialogOptions options; uint8_t after[4]; } record;
    memset(&record, 0x5A, sizeof record);
    check(defaults(&record.options) == 0 && record.options.version == 0 && record.options.dialogOptionFlags == 0
          && record.options.windowTitle[0] == 0 && record.options.actionButtonLabel[0] == 0 && record.options.cancelButtonLabel[0] == 0
          && record.options.message[0] == 0 && record.options.message[255] == 0 && record.after[0] == 0x5A, "NSLGetDefaultDialogOptions");
    check(defaults(NULL) == -4176, "NSLGetDefaultDialogOptions with no options");

    int thing = 0;
    char types[] = "Web Servers,http,https", text[] = "http://example.com", *url = text;
    void *filterUPP = newFilter(urlFilter), *eventUPP = newEvent(dialogEvent);
    check(getURL(&record.options, eventUPP, &thing, filterUPP, types, &url) == -128 && url == NULL && filterCalls == 0 && dialogEventSeen == NULL,
          "NSLStandardGetURL");
    url = text;
    check(getURL(NULL, NULL, NULL, NULL, types, &url) == -128 && url == NULL && getURL(NULL, NULL, NULL, NULL, types, NULL) == -4176,
          "NSLStandardGetURL with no options or no place for the URL");
    check(freeURL(NULL) == NULL && freeURL(text) == NULL && text[0] == 'h', "NSLFreeURL");
    check(saveAlias('desk', text, "Example") == -4175 && saveAlias('desk', NULL, "Example") == -4176 && saveAlias('desk', text, NULL) == -4176,
          "NSLSaveURLAliasToFolder");

    unsigned char shown[256] = { 0 };
    check(invokeFilter(text, shown, filterUPP) == 1 && shown[0] == strlen(text) && filterCalls == 1 && invokeFilter(types, shown, filterUPP) == 0
          && invokeFilter(text, shown, NULL) == 0, "InvokeNSLURLFilterUPP");
    invokeEvent(&thing, &record, eventUPP);
    check(dialogEventSeen == &thing && dialogContextSeen == &record, "InvokeNSLEventUPP");
    invokeEvent(&thing, &record, NULL);
    disposeFilter(filterUPP);
    disposeEvent(eventUPP);
}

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

    fontCollections();
    calibrator();
    networkServices();

    if (failures) return 1;
    printf("CommonPanels: the color picker, the Fonts panel, the font collections, the calibrator and the network dialog passed\n");
    return 0;
}
