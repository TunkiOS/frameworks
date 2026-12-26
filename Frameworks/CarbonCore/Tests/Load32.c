// Opens the 32-bit Linux CarbonCore as a loader would, by its path, and
// calls the Memory Manager and the Resource Manager through it. The
// resources are the program's own: a file of them named for the program,
// beside it, which the test writes first, as a bundle's resource map is
// found.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef char **Handle;

typedef Handle (*NewHandleProc)(int32_t);
typedef void (*HandleProc)(Handle);
typedef int32_t (*GetHandleSizeProc)(Handle);
typedef void (*SetHandleSizeProc)(Handle, int32_t);
typedef int8_t (*HGetStateProc)(Handle);
typedef int16_t (*ErrorProc)(void);
typedef int16_t (*PtrToHandProc)(const void *, Handle *, int32_t);
typedef Handle (*GetResourceProc)(uint32_t, int16_t);
typedef int16_t (*CountResourcesProc)(uint32_t);
typedef void (*GetResInfoProc)(Handle, int16_t *, uint32_t *, unsigned char *);
typedef int16_t (*HomeResFileProc)(Handle);

typedef void *Collection;
typedef Collection (*NewCollectionProc)(void);
typedef void (*CollectionProc)(Collection);
typedef int32_t (*CountCollectionProc)(Collection);
typedef int16_t (*AddCollectionItemProc)(Collection, uint32_t, int32_t, int32_t, const void *);
typedef int16_t (*GetCollectionItemProc)(Collection, uint32_t, int32_t, int32_t *, void *);
typedef int16_t (*CollectionHandleProc)(Collection, Handle);
typedef int16_t (*FlattenProc)(int32_t, void *, void *);
typedef void *(*NewFlattenProc)(FlattenProc);
typedef int16_t (*FlattenCollectionProc)(Collection, void *, void *);

static int failures = 0;

static int32_t flattenedLength = 0;
static int16_t countBytes(int32_t size, void *data, void *refCon) {
    (void)data;
    flattenedLength += size;
    return refCon == &flattenedLength ? 0 : -1;
}

static void expect(int ok, const char *what) {
    if (!ok) {
        printf("FAIL: %s\n", what);
        failures++;
    }
}

static void put32(unsigned char *at, uint32_t value) {
    at[0] = value >> 24; at[1] = value >> 16; at[2] = value >> 8; at[3] = value;
}

static void put16(unsigned char *at, uint16_t value) {
    at[0] = value >> 8; at[1] = value;
}

