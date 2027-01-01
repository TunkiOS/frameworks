// Opens the Linux Apple Event Manager as a loader would, by its path, and
// makes, reads, coerces and flattens descriptors, and sends an event to a
// handler of this process. What is expected is what Tests/main.m checks of
// the same calls on macOS; the sizes are those of the processor's pointers.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef uint32_t DescType;
typedef int16_t OSErr;
typedef int32_t OSStatus;
typedef long Size;
typedef unsigned char Boolean;
#pragma pack(push, 2)
typedef struct { DescType descriptorType; void *dataHandle; } AEDesc;
typedef struct { DescType descKey; AEDesc descContent; } AEKeyDesc;
#pragma pack(pop)
typedef struct { uint32_t fError, fErrorPos; } AEBuildError;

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

static OSErr (*getParamPtr)(const AEDesc *, DescType, DescType, DescType *, void *, Size, Size *);
static OSErr (*putParamPtr)(AEDesc *, DescType, DescType, const void *, Size);
static int handled;

// Answers an event with twice the number it carries.
static OSErr doubleIt(const AEDesc *event, AEDesc *reply, void *context) {
    int32_t number = 0;
    DescType type = 0;
    Size size = 0;
    handled += context == (void *)7;
    if (getParamPtr(event, '----', 'long', &type, &number, sizeof number, &size) != 0) return -1701;
    number *= 2;
    return putParamPtr(reply, '----', 'long', &number, sizeof number);
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    check(sizeof(AEDesc) == 4 + sizeof(void *) && sizeof(AEKeyDesc) == 8 + sizeof(void *), "the structures' sizes");

    OSErr (*createDesc)(DescType, const void *, Size, AEDesc *) = find("AECreateDesc");
    OSErr (*disposeDesc)(AEDesc *) = find("AEDisposeDesc");
    OSErr (*duplicateDesc)(const AEDesc *, AEDesc *) = find("AEDuplicateDesc");
    OSErr (*coerceDesc)(const AEDesc *, DescType, AEDesc *) = find("AECoerceDesc");
    OSErr (*getDescData)(const AEDesc *, void *, Size) = find("AEGetDescData");
    Size (*getDescDataSize)(const AEDesc *) = find("AEGetDescDataSize");
    OSErr (*createList)(const void *, Size, Boolean, AEDesc *) = find("AECreateList");
    OSErr (*putPtr)(AEDesc *, long, DescType, const void *, Size) = find("AEPutPtr");
    OSErr (*countItems)(const AEDesc *, long *) = find("AECountItems");
    OSErr (*getNthPtr)(const AEDesc *, long, DescType, DescType *, DescType *, void *, Size, Size *) = find("AEGetNthPtr");
    OSErr (*getArray)(const AEDesc *, signed char, void *, Size, DescType *, Size *, long *) = find("AEGetArray");
    Boolean (*checkIsRecord)(const AEDesc *) = find("AECheckIsRecord");
    OSErr (*createAppleEvent)(DescType, DescType, const AEDesc *, int16_t, int32_t, AEDesc *) = find("AECreateAppleEvent");
    OSErr (*installEventHandler)(DescType, DescType, void *, void *, Boolean) = find("AEInstallEventHandler");
    OSStatus (*sendMessage)(const AEDesc *, AEDesc *, int32_t, long) = find("AESendMessage");
    Size (*sizeOfFlattenedDesc)(const AEDesc *) = find("AESizeOfFlattenedDesc");
    OSStatus (*flattenDesc)(const AEDesc *, char *, Size, Size *) = find("AEFlattenDesc");
    OSStatus (*unflattenDesc)(const void *, AEDesc *) = find("AEUnflattenDesc");
    OSStatus (*buildDesc)(AEDesc *, AEBuildError *, const char *, ...) = find("AEBuildDesc");
    void **nameKey = find("kAERemoteProcessNameKey");
    getParamPtr = find("AEGetParamPtr");
    putParamPtr = find("AEPutParamPtr");
    if (failures) return 1;
    check(*nameKey != NULL, "kAERemoteProcessNameKey");

    // A descriptor's data, a copy of it, and the text of a number.
    int32_t number = 42, read = 0;
    AEDesc desc = { 0, NULL }, copy = { 0, NULL }, text = { 0, NULL };
    check(createDesc('long', &number, sizeof number, &desc) == 0 && desc.descriptorType == 'long' && desc.dataHandle != NULL, "AECreateDesc");
    check(getDescDataSize(&desc) == 4 && getDescData(&desc, &read, sizeof read) == 0 && read == 42, "AEGetDescData");
    check(duplicateDesc(&desc, &copy) == 0 && copy.descriptorType == 'long' && getDescDataSize(&copy) == 4, "AEDuplicateDesc");
    char digits[8] = { 0 };
    check(coerceDesc(&desc, 'TEXT', &text) == 0 && text.descriptorType == 'TEXT' && getDescDataSize(&text) == 2
          && getDescData(&text, digits, sizeof digits) == 0 && memcmp(digits, "42", 2) == 0, "AECoerceDesc");
    check(disposeDesc(&text) == 0 && text.dataHandle == NULL && text.descriptorType == 'null', "AEDisposeDesc");
    // What needs CarbonCore, which this program hasn't loaded, fails without it: a file reference as a file URL,
    // a path as a file reference, and a descriptor printed into a handle of the Memory Manager.
    {
        OSStatus (*printToHandle)(const AEDesc *, void ***) = find("AEPrintDescToHandle");
        char reference[80] = { 1 };
        const char *root = "/";
        AEDesc file = { 0, NULL }, path = { 0, NULL }, none = { 0, NULL };
        void **printed = (void **)&none;
        createDesc('fsrf', reference, sizeof reference, &file);
        createDesc('TEXT', root, 1, &path);
        check(coerceDesc(&file, 'furl', &none) == -1700 && coerceDesc(&path, 'fsrf', &none) == -1700, "file coercions without a File Manager");
        check(coerceDesc(&file, 'fsrf', &none) == 0 && getDescDataSize(&none) == 80, "a file reference as itself");
        check(printToHandle(&desc, &printed) != 0 && printed == NULL, "AEPrintDescToHandle without a Memory Manager");
        disposeDesc(&none);
        disposeDesc(&path);
        disposeDesc(&file);
    }
    disposeDesc(&copy);

    // A list of numbers, and its items as an array of descriptors.
    AEDesc list = { 0, NULL };
    long count = 0;
    DescType keyword = 0, type = 0;
    Size size = 0;
    check(createList(NULL, 0, 0, &list) == 0 && list.descriptorType == 'list' && !checkIsRecord(&list), "AECreateList");
    for (int32_t item = 1; item <= 3; item++) check(putPtr(&list, 0, 'long', &item, sizeof item) == 0, "AEPutPtr");
    check(countItems(&list, &count) == 0 && count == 3, "AECountItems");
    read = 0;
    check(getNthPtr(&list, 2, 'long', &keyword, &type, &read, sizeof read, &size) == 0 && read == 2 && type == 'long' && size == 4, "AEGetNthPtr");
    AEDesc items[3];
    memset(items, 0, sizeof items);
    Size itemSize = 0;
    long itemCount = 0;
    read = 0;
    // kAEDescArray is 3.
    check(getArray(&list, 3, items, sizeof items, &type, &itemSize, &itemCount) == 0 && itemCount == 3
          && items[2].descriptorType == 'long' && getDescData(&items[2], &read, sizeof read) == 0 && read == 3, "AEGetArray");
    for (int index = 0; index < 3; index++) disposeDesc(&items[index]);

    // The list as bytes, and back.
    Size flatSize = sizeOfFlattenedDesc(&list), written = 0;
    char flat[256];
    AEDesc unflattened = { 0, NULL };
    check(flatSize > 0 && flatSize <= (Size)sizeof flat && flattenDesc(&list, flat, sizeof flat, &written) == 0 && written == flatSize, "AEFlattenDesc");
    count = 0;
    check(unflattenDesc(flat, &unflattened) == 0 && unflattened.descriptorType == 'list' && countItems(&unflattened, &count) == 0 && count == 3,
          "AEUnflattenDesc");
    disposeDesc(&unflattened);
    disposeDesc(&list);

    // A descriptor from text, with arguments after it.
    AEDesc built = { 0, NULL };
    AEBuildError error = { 99, 99 };
    count = 0;
    read = 0;
    check(buildDesc(&built, &error, "[@, long(@)]", &desc, (int32_t)7) == 0 && built.descriptorType == 'list' && countItems(&built, &count) == 0
          && count == 2 && getNthPtr(&built, 2, 'long', &keyword, &type, &read, sizeof read, &size) == 0 && read == 7, "AEBuildDesc");
    disposeDesc(&built);

    // An event to this process reaches its handler, whose answer comes back.
    struct { uint32_t high, low; } self = { 0, 2 };
    AEDesc target = { 0, NULL }, event = { 0, NULL }, reply = { 0, NULL };
    check(createDesc('psn ', &self, sizeof self, &target) == 0, "AECreateDesc of a process");
    // kAutoGenerateReturnID is -1, kAnyTransactionID 0.
    check(createAppleEvent('Test', 'Dble', &target, -1, 0, &event) == 0 && event.descriptorType == 'aevt', "AECreateAppleEvent");
    number = 21;
    check(putParamPtr(&event, '----', 'long', &number, sizeof number) == 0, "AEPutParamPtr");
    check(installEventHandler('Test', 'Dble', (void *)doubleIt, (void *)7, 0) == 0, "AEInstallEventHandler");
    read = 0;
    // kAEWaitReply is 3.
    check(sendMessage(&event, &reply, 3, 60) == 0 && handled == 1, "AESendMessage");
    check(getParamPtr(&reply, '----', 'long', &type, &read, sizeof read, &size) == 0 && read == 42, "the reply");
    disposeDesc(&reply);
    disposeDesc(&event);
    disposeDesc(&target);
    disposeDesc(&desc);

    if (failures) return 1;
    printf("the Apple Event Manager loads and answers\n");
    return 0;
}
