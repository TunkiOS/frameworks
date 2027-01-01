// Opens the 32-bit Linux ImageCapture as a loader would, by its path, and
// calls Image Capture, which has no service to reach a device through: each
// call answers kICACommunicationErr, in its result and in its parameter
// block's header, and calls no completion routine.
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef int16_t OSErr;
#pragma pack(push, 2)
typedef struct { OSErr err; uint32_t refcon; } ICAHeader;
typedef struct { ICAHeader header; void *object; uint32_t count; } ICAGetChildCountPB;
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

static const char *const exports[] = {
    "ICAGetChildCount", "ICAGetNthChild", "ICAGetObjectInfo", "ICAGetParentOfObject", "ICAGetRootOfObject", "ICAGetObjectRefCon",
    "ICASetObjectRefCon", "ICAGetPropertyCount", "ICAGetNthProperty", "ICAGetPropertyByType", "ICAGetPropertyInfo", "ICAGetPropertyData",
    "ICASetPropertyData", "ICAGetParentOfProperty", "ICAGetRootOfProperty", "ICAGetPropertyRefCon", "ICASetPropertyRefCon", "ICAGetDeviceList",
    "ICAObjectSendMessage", "ICARegisterEventNotification", "ICADownloadFile", "ICACopyObjectPropertyDictionary", "ICAScannerOpenSession",
    "ICAScannerCloseSession", "ICAScannerInitialize", "ICAScannerGetParameters", "ICAScannerSetParameters", "ICAScannerStatus", "ICAScannerStart",
    "ICAImportImage", "ICACopyObjectThumbnail", "ICDNewObject", "ICDDisposeObject", "ICDNewProperty", "ICDDisposeProperty",
};

static int completed;
static void completion(ICAHeader *pb) { completed++; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    check(sizeof(ICAHeader) == 6 && offsetof(ICAHeader, refcon) == 2 && sizeof(ICAGetChildCountPB) == 14 && sizeof exports / sizeof *exports == 35,
          "the header's layout and the exports' count");

    // Every call takes a parameter block, whose first field is the header, and a completion routine.
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) {
        OSErr (*call)(void *, void (*)(ICAHeader *)) = find(exports[index]);
        if (call == NULL) continue;
        ICAGetChildCountPB block;
        memset(&block, 0, sizeof block);
        block.header.refcon = 0x12345678;
        block.object = &block;
        block.count = 7;
        check(call(&block, NULL) == -9900 && block.header.err == -9900 && block.header.refcon == 0x12345678 && block.object == &block && block.count == 7,
              exports[index]);
        block.header.err = 0;
        check(call(&block, completion) == -9900 && block.header.err == -9900 && completed == 0, exports[index]);
        check(call(NULL, NULL) == -50 && call(NULL, completion) == -50 && completed == 0, exports[index]);
    }

    if (failures) return 1;
    printf("ImageCapture: Image Capture passed\n");
    return 0;
}