// A file of one resource, 'TEXT' 128 named "Greeting", in the resource
// fork format: a header, the data, and the map.
static int writeResources(const char *path) {
    unsigned char file[256 + 9 + 64];
    memset(file, 0, sizeof file);
    const char *text = "hello";
    uint32_t dataLength = 4 + 5;
    uint32_t mapOffset = 256 + dataLength;
    unsigned char *data = file + 256;
    put32(data, 5);
    memcpy(data + 4, text, 5);
    unsigned char *map = file + mapOffset;
    // Map: header copy (16), next map (4), file (2), attributes (2),
    // type list offset, name list offset; the type list, the reference
    // list and the names.
    put16(map + 24, 28);
    unsigned char *types = map + 28;
    put16(types, 0);
    put32(types + 2, 0x54455854);
    put16(types + 6, 0);
    put16(types + 8, 2 + 8);
    unsigned char *reference = types + 10;
    put16(reference, 128);
    put16(reference + 2, 0);
    reference[4] = 0;
    reference[5] = 0; reference[6] = 0; reference[7] = 0;
    put32(reference + 8, 0);
    uint16_t namesOffset = 28 + 10 + 12;
    put16(map + 26, namesOffset);
    unsigned char *names = map + namesOffset;
    names[0] = 8;
    memcpy(names + 1, "Greeting", 8);
    uint32_t mapLength = namesOffset + 9;
    put32(file, 256); put32(file + 4, mapOffset); put32(file + 8, dataLength); put32(file + 12, mapLength);
    memcpy(map, file, 16);
    FILE *out = fopen(path, "wb");
    if (out == NULL) return 0;
    size_t written = fwrite(file, 1, mapOffset + mapLength, out);
    fclose(out);
    return written == mapOffset + mapLength;
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: Load32 <libCarbonCore.so>\n");
        return 2;
    }
    char path[1024];
    snprintf(path, sizeof path, "%s.rsrc", argv[0]);
    expect(writeResources(path), "the program's resource file is written");

    void *core = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    if (core == NULL) {
        printf("dlopen: %s\n", dlerror());
        return 1;
    }
    NewHandleProc newHandle = (NewHandleProc)dlsym(core, "NewHandle");
    HandleProc disposeHandle = (HandleProc)dlsym(core, "DisposeHandle");
    HandleProc hLock = (HandleProc)dlsym(core, "HLock");
    HGetStateProc hGetState = (HGetStateProc)dlsym(core, "HGetState");
    GetHandleSizeProc getHandleSize = (GetHandleSizeProc)dlsym(core, "GetHandleSize");
    SetHandleSizeProc setHandleSize = (SetHandleSizeProc)dlsym(core, "SetHandleSize");
    ErrorProc memError = (ErrorProc)dlsym(core, "MemError");
    PtrToHandProc ptrToHand = (PtrToHandProc)dlsym(core, "PtrToHand");
    GetResourceProc getResource = (GetResourceProc)dlsym(core, "GetResource");
    CountResourcesProc countResources = (CountResourcesProc)dlsym(core, "CountResources");
    GetResInfoProc getResInfo = (GetResInfoProc)dlsym(core, "GetResInfo");
    HomeResFileProc homeResFile = (HomeResFileProc)dlsym(core, "HomeResFile");
    ErrorProc resError = (ErrorProc)dlsym(core, "ResError");
    ErrorProc curResFile = (ErrorProc)dlsym(core, "CurResFile");
    HandleProc releaseResource = (HandleProc)dlsym(core, "ReleaseResource");
    expect(newHandle && disposeHandle && hLock && hGetState && getHandleSize && setHandleSize && memError && ptrToHand
           && getResource && countResources && getResInfo && homeResFile && resError && curResFile && releaseResource,
           "the functions are found");
    if (failures) return 1;

    // A handle's block, sized, locked and copied.
    Handle handle = newHandle(8);
    expect(handle != NULL && *handle != NULL && memError() == 0, "NewHandle gives a block");
    memcpy(*handle, "abcdefgh", 8);
    setHandleSize(handle, 4096);
    expect(getHandleSize(handle) == 4096 && memcmp(*handle, "abcdefgh", 8) == 0, "SetHandleSize keeps the contents");
    hLock(handle);
    expect((hGetState(handle) & 0x80) != 0, "HLock locks it");
    setHandleSize(handle, 8192);
    expect(memError() == -108, "a locked handle does not grow");
    disposeHandle(handle);
    Handle copy = NULL;
    expect(ptrToHand("xyz", &copy, 3) == 0 && copy && getHandleSize(copy) == 3 && memcmp(*copy, "xyz", 3) == 0,
           "PtrToHand copies bytes into a new handle");
    disposeHandle(copy);

    // The program's resources.
    Handle text = getResource(0x54455854, 128);
    expect(text != NULL && resError() == 0, "GetResource finds the program's resource");
    if (text) {
        expect(getHandleSize(text) == 5 && memcmp(*text, "hello", 5) == 0, "the resource's bytes are read");
        expect((hGetState(text) & 0x20) != 0, "its handle is a resource's");
        expect(getResource(0x54455854, 128) == text, "the same resource is the same handle");
        int16_t id = 0; uint32_t type = 0; unsigned char name[256] = {0};
        getResInfo(text, &id, &type, name);
        expect(id == 128 && type == 0x54455854 && name[0] == 8 && memcmp(name + 1, "Greeting", 8) == 0, "GetResInfo");
        expect(homeResFile(text) == curResFile(), "its file is the current one");
        releaseResource(text);
    }
    expect(countResources(0x54455854) == 1, "CountResources");
    expect(getResource(0x54455854, 999) == NULL && resError() == -192, "a missing resource is resNotFound");

    // Collections: items under a tag and an ID, and their flattened form,
    // which is big-endian on both machines.
    NewCollectionProc newCollection = (NewCollectionProc)dlsym(core, "NewCollection");
    CollectionProc disposeCollection = (CollectionProc)dlsym(core, "DisposeCollection");
    CountCollectionProc countItems = (CountCollectionProc)dlsym(core, "CountCollectionItems");
    AddCollectionItemProc addItem = (AddCollectionItemProc)dlsym(core, "AddCollectionItem");
    GetCollectionItemProc getItem = (GetCollectionItemProc)dlsym(core, "GetCollectionItem");
    CollectionHandleProc flattenToHandle = (CollectionHandleProc)dlsym(core, "FlattenCollectionToHdl");
    CollectionHandleProc unflatten = (CollectionHandleProc)dlsym(core, "UnflattenCollectionFromHdl");
    NewFlattenProc newFlatten = (NewFlattenProc)dlsym(core, "NewCollectionFlattenUPP");
    FlattenCollectionProc flatten = (FlattenCollectionProc)dlsym(core, "FlattenCollection");
    expect(newCollection && disposeCollection && countItems && addItem && getItem && flattenToHandle && unflatten && newFlatten && flatten,
           "the Collection Manager's functions are found");
    if (failures) return 1;
    const uint32_t tag = 0x76616C75; // 'valu'
    Collection collection = newCollection(), read = newCollection();
    int16_t value = 0x1234;
    int32_t size = sizeof value;
    expect(addItem(collection, tag, 0, sizeof value, &value) == 0 && addItem(collection, tag, 7, 3, "odd") == 0
           && countItems(collection) == 2, "AddCollectionItem");
    value = 0;
    expect(getItem(collection, tag, 0, &size, &value) == 0 && size == 2 && value == 0x1234, "GetCollectionItem");
    expect(getItem(collection, tag, 9, NULL, NULL) == -5751, "a missing item is collectionItemNotFoundErr");
    Handle flat = newHandle(0);
    static const unsigned char start[12] = { 0, 1, 0, 0, 0x40, 0, 0, 0, 0, 0, 0, 2 };
    expect(flattenToHandle(collection, flat) == 0 && getHandleSize(flat) == 62 && memcmp(*flat, start, sizeof start) == 0,
           "FlattenCollectionToHdl");
    expect(flatten(collection, newFlatten(countBytes), &flattenedLength) == 0 && flattenedLength == 62, "FlattenCollection calls its procedure");
    char bytes[4] = {0};
    size = sizeof bytes;
    expect(unflatten(read, flat) == 0 && countItems(read) == 2 && getItem(read, tag, 7, &size, bytes) == 0 && size == 3
           && memcmp(bytes, "odd", 3) == 0, "UnflattenCollectionFromHdl");
    disposeHandle(flat);
    disposeCollection(read);
    disposeCollection(collection);

    remove(path);
    if (failures == 0) printf("CarbonCore Load32: all passed\n");
    return failures ? 1 : 0;
}
