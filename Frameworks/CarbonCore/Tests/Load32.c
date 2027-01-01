// Opens the 32-bit Linux CarbonCore as a loader would, by its path, and
// calls the Memory Manager and the Resource Manager through it. The
// resources are the program's own: a file of them named for the program,
// beside it, which the test writes first, as a bundle's resource map is
// found.
#include <dlfcn.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>
#include <unistd.h>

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

static const char *volatile lastChecked = "nothing";

// Says how far the test got when the library stops it.
static void stopped(int number) {
    char text[256];
    int length = snprintf(text, sizeof text, "FAIL: signal %d after \"%s\"\n", number, lastChecked);
    if (length > 0) (void)!write(STDERR_FILENO, text, length);
    _exit(3);
}

static void expect(int ok, const char *what) {
    lastChecked = what;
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

// A name as the File Manager takes it, its length first.
static unsigned char *pascal(unsigned char *string, const char *text) {
    string[0] = (unsigned char)strlen(text);
    memcpy(string + 1, text, string[0]);
    return string;
}

typedef struct __attribute__((packed)) { int16_t volume; int32_t folder; unsigned char name[64]; } Spec;
typedef struct { uint32_t type, creator; uint16_t flags; int16_t place[2], folder; } FileInfo;

// Files by spec and by name, in a folder of the test's own. It is in memory:
// a 32-bit program under qemu can't list the folders of a disk whose file
// system has 64-bit places in them.
static void testFiles(void *core) {
    int16_t (*hSetVol)(const unsigned char *, int16_t, int32_t) = dlsym(core, "HSetVol");
    int16_t (*hGetVol)(unsigned char *, int16_t *, int32_t *) = dlsym(core, "HGetVol");
    int16_t (*makeSpec)(int16_t, int32_t, const unsigned char *, Spec *) = dlsym(core, "FSMakeFSSpec");
    int16_t (*create)(const Spec *, uint32_t, uint32_t, int16_t) = dlsym(core, "FSpCreate");
    int16_t (*getInfo)(const Spec *, FileInfo *) = dlsym(core, "FSpGetFInfo");
    int16_t (*setInfo)(int16_t, int32_t, const unsigned char *, const FileInfo *) = dlsym(core, "HSetFInfo");
    int16_t (*openData)(const Spec *, int8_t, int16_t *) = dlsym(core, "FSpOpenDF");
    int16_t (*openResources)(int16_t, int32_t, const unsigned char *, int8_t, int16_t *) = dlsym(core, "HOpenRF");
    int16_t (*writeFile)(int16_t, int32_t *, const void *) = dlsym(core, "FSWrite");
    int16_t (*readFile)(int16_t, int32_t *, void *) = dlsym(core, "FSRead");
    int16_t (*setMark)(int16_t, int16_t, int32_t) = dlsym(core, "SetFPos");
    int16_t (*getMark)(int16_t, int32_t *) = dlsym(core, "GetFPos");
    int16_t (*setEnd)(int16_t, int32_t) = dlsym(core, "SetEOF");
    int16_t (*getEnd)(int16_t, int32_t *) = dlsym(core, "GetEOF");
    int16_t (*closeFile)(int16_t) = dlsym(core, "FSClose");
    int16_t (*createFolder)(int16_t, int32_t, const unsigned char *, int32_t *) = dlsym(core, "DirCreate");
    int16_t (*move)(int16_t, int32_t, const unsigned char *, int32_t, const unsigned char *) = dlsym(core, "CatMove");
    int16_t (*delete)(int16_t, int32_t, const unsigned char *) = dlsym(core, "HDelete");
    expect(hSetVol && hGetVol && makeSpec && create && getInfo && setInfo && openData && openResources && writeFile && readFile && setMark
           && getMark && setEnd && getEnd && closeFile && createFolder && move && delete, "the File Manager's functions are found");
    if (failures) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", place[64];
    unsigned char name[256];
    expect(mkdtemp(folder) != NULL, "the test's folder is made");
    snprintf(place, sizeof place, "Macintosh HD:dev:shm:%s", folder + strlen("/dev/shm/"));
    expect(hSetVol(pascal(name, place), 0, 0) == 0, "HSetVol takes a path");
    int16_t volume = 0;
    int32_t home = 0;
    expect(hGetVol(name, &volume, &home) == 0 && volume == -100 && home > 2 && name[0] == 12 && memcmp(name + 1, "Macintosh HD", 12) == 0, "HGetVol");

    Spec spec;
    FileInfo info;
    expect(makeSpec(0, 0, pascal(name, "Letter"), &spec) == -43 && spec.volume == -100 && spec.folder == home && spec.name[0] == 6
           && memcmp(spec.name + 1, "Letter", 6) == 0, "FSMakeFSSpec makes the spec of a file to come");
    expect(create(&spec, 0x74747874, 0x54455854, 0) == 0 && create(&spec, 0, 0, 0) == -48, "FSpCreate");
    expect(getInfo(&spec, &info) == 0 && info.type == 0x54455854 && info.creator == 0x74747874 && info.flags == 0, "FSpGetFInfo");
    info.flags = 0x0400;
    expect(setInfo(volume, home, spec.name, &info) == 0, "HSetFInfo");
    info.flags = 0;
    expect(getInfo(&spec, &info) == 0 && info.flags == 0x0400, "its flags are kept");

    int16_t file = 0, resources = 0;
    int32_t count = 5, number = 0;
    char bytes[8] = {0};
    expect(openData(&spec, 3, &file) == 0 && file > 0, "FSpOpenDF");
    expect(writeFile(file, &count, "hello") == 0 && count == 5 && getEnd(file, &number) == 0 && number == 5, "FSWrite");
    count = 8;
    expect(setMark(file, 1, 3) == 0 && readFile(file, &count, bytes) == -39 && count == 2 && memcmp(bytes, "lo", 2) == 0, "FSRead stops at the end");
    expect(setEnd(file, 1) == 0 && getMark(file, &number) == 0 && number == 1, "SetEOF takes the mark with it");
    expect(openResources(0, 0, spec.name, 1, &resources) == 0 && resources != file && getEnd(resources, &number) == 0 && number == 0, "HOpenRF");
    expect(closeFile(resources) == 0 && closeFile(file) == 0 && closeFile(file) == -38, "FSClose");

    int32_t box = 0;
    unsigned char none[1] = {0};
    expect(createFolder(0, 0, pascal(name, "Box"), &box) == 0 && box != 0, "DirCreate");
    expect(move(0, 0, spec.name, box, none) == 0 && makeSpec(0, 0, spec.name, &spec) == -43, "CatMove");
    expect(delete(0, 0, name) == -47, "a folder with something in it stays");
    expect(delete(0, box, spec.name) == 0 && delete(0, 0, name) == 0, "HDelete");
    expect(rmdir(folder) == 0, "nothing is left");
}

// An FSRef and an FSCatalogInfo, both opaque enough here, and an
// HFSUniStr255.
typedef struct { unsigned char bytes[80]; } Ref;
typedef struct { uint16_t length, characters[255]; } UnicodeName;

static uint32_t wide(UnicodeName *name, const char *text) {
    name->length = (uint16_t)strlen(text);
    for (int i = 0; i < name->length; i++) name->characters[i] = (unsigned char)text[i];
    return name->length;
}

// The File Manager with FSRefs and forks. No folder is gone through, which
// a 32-bit program under qemu can't do on every disk.
static void testReferences(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int32_t (*toPath)(const Ref *, char *, uint32_t) = dlsym(core, "FSRefMakePath");
    int16_t (*compare)(const Ref *, const Ref *) = dlsym(core, "FSCompareFSRefs");
    int16_t (*named)(const Ref *, uint32_t, const uint16_t *, uint32_t, Ref *) = dlsym(core, "FSMakeFSRefUnicode");
    int16_t (*create)(const Ref *, uint32_t, const uint16_t *, uint32_t, const void *, Ref *, Spec *) = dlsym(core, "FSCreateFileUnicode");
    int16_t (*fromSpec)(const Spec *, Ref *) = dlsym(core, "FSpMakeFSRef");
    int16_t (*getInfo)(const Ref *, uint32_t, void *, UnicodeName *, Spec *, Ref *) = dlsym(core, "FSGetCatalogInfo");
    int16_t (*rename)(const Ref *, uint32_t, const uint16_t *, uint32_t, Ref *) = dlsym(core, "FSRenameUnicode");
    int16_t (*delete)(const Ref *) = dlsym(core, "FSDeleteObject");
    int16_t (*resourceName)(UnicodeName *) = dlsym(core, "FSGetResourceForkName");
    int16_t (*openFork)(const Ref *, uint32_t, const uint16_t *, int8_t, int16_t *) = dlsym(core, "FSOpenFork");
    int16_t (*writeFork)(int16_t, uint16_t, int64_t, uint32_t, const void *, uint32_t *) = dlsym(core, "FSWriteFork");
    int16_t (*readFork)(int16_t, uint16_t, int64_t, uint32_t, void *, uint32_t *) = dlsym(core, "FSReadFork");
    int16_t (*setSize)(int16_t, uint16_t, int64_t) = dlsym(core, "FSSetForkSize");
    int16_t (*getSize)(int16_t, int64_t *) = dlsym(core, "FSGetForkSize");
    int16_t (*allocate)(int16_t, uint16_t, uint16_t, int64_t, uint64_t, uint64_t *) = dlsym(core, "FSAllocateFork");
    int16_t (*openInfo)(int16_t, int16_t, int16_t *, int16_t *, void *, Ref *, UnicodeName *) = dlsym(core, "FSGetForkCBInfo");
    int16_t (*closeFork)(int16_t) = dlsym(core, "FSCloseFork");
    int found = fromPath && toPath && compare && named && create && fromSpec && getInfo && rename && delete && resourceName && openFork && writeFork && readFork
        && setSize && getSize && allocate && openInfo && closeFork;
    expect(found, "the File Manager's functions with FSRefs are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", path[128], wanted[128];
    expect(mkdtemp(folder) != NULL, "a folder for FSRefs is made");
    Ref place, file, same;
    Spec spec;
    UnicodeName name;
    unsigned char isFolder = 0;
    expect(fromPath(folder, &place, &isFolder) == 0 && isFolder == 1, "FSPathMakeRef");
    expect(toPath(&place, path, sizeof path) == 0 && strcmp(path, folder) == 0, "FSRefMakePath");
    expect(create(&place, wide(&name, "Letter"), name.characters, 0, NULL, &file, &spec) == 0 && spec.volume == -100 && spec.name[0] == 6, "FSCreateFileUnicode");
    expect(fromSpec(&spec, &same) == 0 && compare(&file, &same) == 0 && compare(&file, &place) == -1420, "FSpMakeFSRef and FSCompareFSRefs");

    int16_t data = 0, resources = 0, next = 0;
    uint32_t count = 0;
    int64_t size = 0;
    uint64_t room = 0;
    char bytes[8] = {0};
    unsigned char record[144];
    expect(openFork(&file, 0, NULL, 3, &data) == 0 && writeFork(data, 1, 0, 5, "hello", &count) == 0 && count == 5, "FSWriteFork");
    expect(readFork(data, 1, 3, 8, bytes, &count) == -39 && count == 2 && memcmp(bytes, "lo", 2) == 0, "FSReadFork stops at the end");
    expect(allocate(data, 0, 2, 0, 1, &room) == 0 && room >= 1, "FSAllocateFork");
    expect(resourceName(&name) == 0 && name.length == 13 && openFork(&file, name.length, name.characters, 3, &resources) == 0 && resources != data
           && setSize(resources, 1, 300) == 0 && getSize(resources, &size) == 0 && size == 300, "the resource fork is apart");
    memset(record, 0, sizeof record);
    expect(openInfo(resources, 0, &next, NULL, record, &same, &name) == 0 && name.length == 13 && compare(&same, &file) == 0, "FSGetForkCBInfo");
    memcpy(&size, record + 24, 8);
    expect(size == 300, "and the size of a fork in it");
    expect(closeFork(resources) == 0 && closeFork(data) == 0 && closeFork(data) == -38, "FSCloseFork");

    memset(record, 0xFF, sizeof record);
    uint64_t length = 0;
    expect(getInfo(&file, 0x4000 | 0x0004, record, &name, NULL, &same) == 0 && name.length == 6 && name.characters[0] == 'L' && compare(&same, &place) == 0, "FSGetCatalogInfo");
    memcpy(&length, record + 104, 8);
    int16_t volume = 0;
    memcpy(&volume, record + 2, 2);
    expect(length == 5 && volume == -100 && record[0] == 0xFF && record[136] == 0xFF, "only what was asked for is stored");

    expect(rename(&file, wide(&name, "Reply"), name.characters, 0, NULL) == 0, "FSRenameUnicode");
    snprintf(wanted, sizeof wanted, "%s/Reply", folder);
    expect(toPath(&file, path, sizeof path) == 0 && strcmp(path, wanted) == 0, "an FSRef finds a file by its new name");
    expect(named(&place, wide(&name, "Letter"), name.characters, 0, &same) == -43 && named(&place, wide(&name, "Reply"), name.characters, 0, &same) == 0
           && compare(&file, &same) == 0, "FSMakeFSRefUnicode");
    expect(delete(&file) == 0 && toPath(&file, path, sizeof path) == -43 && delete(&place) == 0, "FSDeleteObject");
}

// A parameter block. Its fields are two bytes apart at the least, so they
// are reached by their offsets.
typedef struct { unsigned char bytes[144]; } Block;
typedef int16_t (*BlockCall)(Block *);

static void put(Block *block, int offset, int32_t value, int size) {
    int16_t half = (int16_t)value;
    memcpy(block->bytes + offset, size == 2 ? (void *)&half : (void *)&value, size);
}

static int32_t get(const Block *block, int offset, int size) {
    int16_t half = 0;
    int32_t value = 0;
    if (size == 4) memcpy(&value, block->bytes + offset, 4);
    else memcpy(&half, block->bytes + offset, 2);
    return size == 4 ? value : half;
}

// An empty block with a name and the ID of the folder it is in.
static void begin(Block *block, unsigned char *name, int32_t folder) {
    memset(block, 0, sizeof *block);
    put(block, 18, (int32_t)(uintptr_t)name, 4);
    put(block, 48, folder, 4);
}

static int completions;
static int16_t completedWith;

static void completed(Block *block) {
    completions++;
    completedWith = (int16_t)get(block, 16, 2);
}

// The File Manager with parameter blocks.
static void testBlocks(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int16_t (*getInfo)(const Ref *, uint32_t, void *, UnicodeName *, Spec *, Ref *) = dlsym(core, "FSGetCatalogInfo");
    void *(*newCompletion)(void (*)(Block *)) = dlsym(core, "NewIOCompletionUPP");
    BlockCall create = dlsym(core, "PBHCreateSync"), open = dlsym(core, "PBHOpenDFSync"), writeFile = dlsym(core, "PBWriteSync");
    BlockCall readLater = dlsym(core, "PBReadAsync"), getEnd = dlsym(core, "PBGetEOFSync"), closeFile = dlsym(core, "PBCloseSync");
    BlockCall fileInfo = dlsym(core, "PBHGetFInfoSync"), catalogInfo = dlsym(core, "PBGetCatInfoSync"), openInfo = dlsym(core, "PBGetFCBInfoSync");
    BlockCall rename = dlsym(core, "PBHRenameSync"), delete = dlsym(core, "PBHDeleteSync"), deleteLater = dlsym(core, "PBHDeleteAsync");
    BlockCall volume = dlsym(core, "PBHGetVInfoSync"), abilities = dlsym(core, "PBHGetVolParmsSync");
    int found = fromPath && getInfo && newCompletion && create && open && writeFile && readLater && getEnd && closeFile && fileInfo && catalogInfo && openInfo
        && rename && delete && deleteLater && volume && abilities;
    expect(found, "the File Manager's functions with parameter blocks are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX";
    expect(mkdtemp(folder) != NULL, "a folder for parameter blocks is made");
    Ref place;
    unsigned char isFolder = 0;
    uint32_t record[36] = {0};
    // Its number, which is at 8 of its information.
    expect(fromPath(folder, &place, &isFolder) == 0 && getInfo(&place, 0x10, record, NULL, NULL, NULL) == 0, "the folder's information");
    int32_t parent = (int32_t)record[2];

    Block block;
    unsigned char letter[] = "\006Letter", reply[] = "\005Reply", name[256] = {0};
    char bytes[16] = "hello";
    expect(create(NULL) == -50, "a block is needed");
    begin(&block, letter, parent);
    expect(create(&block) == 0 && create(&block) == -48 && get(&block, 16, 2) == -48, "PBHCreateSync");
    expect(open(&block) == 0 && get(&block, 24, 2) > 0, "PBHOpenDFSync");
    put(&block, 32, (int32_t)(uintptr_t)bytes, 4);
    put(&block, 36, 5, 4);
    expect(writeFile(&block) == 0 && get(&block, 40, 4) == 5 && get(&block, 46, 4) == 5, "PBWriteSync");
    expect(getEnd(&block) == 0 && get(&block, 28, 4) == 5, "PBGetEOFSync");
    memset(bytes, 0, sizeof bytes);
    put(&block, 12, (int32_t)(uintptr_t)newCompletion(completed), 4);
    put(&block, 36, 9, 4);
    put(&block, 44, 1, 2);
    put(&block, 46, 1, 4);
    expect(readLater(&block) == 0 && completions == 1 && completedWith == -39 && get(&block, 40, 4) == 4 && memcmp(bytes, "ello", 5) == 0, "PBReadAsync calls its procedure");

    int16_t reference = (int16_t)get(&block, 24, 2);
    begin(&block, name, 0);
    put(&block, 24, reference, 2);
    expect(openInfo(&block) == 0 && name[0] == 6 && memcmp(name + 1, "Letter", 6) == 0 && get(&block, 40, 4) == 5 && get(&block, 58, 4) == parent, "PBGetFCBInfoSync");
    expect(closeFile(&block) == 0 && closeFile(&block) == -38, "PBCloseSync");

    begin(&block, letter, parent);
    expect(fileInfo(&block) == 0 && get(&block, 54, 4) == 5, "PBHGetFInfoSync");
    begin(&block, name, parent);
    put(&block, 28, -1, 2);
    expect(catalogInfo(&block) == 0 && (block.bytes[30] & 0x10) && name[0] == strlen(folder) - 9 && memcmp(name + 1, folder + 9, name[0]) == 0
           && get(&block, 48, 4) == parent, "PBGetCatInfoSync of a folder by its number");
    begin(&block, letter, parent);
    put(&block, 28, (int32_t)(uintptr_t)reply, 4);
    expect(rename(&block) == 0 && rename(&block) == -43, "PBHRenameSync");

    begin(&block, name, 0);
    expect(volume(&block) == 0 && name[0] == 12 && memcmp(name + 1, "Macintosh HD", 12) == 0 && get(&block, 22, 2) == -100 && get(&block, 48, 4) > 0, "PBHGetVInfoSync");
    uint32_t able[8] = {0};
    begin(&block, NULL, 0);
    put(&block, 32, (int32_t)(uintptr_t)able, 4);
    put(&block, 36, sizeof able, 4);
    expect(abilities(&block) == 0 && get(&block, 40, 4) == 32 && able[7] == 255, "PBHGetVolParmsSync");

    begin(&block, reply, parent);
    expect(delete(&block) == 0 && deleteLater(&block) == 0 && get(&block, 16, 2) == -43, "PBHDeleteSync, and PBHDeleteAsync of nothing");
    rmdir(folder);
}

// The blocks for FSRefs, forks and volumes.
static void testReferenceBlocks(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int16_t (*volumeInfo)(int16_t, uint32_t, int16_t *, uint32_t, void *, UnicodeName *, Ref *) = dlsym(core, "FSGetVolumeInfo");
    BlockCall create = dlsym(core, "PBCreateFileUnicodeSync"), open = dlsym(core, "PBOpenForkSync"), writeFork = dlsym(core, "PBWriteForkSync");
    BlockCall readFork = dlsym(core, "PBReadForkSync"), getSize = dlsym(core, "PBGetForkSizeSync"), openInfo = dlsym(core, "PBGetForkCBInfoSync");
    BlockCall closeFork = dlsym(core, "PBCloseForkSync"), iterate = dlsym(core, "PBIterateForksSync"), catalogInfo = dlsym(core, "PBGetCatalogInfoSync");
    BlockCall delete = dlsym(core, "PBDeleteObjectSync"), getVolume = dlsym(core, "PBGetVolumeInfoSync");
    int32_t (*createAndOpen)(Block *) = dlsym(core, "PBCreateFileAndOpenForkUnicodeSync");
    int found = fromPath && volumeInfo && create && open && writeFork && readFork && getSize && openInfo && closeFork && iterate && catalogInfo && delete && getVolume && createAndOpen;
    expect(found, "the functions with blocks for FSRefs are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX";
    expect(mkdtemp(folder) != NULL, "a folder for the blocks for FSRefs is made");
    Ref place, file, other;
    UnicodeName name;
    unsigned char isFolder = 0;
    expect(fromPath(folder, &place, &isFolder) == 0, "the folder's FSRef");
    Block block;
    memset(&block, 0, sizeof block);
    put(&block, 28, (int32_t)(uintptr_t)&place, 4);
    put(&block, 40, wide(&name, "Letter"), 4);
    put(&block, 44, (int32_t)(uintptr_t)name.characters, 4);
    put(&block, 60, (int32_t)(uintptr_t)&file, 4);
    expect(create(&block) == 0 && create(&block) == -48 && get(&block, 16, 2) == -48, "PBCreateFileUnicodeSync");

    char bytes[8] = "hello";
    memset(&block, 0, sizeof block);
    put(&block, 28, (int32_t)(uintptr_t)&file, 4);
    block.bytes[27] = 3;
    expect(open(&block) == 0 && get(&block, 24, 2) > 0, "PBOpenForkSync");
    int16_t reference = (int16_t)get(&block, 24, 2);
    put(&block, 32, (int32_t)(uintptr_t)bytes, 4);
    put(&block, 36, 5, 4);
    int64_t offset = 0;
    expect(writeFork(&block) == 0 && get(&block, 40, 4) == 5, "PBWriteForkSync");
    memcpy(&offset, block.bytes + 46, 8);
    expect(offset == 5, "and the mark after it");
    memset(bytes, 0, sizeof bytes);
    put(&block, 36, 8, 4);
    put(&block, 44, 1, 2);
    offset = 3;
    memcpy(block.bytes + 46, &offset, 8);
    expect(readFork(&block) == -39 && get(&block, 40, 4) == 2 && memcmp(bytes, "lo", 3) == 0, "PBReadForkSync");
    expect(getSize(&block) == 0, "PBGetForkSizeSync");
    memcpy(&offset, block.bytes + 46, 8);
    expect(offset == 5, "and the size it answers");

    Block info;
    memset(&info, 0, sizeof info);
    put(&info, 18, reference, 2);
    put(&info, 26, (int32_t)(uintptr_t)&other, 4);
    put(&info, 34, (int32_t)(uintptr_t)&name, 4);
    expect(openInfo(&info) == 0 && get(&info, 24, 2) == reference && name.length == 0, "PBGetForkCBInfoSync");
    expect(closeFork(&block) == 0 && closeFork(&block) == -38, "PBCloseForkSync");

    memset(&block, 0, sizeof block);
    put(&block, 28, (int32_t)(uintptr_t)&file, 4);
    put(&block, 88, (int32_t)(uintptr_t)&name, 4);
    expect(iterate(&block) == 0 && name.length == 0, "PBIterateForksSync");
    memcpy(&offset, block.bytes + 46, 8);
    expect(offset == 5, "and the size of the data fork");

    memset(&block, 0, sizeof block);
    put(&block, 28, (int32_t)(uintptr_t)&file, 4);
    put(&block, 56, (int32_t)(uintptr_t)&other, 4);
    put(&block, 68, (int32_t)(uintptr_t)&name, 4);
    expect(catalogInfo(&block) == 0 && name.length == 6 && name.characters[5] == 'r', "PBGetCatalogInfoSync");
    expect(delete(&block) == 0, "PBDeleteObjectSync");

    memset(&block, 0, sizeof block);
    put(&block, 18, (int32_t)(uintptr_t)&place, 4);
    put(&block, 22, wide(&name, "Note"), 4);
    put(&block, 26, (int32_t)(uintptr_t)name.characters, 4);
    block.bytes[46] = 3;
    put(&block, 50, (int32_t)(uintptr_t)&file, 4);
    expect(createAndOpen(&block) == 0 && get(&block, 48, 2) > 0, "PBCreateFileAndOpenForkUnicodeSync");
    reference = (int16_t)get(&block, 48, 2);
    memset(&block, 0, sizeof block);
    put(&block, 24, reference, 2);
    put(&block, 28, (int32_t)(uintptr_t)&file, 4);
    expect(closeFork(&block) == 0 && delete(&block) == 0, "its fork is open");
    rmdir(folder);

    unsigned char record[128];
    uint64_t total = 0;
    int16_t volume = 0;
    memset(record, 0xEE, sizeof record);
    expect(volumeInfo(0, 1, &volume, 0x40, record, &name, NULL) == 0 && volume == -100 && name.length == 12 && record[39] == 0xEE && record[56] == 0xEE, "FSGetVolumeInfo");
    memcpy(&total, record + 40, 8);
    expect(total > 0, "and the size of the volume");
    memset(&block, 0, sizeof block);
    put(&block, 24, 2, 4);
    expect(getVolume(&block) == -35, "PBGetVolumeInfoSync after the last volume");
}

// A file of one resource, 'TEXT' 128 named "Greeting", in the resource
// fork format: a header, the data, and the map.
// Making a resource file, writing to it and reading it again.
static void testResourceFiles(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int16_t (*createFile)(const Ref *, uint32_t, const uint16_t *, uint32_t, const void *, uint32_t, const uint16_t *, Ref *, void *) = dlsym(core, "FSCreateResourceFile");
    int16_t (*openFile)(const Ref *, int8_t) = dlsym(core, "FSOpenResFile");
    int16_t (*openFork)(const Ref *, uint32_t, const uint16_t *, int8_t, int16_t *) = dlsym(core, "FSOpenResourceFile");
    int16_t (*openOrphan)(const Ref *, int8_t, int16_t *) = dlsym(core, "FSOpenOrphanResFile");
    unsigned char (*isOpen)(const Ref *, unsigned char *, int16_t *) = dlsym(core, "FSResourceFileAlreadyOpen");
    int16_t (*resourceForkName)(UnicodeName *) = dlsym(core, "FSGetResourceForkName");
    void (*addResource)(Handle, uint32_t, int16_t, const unsigned char *) = dlsym(core, "AddResource");
    void (*setInfo)(Handle, int16_t, const unsigned char *) = dlsym(core, "SetResInfo");
    void (*readPart)(Handle, int32_t, void *, int32_t) = dlsym(core, "ReadPartialResource");
    HandleProc changed = (HandleProc)dlsym(core, "ChangedResource"), removeResource = (HandleProc)dlsym(core, "RemoveResource");
    int16_t (*attributes)(int16_t) = dlsym(core, "GetResFileAttrs");
    void (*update)(int16_t) = dlsym(core, "UpdateResFile"), (*closeFile)(int16_t) = dlsym(core, "CloseResFile");
    int16_t (*top)(int16_t *) = dlsym(core, "GetTopResourceFile"), (*detach)(int16_t) = dlsym(core, "DetachResourceFile");
    int16_t (*insert)(int16_t, int16_t) = dlsym(core, "InsertResourceFile");
    int16_t (*resError)(void) = dlsym(core, "ResError"), (*current)(void) = dlsym(core, "CurResFile");
    Handle (*get)(uint32_t, int16_t) = dlsym(core, "Get1Resource"), (*newString)(const unsigned char *) = dlsym(core, "NewString");
    Handle (*getString)(int16_t) = dlsym(core, "GetString");
    int found = fromPath && createFile && openFile && openFork && openOrphan && isOpen && resourceForkName && addResource && setInfo && readPart && changed
        && removeResource && attributes && update && closeFile && top && detach && insert && resError && current && get && newString && getString;
    expect(found, "the functions for resource files are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX";
    expect(mkdtemp(folder) != NULL, "a folder for resource files is made");
    Ref place, file;
    UnicodeName name, fork;
    unsigned char isFolder = 0, inChain = 0;
    expect(fromPath(folder, &place, &isFolder) == 0 && resourceForkName(&fork) == 0, "the folder's FSRef and the fork's name");
    uint16_t length = (uint16_t)wide(&name, "Settings");
    int16_t before = current(), reference = -1, other = -1;
    expect(createFile(&place, length, name.characters, 0, NULL, fork.length, fork.characters, &file, NULL) == 0, "FSCreateResourceFile");
    expect(createFile(&place, length, name.characters, 0, NULL, fork.length, fork.characters, NULL, NULL) == -48, "a file with resources is a duplicate");
    expect(openFork(&file, 0, NULL, 1, &other) != 0 && other == -1, "the data fork has no resources");
    expect(openFork(&file, fork.length, fork.characters, 3, &reference) == 0 && current() == reference, "FSOpenResourceFile");
    expect(isOpen(&file, &inChain, &other) == 1 && inChain == 1 && other == reference, "FSResourceFileAlreadyOpen");
    expect(top(&other) == 0 && other == reference, "GetTopResourceFile");

    Handle string = newString((const unsigned char *)"\005hello");
    expect(string != NULL && memcmp(*string, "\005hello", 6) == 0, "NewString");
    addResource(string, 0x53545220, 128, (const unsigned char *)"\005First");
    expect(resError() == 0 && getString(128) == string, "AddResource");
    addResource(string, 0x53545220, 129, NULL);
    expect(resError() == -194, "a resource can't be added again");
    expect(attributes(reference) == 0x60, "the file is changed");
    update(reference);
    expect(resError() == 0, "UpdateResFile");
    memcpy(*string, "\005jelly", 6);
    setInfo(string, 130, NULL);
    changed(string);
    expect(resError() == 0, "SetResInfo and ChangedResource");
    closeFile(reference);
    expect(resError() == 0 && current() == before, "CloseResFile");

    reference = openFile(&file, 1);
    expect(reference > 0, "FSOpenResFile");
    string = getString(130);
    expect(string != NULL && memcmp(*string, "\005jelly", 6) == 0 && get(0x53545220, 128) == NULL, "the changed resource is in the file");
    char part[4] = "";
    readPart(string, 1, part, 3);
    expect(resError() == -188 && memcmp(part, "jel", 4) == 0, "ReadPartialResource");
    expect(detach(reference) == 0 && current() == before && isOpen(&file, &inChain, NULL) == 1 && inChain == 0, "DetachResourceFile");
    expect(insert(reference, 4) == 0 && top(&other) == 0 && other == reference, "InsertResourceFile");
    closeFile(reference);
    expect(openOrphan(&file, 1, &reference) == 0 && current() == before, "FSOpenOrphanResFile");
    closeFile(reference);
    removeResource(NULL);
    expect(resError() == -196, "RemoveResource of no resource");

    char item[64];
    snprintf(item, sizeof item, "%s/Settings", folder);
    remove(item);
    snprintf(item, sizeof item, "%s/._Settings", folder);
    remove(item);
    expect(rmdir(folder) == 0, "nothing else is left in the folder");
}

// The folders a program asks for by a type, and one it adds.
static void testFolders(void *core) {
    int16_t (*findFolder)(int16_t, uint32_t, unsigned char, int16_t *, int32_t *) = dlsym(core, "FindFolder");
    int16_t (*fsFindFolder)(int16_t, uint32_t, unsigned char, Ref *) = dlsym(core, "FSFindFolder");
    int32_t (*makePath)(const Ref *, char *, uint32_t) = dlsym(core, "FSRefMakePath");
    int16_t (*add)(uint32_t, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t, const unsigned char *, unsigned char) = dlsym(core, "AddFolderDescriptor");
    int16_t (*describe)(uint32_t, int32_t, uint32_t *) = dlsym(core, "GetFolderDescriptor");
    int16_t (*types)(uint32_t, uint32_t *, uint32_t *) = dlsym(core, "GetFolderTypes"), (*identify)(int16_t, int32_t, uint32_t *) = dlsym(core, "IdentifyFolder");
    int16_t (*folderName)(int16_t, uint32_t, int16_t *, unsigned char *) = dlsym(core, "GetFolderName"), (*removeType)(uint32_t) = dlsym(core, "RemoveFolderDescriptor");
    int16_t (*enclosed)(int16_t, uint32_t, const Ref *, unsigned char *) = dlsym(core, "FSDetermineIfRefIsEnclosedByFolder");
    int found = findFolder && fsFindFolder && makePath && add && describe && types && identify && folderName && removeType && enclosed;
    expect(found, "the functions for folders are found");
    if (!found) return;

    char home[] = "/dev/shm/Load32.XXXXXX", path[128] = "", wanted[128];
    expect(mkdtemp(home) != NULL, "a folder for temporary items is made");
    setenv("TMPDIR", home, 1);
    int16_t volume = 0;
    int32_t folder = 0;
    uint32_t type = 0, count = 0, record[24];
    Ref ref, inner;
    expect(findFolder(-32767, 0x74656D70, 0, &volume, &folder) == 0 && volume == -100 && folder != 0, "FindFolder");
    expect(fsFindFolder(-32767, 0x74656D70, 0, &ref) == 0 && makePath(&ref, path, sizeof path) == 0 && strcmp(path, home) == 0, "FSFindFolder");
    expect(findFolder(-32767, 0x6D696E65, 0, &volume, &folder) == -43 && findFolder(7, 0x74656D70, 0, &volume, &folder) == -35, "folders there are none of");
    expect(add(0x6D696E65, 0, 0x72656C66, 0x74656D70, 0, 0, (const unsigned char *)"\004Mine", 0) == 0, "AddFolderDescriptor");
    expect(add(0x6D696E65, 0, 0x72656C66, 0x74656D70, 0, 0, (const unsigned char *)"\004Mine", 0) == -4271, "a type is added once");
    expect(fsFindFolder(-32767, 0x6D696E65, 0, &inner) == -43 && fsFindFolder(-32767, 0x6D696E65, 1, &inner) == 0, "a folder is made when it is to be");
    snprintf(wanted, sizeof wanted, "%s/Mine", home);
    expect(makePath(&inner, path, sizeof path) == 0 && strcmp(path, wanted) == 0, "and is where its descriptor says");
    expect(findFolder(-32767, 0x6D696E65, 0, &volume, &folder) == 0 && identify(-32767, folder, &type) == 0 && type == 0x6D696E65, "IdentifyFolder");
    expect(describe(0x6D696E65, sizeof record, record) == 0 && record[0] == 96 && record[1] == 0x6D696E65 && record[4] == 0x74656D70
           && memcmp(record + 8, "\004Mine", 5) == 0, "GetFolderDescriptor");
    unsigned char name[64], isInside = 9;
    expect(folderName(-32767, 0x6D696E65, &volume, name) == 0 && memcmp(name, "\004Mine", 5) == 0, "GetFolderName");
    expect(enclosed(-32767, 0x74656D70, &inner, &isInside) == 0 && isInside == 1, "FSDetermineIfRefIsEnclosedByFolder");
    expect(types(1, &count, &type) == 0 && count > 50 && type == 0x6D696E65, "GetFolderTypes");
    expect(removeType(0x6D696E65) == 0 && findFolder(-32767, 0x6D696E65, 0, &volume, &folder) == -43, "RemoveFolderDescriptor");
    expect(rmdir(wanted) == 0 && rmdir(home) == 0, "nothing else is left in the folder");
    unsetenv("TMPDIR");
}

// A record that finds a file after it moves.
static void testAliases(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef"), (*makePath)(const Ref *, char *, uint32_t) = dlsym(core, "FSRefMakePath");
    int16_t (*newAlias)(const Ref *, const Ref *, Handle *) = dlsym(core, "FSNewAlias");
    int16_t (*missing)(const Ref *, uint32_t, const uint16_t *, Handle *, unsigned char *) = dlsym(core, "FSNewAliasMinimalUnicode");
    int16_t (*resolve)(const Ref *, Handle, Ref *, unsigned char *) = dlsym(core, "FSResolveAlias");
    int16_t (*update)(const Ref *, const Ref *, Handle, unsigned char *) = dlsym(core, "FSUpdateAlias");
    int16_t (*match)(const Ref *, uint32_t, Handle, int16_t *, Ref *, unsigned char *, const void *, void *) = dlsym(core, "FSMatchAlias");
    int16_t (*info)(Handle, int16_t, unsigned char *) = dlsym(core, "GetAliasInfo");
    int16_t (*isAlias)(const Ref *, unsigned char *, unsigned char *) = dlsym(core, "FSIsAliasFile");
    int16_t (*resolveFile)(Ref *, unsigned char, unsigned char *, unsigned char *) = dlsym(core, "FSResolveAliasFile");
    int32_t (*size)(Handle) = dlsym(core, "GetAliasSize"), (*handleSize)(Handle) = dlsym(core, "GetHandleSize");
    uint32_t (*userType)(Handle) = dlsym(core, "GetAliasUserType");
    void (*setUserType)(Handle, uint32_t) = dlsym(core, "SetAliasUserType"), (*dispose)(Handle) = dlsym(core, "DisposeHandle");
    int found = fromPath && makePath && newAlias && missing && resolve && update && match && info && isAlias && resolveFile && size && handleSize && userType && setUserType && dispose;
    expect(found, "the functions for aliases are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", old[64], new[64], path[128] = "";
    expect(mkdtemp(folder) != NULL, "a folder for aliases is made");
    snprintf(old, sizeof old, "%s/Letter", folder);
    snprintf(new, sizeof new, "%s/Reply", folder);
    FILE *file = fopen(old, "w");
    if (file) fclose(file);
    Ref place, target, answer;
    unsigned char isFolder = 0, changed = 9, wasAlias = 9, name[64];
    Handle alias = NULL, other = NULL;
    expect(fromPath(folder, &place, &isFolder) == 0 && fromPath(old, &target, &isFolder) == 0, "the FSRefs of a folder and a file");
    expect(newAlias(NULL, &target, &alias) == 0 && alias != NULL && size(alias) == handleSize(alias), "FSNewAlias");
    setUserType(alias, 0x6D696E65);
    expect(userType(alias) == 0x6D696E65 && memcmp(*alias, "mine", 4) == 0, "SetAliasUserType");
    expect(info(alias, 0, name) == 0 && memcmp(name, "\006Letter", 7) == 0 && info(alias, -1, name) == 0 && memcmp(name, "\014Macintosh HD", 13) == 0, "GetAliasInfo");
    expect(resolve(NULL, alias, &answer, &changed) == 0 && changed == 0, "FSResolveAlias");
    expect(update(NULL, &target, alias, &changed) == 0 && changed == 0, "FSUpdateAlias");
    expect(rename(old, new) == 0 && resolve(NULL, alias, &answer, &changed) == 0 && changed == 1 && makePath(&answer, path, sizeof path) == 0 && strcmp(path, new) == 0,
           "an alias finds a file that has another name");
    expect(userType(alias) == 0x6D696E65 && info(alias, 0, name) == 0 && memcmp(name, "\005Reply", 6) == 0, "and has it from then on");
    int16_t count = 1;
    expect(match(NULL, 0x100, alias, &count, &answer, &changed, NULL, NULL) == 0 && count == 1 && changed == 0, "FSMatchAlias");
    expect(isAlias(&answer, &wasAlias, &isFolder) == 0 && wasAlias == 0 && isFolder == 0, "FSIsAliasFile");
    expect(resolveFile(&place, 1, &isFolder, &wasAlias) == 0 && wasAlias == 0 && isFolder == 1, "FSResolveAliasFile");
    UnicodeName none;
    uint32_t length = wide(&none, "None");
    expect(missing(&place, length, none.characters, &other, NULL) == -43 && other != NULL, "an alias of a file that isn't there");
    expect(remove(new) == 0 && resolve(NULL, alias, &answer, &changed) == -43, "an alias of a file that is gone");
    dispose(alias);
    if (other) dispose(other);
    expect(rmdir(folder) == 0, "nothing else is left in the folder");
}

// A 64-bit number as two words, in the processor's order.
typedef struct {
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
    uint32_t hi, lo;
#else
    uint32_t lo, hi;
#endif
} Wide;

// Arithmetic, bits, atomic operations and strings with a length byte.
static void testArithmetic(void *core) {
    int64_t (*multiply)(int64_t, int64_t) = dlsym(core, "S64Multiply"), (*divide)(int64_t, int64_t, int64_t *) = dlsym(core, "S64Divide");
    int64_t (*shift)(int64_t, uint32_t) = dlsym(core, "S64ShiftRight");
    uint64_t (*set)(int32_t) = dlsym(core, "U64Set"), (*swap)(uint64_t) = dlsym(core, "Endian64_Swap");
    int32_t (*compare)(uint64_t, uint64_t) = dlsym(core, "U64Compare"), (*fixMul)(int32_t, int32_t) = dlsym(core, "FixMul");
    unsigned char (*bitTst)(const void *, long) = dlsym(core, "BitTst");
    long (*bitShift)(long, int16_t) = dlsym(core, "BitShift"), (*toLong)(const void *) = dlsym(core, "dec2l");
    Wide *(*wideMultiply)(int32_t, int32_t, Wide *) = dlsym(core, "WideMultiply");
    int32_t (*addAtomic)(int32_t, int32_t *) = dlsym(core, "AddAtomic");
    int8_t (*addAtomic8)(int32_t, int8_t *) = dlsym(core, "AddAtomic8");
    unsigned char (*swapIf)(uint32_t, uint32_t, uint32_t *) = dlsym(core, "CompareAndSwap"), (*testAndSet)(uint32_t, uint8_t *) = dlsym(core, "TestAndSet");
    double (*toDouble)(const void *) = dlsym(core, "dec2num"), (*fromExtended)(const void *) = dlsym(core, "x80tod");
    unsigned char *(*append)(unsigned char *, const unsigned char *) = dlsym(core, "PLstrcat");
    int found = multiply && divide && shift && set && swap && compare && fixMul && bitTst && bitShift && toLong && wideMultiply && addAtomic && addAtomic8
        && swapIf && testAndSet && toDouble && fromExtended && append;
    expect(found, "the functions for arithmetic are found");
    if (!found) return;

    int64_t rest = 0;
    expect(multiply(-3000000000LL, 3) == -9000000000LL && divide(-9000000001LL, 2, &rest) == -4500000000LL && rest == -1, "S64Multiply and S64Divide");
    expect(divide(5, 0, &rest) == 0 && rest == 0 && divide(INT64_MIN, -1, NULL) == INT64_MIN, "divisions without an answer");
    expect(shift(-256, 4) == -16 && set(-2) == 0xFFFFFFFFFFFFFFFEull && swap(0x0102030405060708ull) == 0x0807060504030201ull, "S64ShiftRight, U64Set and Endian64_Swap");
    expect(compare(1ull << 40, 5) == 1 && compare(5, 1ull << 40) == -1, "U64Compare");
    expect(fixMul(0x18000, 0x20000) == 0x30000, "FixMul");
    Wide wide;
    expect(wideMultiply(0x10000, 0x30000, &wide) == &wide && wide.hi == 3 && wide.lo == 0, "WideMultiply");
    unsigned char bits[2] = { 0x01, 0x80 };
    expect(bitTst(bits, 7) == 1 && bitTst(bits, 8) == 1 && bitTst(bits, 9) == 0 && bitShift(3, 4) == 48 && bitShift(48, -4) == 3, "BitTst and BitShift");
    int32_t number = 5;
    int8_t small[4] = { 1, 127, 3, 4 };
    expect(addAtomic(3, &number) == 5 && number == 8 && addAtomic8(1, small + 1) == 127 && small[0] == 1 && small[1] == -128 && small[2] == 3, "AddAtomic");
    uint32_t word = 7;
    expect(swapIf(6, 9, &word) == 0 && word == 7 && swapIf(7, 9, &word) == 1 && word == 9, "CompareAndSwap");
    expect(testAndSet(6, bits) == 0 && bits[0] == 0x03 && testAndSet(6, bits) == 1, "TestAndSet");
    struct { char sign, unused; int16_t exponent; unsigned char length, digits[36], end; } decimal = { 0, 0, -1, 3, "125", 0 };
    expect(toDouble(&decimal) == 12.5 && toLong(&decimal) == 12, "dec2num and dec2l");
    unsigned char extended[10] = { 0x40, 0x00, 0xC0 };
    expect(fromExtended(extended) == 3, "x80tod");
    unsigned char text[16] = "\003abc";
    expect(append(text, (const unsigned char *)"\002de") == text && memcmp(text, "\005abcde", 6) == 0, "PLstrcat");
}

static int16_t answerSelector(uint32_t selector, int32_t *response) {
    *response = 42;
    return 0;
}

static long lastParameter;
static void deferred(long parameter) { lastParameter = parameter; }

// Clocks, Gestalt, queues, low memory and what is left of heap zones.
static void testSystem(void *core) {
    Wide (*upTime)(void) = dlsym(core, "UpTime"), (*toNanoseconds)(Wide) = dlsym(core, "AbsoluteToNanoseconds");
    Wide (*later)(int32_t, Wide) = dlsym(core, "AddDurationToAbsolute");
    int32_t (*between)(Wide, Wide) = dlsym(core, "AbsoluteDeltaToDuration");
    uint32_t (*ticks)(void) = dlsym(core, "TickCount");
    void (*delay)(unsigned long, unsigned long *) = dlsym(core, "Delay"), (*microseconds)(Wide *) = dlsym(core, "Microseconds");
    int16_t (*gestalt)(uint32_t, int32_t *) = dlsym(core, "Gestalt"), (*newGestalt)(uint32_t, const void *) = dlsym(core, "NewGestalt");
    int16_t (*replaceGestalt)(uint32_t, const void *, void *) = dlsym(core, "ReplaceGestalt"), (*newValue)(uint32_t, int32_t) = dlsym(core, "NewGestaltValue");
    void (*enqueue)(void *, void *) = dlsym(core, "Enqueue");
    int16_t (*dequeue)(void *, void *) = dlsym(core, "Dequeue"), (*install)(void *) = dlsym(core, "DTInstall"), (*memError)(void) = dlsym(core, "MemError");
    long (*freeMem)(void) = dlsym(core, "FreeMem");
    void (*setMemErr)(int16_t) = dlsym(core, "LMSetMemErr"), (*setName)(const unsigned char *) = dlsym(core, "LMSetFinderName");
    void (*moveData)(const void *, void *, long) = dlsym(core, "BlockMoveData"), (*executable)(void *, unsigned long) = dlsym(core, "MakeDataExecutable");
    unsigned char *(*name)(void) = dlsym(core, "LMGetFinderName"), *(*program)(void) = dlsym(core, "LMGetCurApName");
    int found = upTime && toNanoseconds && later && between && ticks && delay && microseconds && gestalt && newGestalt && replaceGestalt && newValue && enqueue
        && dequeue && install && memError && freeMem && setMemErr && setName && moveData && executable && name && program;
    expect(found, "the functions for the system are found");
    if (!found) return;

    Wide start = upTime(), next = later(-1500, start);
    expect(toNanoseconds(start).lo == start.lo && toNanoseconds(start).hi == start.hi, "AbsoluteToNanoseconds");
    expect(((uint64_t)next.hi << 32 | next.lo) - ((uint64_t)start.hi << 32 | start.lo) == 1500000 && between(next, start) == -1500 && between(start, next) == 0,
           "times and durations");
    uint32_t before = ticks();
    unsigned long after = 0;
    delay(3, &after);
    Wide micro;
    microseconds(&micro);
    expect(after - before >= 3 && after - before < 600 && (micro.hi || micro.lo), "Delay");

    int32_t answer = 0;
    expect(gestalt(0x73797376, &answer) == 0 && answer == 0x1058, "Gestalt's 'sysv'");
#if defined(__powerpc__)
    expect(gestalt(0x73797361, &answer) == 0 && answer == 2, "Gestalt's 'sysa'");
#else
    expect(gestalt(0x73797361, &answer) == 0 && answer == 10, "Gestalt's 'sysa'");
#endif
    expect(gestalt(0x6D696E65, &answer) == -5551 && newGestalt(0x6D696E65, answerSelector) == 0 && gestalt(0x6D696E65, &answer) == 0 && answer == 42, "NewGestalt");
    int16_t (*old)(uint32_t, int32_t *) = NULL;
    expect(newValue(0x6D696E65, 1) == -5552 && replaceGestalt(0x73797376, answerSelector, &old) == 0 && gestalt(0x73797376, &answer) == 0 && answer == 42, "ReplaceGestalt");
    expect(old && old(0x73797376, &answer) == 0 && answer == 0x1058 && replaceGestalt(0x73797376, old, NULL) == 0, "the function that was replaced");

    unsigned char queue[10] = { 0 };
    void *one[2] = { NULL }, *two[2] = { NULL }, *head = NULL;
    enqueue(one, queue);
    enqueue(two, queue);
    memcpy(&head, queue + 2, sizeof head);
    expect(head == one && one[0] == two && dequeue(one, queue) == 0 && dequeue(one, queue) == -1, "Enqueue and Dequeue");
    struct { void *link; int16_t type, flags; void (*function)(long); long parameter, reserved; } task = { NULL, 0, 0, deferred, 9, 0 };
    expect(install(&task) == 0 && lastParameter == 9, "DTInstall");

    expect(freeMem() > 1 << 24, "FreeMem");
    setMemErr(-108);
    expect(memError() == -108, "LMSetMemErr");
    setMemErr(0);
    expect(memcmp(name(), "\006Finder", 7) == 0 && program()[0] > 0, "the names in low memory");
    setName((const unsigned char *)"\021ABCDEFGHIJKLMNOPQ");
    expect(memcmp(name(), "\017ABCDEFGHIJKLMNO", 16) == 0, "LMSetFinderName");
    char bytes[8] = "abcdef";
    moveData(bytes, bytes + 1, 5);
    expect(memcmp(bytes, "aabcde", 6) == 0, "BlockMoveData");
    executable(bytes, sizeof bytes);
}

// Dates and their text, strings, and the answers of the Script Manager.
static void testText(void *core) {
    void (*toSeconds)(const int16_t *, uint32_t *) = dlsym(core, "DateToSeconds"), (*toDate)(uint32_t, int16_t *) = dlsym(core, "SecondsToDate");
    void (*dateString)(uint32_t, int8_t, unsigned char *, Handle) = dlsym(core, "DateString"), (*longTimeString)(const int64_t *, unsigned char, unsigned char *, Handle) = dlsym(core, "LongTimeString");
    void (*longDate)(const int64_t *, int16_t *) = dlsym(core, "LongSecondsToDate");
    int16_t (*valid)(const int16_t *, int32_t, int64_t *) = dlsym(core, "ValidDate"), (*toggle)(int64_t *, int8_t, int8_t, int16_t, const void *) = dlsym(core, "ToggleDate");
    int16_t (*readDate)(const char *, int32_t, void *, int32_t *, int16_t *) = dlsym(core, "StringToDate"), (*readTime)(const char *, int32_t, void *, int32_t *, int16_t *) = dlsym(core, "StringToTime");
    int32_t (*toUTC)(uint32_t, uint32_t *) = dlsym(core, "ConvertLocalTimeToUTC"), (*toLocal)(uint32_t, uint32_t *) = dlsym(core, "ConvertUTCToLocalTime");
    int32_t (*utcTime)(const void *, double *) = dlsym(core, "UCConvertUTCDateTimeToCFAbsoluteTime"), (*utcDate)(double, void *) = dlsym(core, "UCConvertCFAbsoluteTimeToUTCDateTime");
    int found = toSeconds && toDate && dateString && longTimeString && longDate && valid && toggle && readDate && readTime && toUTC && toLocal && utcTime && utcDate;
    expect(found, "the functions for dates are found");
    if (!found) return;

    int16_t date[7] = { 1992, 1, 31, 13, 5, 9, 0 }, back[7] = { 0 }, fields[14] = { 0 };
    uint32_t seconds = 0, utc = 0, local = 0;
    toSeconds(date, &seconds);
    toDate(seconds, back);
    expect(memcmp(date, back, 12) == 0 && back[6] == 6, "DateToSeconds and SecondsToDate");
    unsigned char text[256];
    dateString(seconds, 2, text, NULL);
    expect(text[0] == 17 && memcmp(text + 1, "Fri, Jan 31, 1992", 17) == 0, "DateString");
    int64_t moment = seconds, checked = 0;
    longTimeString(&moment, 1, text, NULL);
    expect(text[0] == 10 && memcmp(text + 1, "1:05:09 PM", 10) == 0, "LongTimeString");
    longDate(&moment, fields);
    expect(fields[0] == 0 && fields[1] == 1992 && fields[7] == 6 && fields[8] == 31 && fields[10] == 1, "LongSecondsToDate");
    expect(valid(fields, 0x7F, &checked) == -1 && checked == moment, "ValidDate");
    struct { int32_t flags; uint32_t am, pm; int32_t reserved[4]; } toggling = { 0x7F, 0, 0, { 0 } };
    expect(toggle(&moment, 2, 1, 0, &toggling) == 7 && toggle(&moment, 3, -1, 0, &toggling) == 1 && moment == (int64_t)seconds - 86400, "ToggleDate");
    int32_t used = 0;
    expect(readDate("January 31, 1992", 16, NULL, &used, fields) == 1 && used == 16 && fields[1] == 1992 && fields[2] == 1 && fields[3] == 31, "StringToDate");
    expect(readTime("5:30 pm!", 8, NULL, &used, fields) == 2 && used == 7 && fields[4] == 17 && fields[5] == 30, "StringToTime");
    expect((uint16_t)readDate("none", 4, NULL, &used, fields) == 0x8400, "a text without a date");
    expect(toUTC(seconds, &utc) == 0 && toLocal(utc, &local) == 0 && local == seconds && toUTC(seconds, NULL) == -50, "local time and UTC");
    struct __attribute__((packed)) { uint16_t high; uint32_t low; uint16_t fraction; } split = { 0, 0, 0 };
    double time = 0;
    expect(utcDate(0.5, &split) == 0 && split.high == 0 && split.low == 3061152000u && split.fraction == 0x8000 && utcTime(&split, &time) == 0 && time == 0.5, "Core Foundation's time");

    void (*c2p)(unsigned char *, const char *) = dlsym(core, "c2pstrcpy"), (*upper)(unsigned char *, unsigned char) = dlsym(core, "UpperString"), (*strip)(char *, int16_t, int16_t) = dlsym(core, "UppercaseStripDiacritics");
    void (*toString)(int32_t, unsigned char *) = dlsym(core, "NumToString"), (*toNumber)(const unsigned char *, int32_t *) = dlsym(core, "StringToNum");
    void (*words)(const char *, int16_t, int16_t, unsigned char, void *, int16_t *, int16_t) = dlsym(core, "FindWordBreaks");
    char *(*p2c)(unsigned char *) = dlsym(core, "p2cstr");
    unsigned char (*equal)(const unsigned char *, const unsigned char *, unsigned char, unsigned char) = dlsym(core, "EqualString");
    int16_t (*compare)(const char *, const char *, int16_t, int16_t, Handle) = dlsym(core, "CompareText"), (*same)(const char *, const char *, int16_t, int16_t, Handle) = dlsym(core, "IdenticalText");
    int32_t (*munger)(Handle, int32_t, const char *, int32_t, const char *, int32_t) = dlsym(core, "Munger");
    int16_t (*type)(const char *, int16_t, int16_t) = dlsym(core, "CharacterType"), (*script)(void) = dlsym(core, "FontScript"), (*change)(Handle, Handle, int16_t, int32_t, int16_t) = dlsym(core, "TransliterateText");
    typedef struct { int8_t script, variant; } Run;
    Run (*run)(const char *, int32_t, int32_t *) = dlsym(core, "FindScriptRun");
    int16_t (*setVariable)(int16_t, int16_t, int32_t) = dlsym(core, "SetScriptVariable");
    int32_t (*variable)(int16_t, int16_t) = dlsym(core, "GetScriptVariable");
    PtrToHandProc ptrToHand = (PtrToHandProc)dlsym(core, "PtrToHand");
    GetHandleSizeProc size = (GetHandleSizeProc)dlsym(core, "GetHandleSize");
    HandleProc dispose = (HandleProc)dlsym(core, "DisposeHandle");
    NewHandleProc newHandle = (NewHandleProc)dlsym(core, "NewHandle");
    found = c2p && upper && strip && toString && toNumber && words && p2c && equal && compare && same && munger && type && script && change && run && setVariable && variable;
    expect(found, "the functions for text are found");
    if (!found) return;

    unsigned char other[256];
    c2p(text, "Hello");
    c2p(other, "hELLO");
    expect(text[0] == 5 && equal(text, other, 0, 1) == 1 && equal(text, other, 1, 1) == 0, "EqualString");
    upper(text, 1);
    expect(memcmp(text, "\005HELLO", 6) == 0 && strcmp(p2c(text), "HELLO") == 0, "UpperString and p2cstr");
    char rose[] = "ros\216";
    expect(same(rose, "Rose", 4, 4, NULL) == 0 && compare(rose, "Rose", 4, 4, NULL) != 0 && compare("apple", "Banana", 5, 6, NULL) == -1, "CompareText");
    strip(rose, 4, 0);
    expect(memcmp(rose, "ROSE", 4) == 0, "UppercaseStripDiacritics");
    int32_t number = 0;
    toString(-1984, text);
    toNumber(text, &number);
    expect(memcmp(text, "\005-1984", 6) == 0 && number == -1984, "NumToString and StringToNum");
    int16_t offsets[6] = { 0 };
    words("one two", 7, 5, 1, NULL, offsets, 0);
    expect(offsets[0] == 4 && offsets[1] == 7, "FindWordBreaks");

    Handle handle = NULL, changed = newHandle(0);
    ptrToHand("one two", &handle, 7);
    expect(munger(handle, 0, "two", 3, "three", 5) == 9 && size(handle) == 9 && memcmp(*handle, "one three", 9) == 0, "Munger replaces");
    expect(munger(handle, 0, "three", 5, NULL, 0) == 4 && munger(handle, 0, "four", 4, NULL, 0) < 0 && munger(handle, 3, NULL, -1, "", 0) == 3 && size(handle) == 3, "Munger finds and deletes");
    expect(change(handle, changed, (int16_t)0x8000, -1, 0) == 0 && size(changed) == 3 && memcmp(*changed, "ONE", 3) == 0, "TransliterateText");
    dispose(handle);
    dispose(changed);
    // ReplaceText: every place the key is found gets the other handle's text, and the result is how many.
    int16_t (*replace)(Handle, Handle, const unsigned char *) = dlsym(core, "ReplaceText");
    expect(replace != NULL, "ReplaceText is found");
    if (replace) {
        Handle base = NULL, substitute = NULL;
        ptrToHand("Save ^0 before closing ^0?", &base, 26);
        ptrToHand("Notes", &substitute, 5);
        expect(replace(base, substitute, (const unsigned char *)"\002^0") == 2 && size(base) == 32
               && memcmp(*base, "Save Notes before closing Notes?", 32) == 0, "ReplaceText replaces every instance");
        expect(replace(base, substitute, (const unsigned char *)"\002^1") == 0 && size(base) == 32, "ReplaceText finds none");
        expect(replace(NULL, substitute, (const unsigned char *)"\002^0") == -109 && replace(base, NULL, (const unsigned char *)"\002^0") == -109,
               "ReplaceText without a handle");
        dispose(base);
        dispose(substitute);
    }
    // Navigation Services needs no loading.
    int16_t (*navLoad)(void) = dlsym(core, "NavLoad"), (*navUnload)(void) = dlsym(core, "NavUnload");
    unsigned char (*navCanRun)(void) = dlsym(core, "NavServicesCanRun");
    expect(navLoad && navUnload && navCanRun && navLoad() == 0 && navCanRun() == 1 && navUnload() == 0, "NavLoad, NavServicesCanRun and NavUnload");
    int32_t length = 0;
    Run roman = run("text", 4, &length);
    expect(length == 4 && roman.script == 0 && roman.variant == 0 && script() == 0 && type("A", 0, 0) == 0x4001, "one script, Roman");
    expect(setVariable(1, 28, 5) == -2 && setVariable(0, 28, 5) == 0 && variable(0, 28) == 5 && variable(1, 28) == 0, "SetScriptVariable");
}

// Searching, the Desktop Manager and who may do what with a file.
static void testSearching(void *core) {
    int16_t (*search)(void *) = dlsym(core, "PBCatSearchSync");
    int32_t (*makeRef)(const char *, void *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int16_t (*openIterator)(const void *, uint32_t, void **) = dlsym(core, "FSOpenIterator"), (*closeIterator)(void *) = dlsym(core, "FSCloseIterator");
    int16_t (*catalogSearch)(void *, const void *, uint32_t, uint32_t *, unsigned char *, uint32_t, void *, void *, void *, void *) = dlsym(core, "FSCatalogSearch");
    int16_t (*openDesktop)(void *) = dlsym(core, "PBDTGetPath"), (*setComment)(void *) = dlsym(core, "PBDTSetCommentSync"), (*getComment)(void *) = dlsym(core, "PBDTGetCommentSync");
    int16_t (*getIcon)(void *) = dlsym(core, "PBDTGetIconSync"), (*access)(void *) = dlsym(core, "PBHGetDirAccessSync"), (*account)(void *) = dlsym(core, "PBHMapIDSync");
    int32_t (*lockRange)(int16_t, uint16_t, int64_t, uint64_t, uint64_t *) = dlsym(core, "FSLockRange");
    int found = search && makeRef && openIterator && closeIterator && catalogSearch && openDesktop && setComment && getComment && getIcon && access && account && lockRange;
    expect(found, "the functions for searching are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", inner[64], file[64];
    if (mkdtemp(folder) == NULL) { expect(0, "a folder for searching"); return; }
    snprintf(inner, sizeof inner, "%s/Inner", folder);
    snprintf(file, sizeof file, "%s/Inner/Letter", folder);
    mkdir(inner, 0755);
    FILE *out = fopen(file, "w");
    if (out) { fputs("Hello", out); fclose(out); }
    chmod(file, 0640);

    // Files with 1 to 10 bytes and "ETTE" in their name, in the folder and those in it.
    unsigned char ref[80], refs[160], lower[144] = { 0 }, upper[144] = { 0 }, changed = 9;
    uint64_t size = 1;
    memcpy(lower + 104, &size, sizeof size);
    size = 10;
    memcpy(upper + 104, &size, sizeof size);
    const uint16_t name[4] = { 'E', 'T', 'T', 'E' };
    struct { int32_t time; uint32_t bits, length; const uint16_t *name; void *lower, *upper; } criteria = { 0, 0x21, 4, name, lower, upper };
    void *iterator = NULL;
    uint32_t count = 9;
    Spec spec;
    expect(makeRef(folder, ref, NULL) == 0 && openIterator(ref, 1, &iterator) == 0, "FSOpenIterator for what is in folders");
    expect(catalogSearch(iterator, &criteria, 2, &count, &changed, 0, NULL, refs, &spec, NULL) == -1417 && count == 1 && changed == 0 && memcmp(spec.name, "\006Letter", 7) == 0, "FSCatalogSearch");
    closeIterator(iterator);

    // Only what is wrong with a block: qemu can't list the volume's top folder.
    unsigned char block[144] = { 0 };
    void *pointer = &spec;
    int32_t number = 1;
    memcpy(block + 24, &pointer, 4);
    expect(search(block) == -50, "PBCatSearch for no items");
    memcpy(block + 28, &number, 4);
    block[22] = block[23] = 1;
    expect(search(block) == -35, "PBCatSearch in another volume");

    unsigned char comment[8] = { 0 };
    memset(block, 0, sizeof block);
    expect(openDesktop(block) == 0, "PBDTGetPath");
    pointer = spec.name;
    memcpy(block + 18, &pointer, 4);
    memcpy(block + 48, &spec.folder, 4);
    pointer = "Dear";
    memcpy(block + 32, &pointer, 4);
    number = 4;
    memcpy(block + 36, &number, 4);
    expect(setComment(block) == 0, "PBDTSetComment");
    pointer = comment;
    memcpy(block + 32, &pointer, 4);
    expect(getComment(block) == 0 && strcmp((char *)comment, "Dear") == 0 && getIcon(block) == -5012, "PBDTGetComment");

    memset(block, 0, sizeof block);
    pointer = spec.name;
    memcpy(block + 18, &pointer, 4);
    memcpy(block + 48, &spec.folder, 4);
    uint32_t rights = 0;
    expect(access(block) == 0, "PBHGetDirAccess");
    memcpy(&rights, block + 44, 4);
    expect((rights & 0xFFFFFF) == 0x206, "the rights of a file");
    memset(block, 0, sizeof block);
    int16_t kind = 1;
    unsigned char user[32] = { 0 };
    pointer = user;
    memcpy(block + 26, &kind, 2);
    memcpy(block + 28, &pointer, 4);
    expect(account(block) == 0 && memcmp(user, "\004root", 5) == 0, "PBHMapID");
    uint64_t start = 0;
    expect(lockRange(1234, 1, 0, 1, &start) == -51, "FSLockRange");

    remove(file);
    rmdir(inner);
    rmdir(folder);
}

// Cooperative threads, tasks and timers.
static int32_t (*yieldThread)(void);
static int32_t (*primeTask)(void *, int32_t);
static volatile int threadSteps[4], stepCount, timerCalls;

static void *cooperative(void *step) {
    threadSteps[stepCount++] = (int)(intptr_t)step;
    yieldThread();
    threadSteps[stepCount++] = (int)(intptr_t)step + 1;
    return step;
}
static int32_t addOne(void *parameter) { return (int32_t)(intptr_t)parameter + 1; }
static void timerFired(void *task) {
    if (++timerCalls < 3) primeTask(task, 5);
}

static void testTasks(void *core) {
    int16_t (*newThread)(uint32_t, void *(*)(void *), void *, int32_t, uint32_t, void **, uint32_t *) = dlsym(core, "NewThread");
    int16_t (*currentThread)(uint32_t *) = dlsym(core, "GetCurrentThread"), (*threadState)(uint32_t, uint16_t *) = dlsym(core, "GetThreadState");
    int16_t (*makePool)(uint32_t, int16_t, int32_t) = dlsym(core, "CreateThreadPool"), (*freeThreads)(uint32_t, int16_t *) = dlsym(core, "GetFreeThreadCount");
    int16_t (*disposeThread)(uint32_t, void *, unsigned char) = dlsym(core, "DisposeThread"), (*stackSpace)(uint32_t, uint32_t *) = dlsym(core, "ThreadCurrentStackSpace");
    int32_t (*makeQueue)(void **) = dlsym(core, "MPCreateQueue"), (*waitQueue)(void *, void **, void **, void **, int32_t) = dlsym(core, "MPWaitOnQueue"), (*deleteQueue)(void *) = dlsym(core, "MPDeleteQueue");
    int32_t (*makeTask)(int32_t (*)(void *), void *, uint32_t, void *, void *, void *, uint32_t, void **) = dlsym(core, "MPCreateTask");
    int32_t (*makeTimer)(void **) = dlsym(core, "MPCreateTimer"), (*setNotify)(void *, void *, void *, void *, void *) = dlsym(core, "MPSetTimerNotify"), (*arm)(void *, void *, uint32_t) = dlsym(core, "MPArmTimer");
    void *(*allocate)(uint32_t, uint8_t, uint32_t) = dlsym(core, "MPAllocateAligned");
    void (*freeBlock)(void *) = dlsym(core, "MPFree");
    uint32_t (*processors)(void) = dlsym(core, "MPProcessors"), (*blockSize)(void *) = dlsym(core, "MPGetAllocatedBlockSize");
    int16_t (*installTask)(void *) = dlsym(core, "InstallXTimeTask"), (*removeTask)(void *) = dlsym(core, "RemoveTimeTask");
    int16_t (*yield)(void) = dlsym(core, "YieldToAnyThread"), (*prime)(void *, int32_t) = dlsym(core, "PrimeTimeTask");
    int found = newThread && currentThread && threadState && makePool && freeThreads && disposeThread && stackSpace && makeQueue && waitQueue && deleteQueue && makeTask && makeTimer && setNotify && arm
        && allocate && freeBlock && processors && blockSize && installTask && removeTask && yield && prime;
    expect(found, "the functions for threads and tasks are found");
    if (!found) return;
    yieldThread = (int32_t (*)(void))yield;
    primeTask = (int32_t (*)(void *, int32_t))prime;

    uint32_t mine = 0, thread = 0, stack = 0;
    uint16_t state = 9;
    void *result = NULL;
    expect(currentThread(&mine) == 0 && mine > 2 && threadState(mine, &state) == 0 && state == 2, "GetCurrentThread");
    expect(newThread(1, cooperative, (void *)10, 0, 0, &result, &thread) == 0 && newThread(1, cooperative, (void *)20, 0, 0, NULL, NULL) == 0 && stepCount == 0, "NewThread");
    expect(yield() == 0 && stepCount == 2 && threadSteps[0] == 10 && threadSteps[1] == 20 && result == NULL, "YieldToAnyThread");
    yield();
    yield();
    expect(stepCount == 4 && result == (void *)10 && threadState(thread, &state) == -618, "threads that end");
    expect(newThread(1, cooperative, NULL, 0, 1, NULL, &thread) == 0 && disposeThread(thread, NULL, 0) == 0 && disposeThread(thread, NULL, 0) == -618 && disposeThread(mine, NULL, 0) == -619, "DisposeThread");
    expect(newThread(2, cooperative, NULL, 0, 0, NULL, &thread) == -50 && thread == 0, "a preemptive thread");
    int16_t count = -1;
    expect(makePool(1, 3, 0) == 0 && freeThreads(1, &count) == 0 && count == 3, "CreateThreadPool");
    int16_t stackStatus = stackSpace(mine, &stack);
    if (stackStatus != 0 || stack <= 4096) printf("ThreadCurrentStackSpace: %d, %u bytes\n", stackStatus, stack);
    expect(stackStatus == 0 && stack > 4096, "ThreadCurrentStackSpace");

    void *queue = NULL, *task = NULL, *timer = NULL, *words[3] = { NULL };
    expect(processors() > 0 && makeQueue(&queue) == 0 && waitQueue(queue, NULL, NULL, NULL, 0) == -29296, "MPCreateQueue");
    expect(makeTask(addOne, (void *)20, 0, queue, (void *)1, (void *)2, 0, &task) == 0 && task != NULL, "MPCreateTask");
    expect(waitQueue(queue, &words[0], &words[1], &words[2], 20000) == 0 && words[0] == (void *)1 && words[1] == (void *)2 && words[2] == (void *)21, "MPWaitOnQueue");
    int32_t duration = 5;
    expect(makeTimer(&timer) == 0 && setNotify(timer, queue, (void *)7, NULL, NULL) == 0 && arm(timer, &duration, 4) == 0, "MPArmTimer");
    expect(waitQueue(queue, &words[0], NULL, NULL, 20000) == 0 && words[0] == (void *)7, "a timer's message");
    expect(deleteQueue(queue) == 0 && deleteQueue(queue) == -29299, "MPDeleteQueue");
    unsigned char *block = allocate(100, 5, 1);
    expect(block != NULL && ((uintptr_t)block & 31) == 0 && block[99] == 0 && blockSize(block) >= 100, "MPAllocateAligned");
    freeBlock(block);

    // A TMTask: the next, its kind, the function and the count, in 22 packed bytes.
    static unsigned char record[24] __attribute__((aligned(4)));
    void (*function)(void *) = timerFired;
    memcpy(record + 6, &function, 4);
    expect(installTask(record) == 0 && prime(record, 5) == 0, "PrimeTimeTask");
    for (int wait = 0; wait < 2000 && timerCalls < 3; wait++) usleep(10000);
    expect(timerCalls == 3, "a task that primes itself");
    int32_t left = 0;
    prime(record, 60000);
    removeTask(record);
    memcpy(&left, record + 10, 4);
    expect(left < -30000000 && left >= -60000000, "RemoveTimeTask");
}

// Components, trees and the debugger's calls.
static int32_t (*callWithStorage)(void **, void *, const void *);
static const void *addFunction;
static int16_t lastWhat;

static int32_t addThree(void **storage, int32_t first, int16_t second, uint8_t third) { return first * 100 + second * 10 + third + (storage ? 1000 : 0); }
static int32_t component(void *parameters, void **storage) {
    memcpy(&lastWhat, (char *)parameters + 2, 2);
    switch (lastWhat) {
        case -1: case -2: return 0;
        case -4: return 7;
        case -3: {
            int16_t asked = 0;
            memcpy(&asked, (char *)parameters + 4, 2);
            return asked == 5;
        }
        case 5: return callWithStorage(storage, parameters, addFunction);
        default: return (int32_t)0x80008002;
    }
}

static int32_t compareNumbers(void *tree, const void *a, const void *b, uint16_t kind) { return *(const int32_t *)a - *(const int32_t *)b; }
static uint32_t numberSize(void *tree, const void *item) { return 4; }
static int16_t walkNumbers(void *tree, const void *item, uint16_t stage, uint16_t kind, uint32_t level, int32_t balance, void *context) {
    if (stage == 1) *(int32_t *)context = *(int32_t *)context * 10 + *(const int32_t *)item;
    return 0;
}

static void testComponents(void *core) {
    void *(*registerComponent)(void *, const void *, int16_t, void *, void *, void *) = dlsym(core, "RegisterComponent"), *(*open)(void *) = dlsym(core, "OpenComponent");
    const void *(*newFunction)(const void *, uint32_t) = dlsym(core, "NewComponentFunctionUPP");
    int32_t (*dispatch)(void *) = dlsym(core, "CallComponentDispatch"), (*canDo)(void *, int16_t) = dlsym(core, "CallComponentCanDo"), (*version)(void *) = dlsym(core, "GetComponentVersion");
    int32_t (*count)(void *) = dlsym(core, "CountComponents");
    int16_t (*close)(void *) = dlsym(core, "CloseComponent"), (*unregister)(void *) = dlsym(core, "UnregisterComponent");
    callWithStorage = dlsym(core, "CallComponentFunctionWithStorage");
    int found = registerComponent && open && newFunction && dispatch && canDo && version && count && close && unregister && callWithStorage;
    expect(found, "the Component Manager's functions are found");
    if (!found) return;
    uint32_t description[5] = { 0x74737463, 1, 2, 0, 0 };
    void *made = registerComponent(description, component, 0, NULL, NULL, NULL), *instance = open(made);
    expect(made && instance && count(description) == 1 && lastWhat == -1, "RegisterComponent");
    expect(version(instance) == 7 && canDo(instance, 5) == 1 && canDo(instance, 6) == 0, "CallComponentCanDo");
    // A long, a short and a byte, after the storage: the last comes first, and the instance after them.
    addFunction = newFunction(addThree, 0x1BF0);
    struct __attribute__((packed)) {
        uint8_t flags, size;
        int16_t what;
        uint8_t third, unused;
        int16_t second;
        int32_t first;
        void *instance;
    } call = { 0, 8, 5, 4, 0, -3, 2, instance };
    expect(dispatch(&call) == 174, "CallComponentDispatch");
    expect(unregister(made) == -3001 && close(instance) == 0 && lastWhat == -2 && unregister(made) == 0 && count(description) == 0, "CloseComponent");

    int16_t (*init)(uint32_t, void *, void *, void *, void *, void **) = dlsym(core, "AVLInit"), (*insert)(void *, const void *) = dlsym(core, "AVLInsert"), (*dispose)(void **, uint16_t) = dlsym(core, "AVLDispose");
    int16_t (*walk)(void *, void *, uint16_t, void *) = dlsym(core, "AVLWalk"), (*item)(void *, uint32_t, void *, uint32_t *) = dlsym(core, "AVLGetIndItem");
    int16_t (*removeItem)(void *, const void *, void *, uint32_t *) = dlsym(core, "AVLRemove");
    if (!init || !insert || !dispose || !walk || !item || !removeItem) {
        expect(0, "the functions for trees are found");
        return;
    }
    void *tree = NULL;
    expect(init(0, compareNumbers, numberSize, NULL, NULL, &tree) == 0 && tree, "AVLInit");
    for (int32_t number = 5; number > 0; number--) insert(tree, &number);
    int32_t number = 3, all = 0;
    uint32_t size = 0;
    expect(insert(tree, &number) == -960 && removeItem(tree, &number, NULL, &size) == 0 && size == 4 && removeItem(tree, &number, NULL, NULL) == -962, "AVLRemove");
    expect(walk(tree, walkNumbers, 0, &all) == 0 && all == 1245 && item(tree, 3, &number, NULL) == 0 && number == 4, "AVLWalk");
    expect(dispose(&tree, 0) == 0 && tree == NULL && insert(tree, &number) == -961, "AVLDispose");
}

static volatile int interrupts;
static void interrupted(int signal) { interrupts++; }

static void testDebugger(void *core) {
    void (*debugStr)(const unsigned char *) = dlsym(core, "DebugStr"), (*debugger)(void) = dlsym(core, "Debugger");
    const char *(*statusName)(int32_t) = dlsym(core, "GetMacOSStatusErrorString");
    expect(debugStr && debugger && statusName, "the debugger's calls are found");
    if (!debugStr || !debugger || !statusName) return;
    signal(SIGINT, interrupted);
    unsetenv("USERBREAK");
    debugger();
    expect(interrupts == 0, "Debugger only writes a line");
    setenv("USERBREAK", "1", 1);
    debugStr((const unsigned char *)"\024DebugStr was called.");
    expect(interrupts == 1, "DebugStr with USERBREAK");
    unsetenv("USERBREAK");
    signal(SIGINT, SIG_DFL);
    expect(strstr(statusName(-43), "fnfErr") != NULL, "GetMacOSStatusErrorString");
}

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

// Copies, moves and replacements of whole items, and notifications.
static uint32_t copyStages;
static int32_t copyError = 1;
static char copiedPath[128];
static long copiedBytes;
static int copyInfo, copyInfoUses, notified;
static const void *(*valueOf)(const void *, const void *);
static unsigned char (*numberOf)(const void *, long, void *);
static const void *const *bytesDoneKey;

static const void *retainInfo(const void *info) { copyInfoUses++; return info; }
static void releaseInfo(const void *info) { (void)info; copyInfoUses--; }

static void copyStatus(const void *operation, const char *item, uint32_t stage, int32_t error, const void *status, void *info) {
    if (!operation || !status || info != &copyInfo) return;
    copyStages |= 1u << stage;
    if (stage != 3) return;
    copyError = error;
    snprintf(copiedPath, sizeof copiedPath, "%s", item ? item : "");
    const void *number = valueOf(status, *bytesDoneKey);
    int64_t bytes = -1;
    if (number) numberOf(number, 4, &bytes);
    copiedBytes = bytes;
}

static void folderChanged(uint32_t message, uint32_t flags, void *context, void *subscription) {
    if (message == 1 && flags == 0 && context == &notified && subscription) notified++;
}

static void writeText(const char *path, const char *text) {
    FILE *file = fopen(path, "w");
    if (file == NULL) return;
    fputs(text, file);
    fclose(file);
}

static int hasText(const char *path, const char *text) {
    char found[32] = "";
    FILE *file = fopen(path, "r");
    if (file == NULL) return 0;
    size_t count = fread(found, 1, sizeof found - 1, file);
    fclose(file);
    return count == strlen(text) && memcmp(found, text, count) == 0;
}

static void testCopies(void *core) {
    int32_t (*makeRef)(const char *, void *, unsigned char *) = dlsym(core, "FSPathMakeRef"), (*refPath)(const void *, char *, uint32_t) = dlsym(core, "FSRefMakePath");
    int32_t (*copy)(const void *, const void *, const void *, void *, uint32_t) = dlsym(core, "FSCopyObjectSync");
    int32_t (*move)(const void *, const void *, const void *, void *, uint32_t) = dlsym(core, "FSMoveObjectSync");
    int32_t (*pathCopy)(const char *, const char *, const void *, char **, uint32_t) = dlsym(core, "FSPathCopyObjectSync");
    int32_t (*replace)(const char *, const char *, const void *, const void *, const char *, uint32_t) = dlsym(core, "FSPathReplaceObject");
    const void *(*create)(const void *) = dlsym(core, "FSFileOperationCreate");
    uint32_t (*typeID)(void) = dlsym(core, "FSFileOperationGetTypeID");
    int32_t (*schedule)(const void *, const void *, const void *) = dlsym(core, "FSFileOperationScheduleWithRunLoop");
    int32_t (*start)(const void *, const char *, const char *, const void *, uint32_t, const void *, double, const void *) = dlsym(core, "FSPathCopyObjectAsync");
    int32_t (*status)(const void *, char **, uint32_t *, int32_t *, const void **, void **) = dlsym(core, "FSPathFileOperationCopyStatus");
    int32_t (*subscribe)(const char *, const void *, void *, uint32_t, void **) = dlsym(core, "FNSubscribeByPath");
    int32_t (*unsubscribe)(void *) = dlsym(core, "FNUnsubscribe"), (*notify)(const void *, uint32_t, uint32_t) = dlsym(core, "FNNotify");
    const void *(*makeString)(const void *, const char *, uint32_t) = dlsym(core, "CFStringCreateWithCString"), *(*mainLoop)(void) = dlsym(core, "CFRunLoopGetMain");
    int32_t (*run)(const void *, double, unsigned char) = dlsym(core, "CFRunLoopRunInMode");
    uint32_t (*typeOf)(const void *) = dlsym(core, "CFGetTypeID");
    void (*release)(const void *) = dlsym(core, "CFRelease");
    const void *const *defaultMode = dlsym(core, "kCFRunLoopDefaultMode");
    valueOf = dlsym(core, "CFDictionaryGetValue");
    numberOf = dlsym(core, "CFNumberGetValue");
    bytesDoneKey = dlsym(core, "kFSOperationBytesCompleteKey");
    int found = makeRef && refPath && copy && move && pathCopy && replace && create && typeID && schedule && start && status && subscribe && unsubscribe && notify
        && makeString && mainLoop && run && typeOf && release && defaultMode && valueOf && numberOf && bytesDoneKey;
    expect(found, "the functions for copies are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", first[64], there[64], second[64], path[128] = "";
    expect(mkdtemp(folder) != NULL, "the folder for copies is made");
    snprintf(first, sizeof first, "%s/first", folder);
    snprintf(there, sizeof there, "%s/There", folder);
    snprintf(second, sizeof second, "%s/There/second", folder);
    mkdir(there, 0755);
    writeText(first, "words");
    const void *name = makeString(NULL, "second", 0x0600);
    _Alignas(8) unsigned char item[80], place[80], made[80];
    unsigned char isFolder = 0;
    expect(makeRef(first, item, NULL) == 0 && makeRef(there, place, &isFolder) == 0 && isFolder, "the FSRefs for copies");
    expect(copy(item, place, name, made, 0) == 0 && refPath(made, path, sizeof path) == 0 && strcmp(path, second) == 0 && hasText(second, "words"), "FSCopyObjectSync");
    expect(copy(item, place, name, made, 0) == -48 && copy(item, place, name, NULL, 1) == 0, "a copy over another item");
    char *newPath = NULL;
    expect(pathCopy(there, folder, name, &newPath, 0) == 0 && newPath && strlen(newPath) == strlen(folder) + 7, "FSPathCopyObjectSync copies a folder");
    free(newPath);
    snprintf(path, sizeof path, "%s/second/second", folder);
    expect(hasText(path, "words") && unlink(path) == 0, "what was in the folder");
    snprintf(path, sizeof path, "%s/second", folder);
    expect(rmdir(path) == 0, "nothing else was in it");
    expect(move(item, place, NULL, made, 0) == 0 && refPath(item, path, sizeof path) == 0 && strstr(path, "/There/first") && access(first, F_OK) != 0, "FSMoveObjectSync");
    writeText(first, "new");
    expect(replace(second, first, NULL, NULL, NULL, 0) == 0 && hasText(second, "new") && access(first, F_OK) != 0, "FSPathReplaceObject");

    const void *operation = create(NULL);
    expect(operation && typeOf(operation) == typeID(), "FSFileOperationCreate");
    if (operation) {
        struct { long version; void *info; const void *(*retain)(const void *); void (*release)(const void *); const void *(*describe)(const void *); } context
            = { 0, &copyInfo, retainInfo, releaseInfo, NULL };
        const void *other = makeString(NULL, "third", 0x0600);
        expect(start(operation, second, folder, other, 0, copyStatus, 0, &context) == -50, "an operation that isn't scheduled");
        expect(schedule(operation, mainLoop(), *defaultMode) == 0 && start(operation, second, folder, other, 0, copyStatus, 0, &context) == 0, "FSPathCopyObjectAsync");
        for (int turn = 0; turn < 200 && !(copyStages & 8); turn++) run(*defaultMode, 0.05, 1);
        snprintf(path, sizeof path, "%s/third", folder);
        expect(copyStages == 0xE && copyError == 0 && copiedBytes == 3 && strcmp(copiedPath, path) == 0 && hasText(path, "new"), "an operation's callbacks");
        uint32_t stage = 0;
        int32_t error = 1;
        const void *numbers = NULL;
        void *info = NULL;
        char *last = NULL;
        expect(status(operation, &last, &stage, &error, &numbers, &info) == 0 && stage == 3 && error == 0 && numbers && info == &copyInfo && last && strcmp(last, path) == 0,
               "FSPathFileOperationCopyStatus");
        free(last);
        if (numbers) release(numbers);
        expect(copyInfoUses == 1, "an operation keeps the program's pointer");
        release(operation);
        expect(copyInfoUses == 0, "an operation's end releases the program's pointer");
        release(other);
        unlink(path);
    }

    void *subscription = NULL;
    expect(subscribe(there, folderChanged, &notified, 0, &subscription) == 0 && subscription, "FNSubscribeByPath");
    expect(notify(place, 1, 0) == 0 && notify(place, 2, 0) == -50 && notified == 0, "FNNotify");
    for (int turn = 0; turn < 40 && !notified; turn++) run(*defaultMode, 0.05, 1);
    expect(notified == 1 && unsubscribe(subscription) == 0 && unsubscribe(subscription) == -50, "a notification of a folder");

    unlink(second);
    snprintf(path, sizeof path, "%s/There/first", folder);
    unlink(path);
    rmdir(there);
    expect(rmdir(folder) == 0, "copies leave nothing else behind");
    release(name);
}

// Text encodings, Unicode, keys and locales.
static unsigned char listItem(uint32_t index, void *list, void *context, const void **string, uint16_t *options) {
    (void)context, (void)options;
    if (index > 2) return 0;
    *string = ((const void **)list)[index];
    return 1;
}

static unsigned long widen(const char *text, uint16_t *characters) {
    unsigned long count = strlen(text);
    for (unsigned long index = 0; index < count; index++) characters[index] = (unsigned char)text[index];
    return count;
}

static void testEncodings(void *core) {
    uint32_t (*make)(uint32_t, uint32_t, uint32_t) = dlsym(core, "CreateTextEncoding"), (*base)(uint32_t) = dlsym(core, "GetTextEncodingBase");
    int32_t (*count)(unsigned long *) = dlsym(core, "TECCountAvailableTextEncodings"), (*internetName)(uint32_t, unsigned char *) = dlsym(core, "TECGetTextEncodingInternetName");
    int32_t (*fromName)(uint32_t *, const unsigned char *) = dlsym(core, "TECGetTextEncodingFromInternetName");
    int32_t (*nameAndMIB)(uint32_t, uint32_t, const void **, int32_t *) = dlsym(core, "TECCopyTextEncodingInternetNameAndMIB");
    int32_t (*fromNameOrMIB)(uint32_t *, uint32_t, const void *, int32_t) = dlsym(core, "TECGetTextEncodingFromInternetNameOrMIB");
    int32_t (*script)(uint32_t, int16_t *, int16_t *, unsigned char *) = dlsym(core, "RevertTextEncodingToScriptInfo");
    int32_t (*info)(Handle *) = dlsym(core, "TECGetInfo");
    int32_t (*toUnicodeInfo)(uint32_t, void **) = dlsym(core, "CreateTextToUnicodeInfoByEncoding"), (*toTextInfo)(uint32_t, void **) = dlsym(core, "CreateUnicodeToTextInfoByEncoding");
    int32_t (*toUnicode)(void *, unsigned long, const void *, uint32_t, unsigned long, unsigned long *, unsigned long *, unsigned long *, unsigned long, unsigned long *, unsigned long *,
                         uint16_t *) = dlsym(core, "ConvertFromTextToUnicode");
    int32_t (*toText)(void *, unsigned long, const uint16_t *, uint32_t, unsigned long, unsigned long *, unsigned long *, unsigned long *, unsigned long, unsigned long *, unsigned long *,
                      void *) = dlsym(core, "ConvertFromUnicodeToText");
    int32_t (*runInfo)(unsigned long, const uint32_t *, void **) = dlsym(core, "CreateUnicodeToTextRunInfoByEncoding");
    int32_t (*toRuns)(void *, unsigned long, const uint16_t *, uint32_t, unsigned long, unsigned long *, unsigned long *, unsigned long *, unsigned long, unsigned long *, unsigned long *,
                      void *, unsigned long, unsigned long *, void *) = dlsym(core, "ConvertFromUnicodeToTextRun");
    int32_t (*disposeToUnicode)(void **) = dlsym(core, "DisposeTextToUnicodeInfo"), (*disposeToText)(void **) = dlsym(core, "DisposeUnicodeToTextInfo");
    int32_t (*disposeRuns)(void **) = dlsym(core, "DisposeUnicodeToTextRunInfo");
    int32_t (*converter)(void **, uint32_t, uint32_t) = dlsym(core, "TECCreateConverter"), (*disposeConverter)(void *) = dlsym(core, "TECDisposeConverter");
    int32_t (*convert)(void *, const void *, unsigned long, unsigned long *, void *, unsigned long, unsigned long *) = dlsym(core, "TECConvertText");
    void (*release)(const void *) = dlsym(core, "CFRelease");
    unsigned char (*stringBytes)(const void *, char *, long, uint32_t) = dlsym(core, "CFStringGetCString");
    int found = make && base && count && internetName && fromName && nameAndMIB && fromNameOrMIB && script && info && toUnicodeInfo && toTextInfo && toUnicode && toText && runInfo
        && toRuns && disposeToUnicode && disposeToText && disposeRuns && converter && disposeConverter && convert && release && stringBytes;
    expect(found, "the functions for text encodings are found");
    if (!found) return;

    uint32_t utf8 = make(0x100, 0, 2), utf16 = make(0x100, 0, 0), encoding = 0;
    unsigned long available = 0;
    expect(utf8 == 0x08000100 && base(utf8) == 0x100, "CreateTextEncoding");
    expect(count(&available) == 0 && available > 30, "TECCountAvailableTextEncodings");
    printf("text encodings with a converter: %lu\n", available);
    unsigned char name[256] = "";
    expect(internetName(0xA01, name) == 0 && memcmp(name, "\011Shift_JIS", 10) == 0, "TECGetTextEncodingInternetName");
    expect(fromName(&encoding, (const unsigned char *)"\005utf-8") == 0 && base(encoding) >> 8 == 1, "TECGetTextEncodingFromInternetName");
    const void *copied = NULL;
    int32_t number = 0;
    char text[64] = "";
    expect(nameAndMIB(0x201, 0, &copied, &number) == 0 && copied && number == 4 && stringBytes(copied, text, sizeof text, 0x0600) && strcasecmp(text, "iso-8859-1") == 0,
           "TECCopyTextEncodingInternetNameAndMIB");
    if (copied) {
        expect(fromNameOrMIB(&encoding, 0, copied, 0) == 0 && encoding == 0x500, "TECGetTextEncodingFromInternetNameOrMIB with a name");
        release(copied);
    }
    expect(fromNameOrMIB(&encoding, 0, NULL, 4) == 0 && encoding == 0x500, "TECGetTextEncodingFromInternetNameOrMIB with a number");
    int16_t scriptCode = -9, language = -9;
    expect(script(1, &scriptCode, &language, NULL) == 0 && scriptCode == 1 && language == 11, "RevertTextEncodingToScriptInfo");
    Handle about = NULL;
    expect(info(&about) == 0 && about && *(uint16_t *)*about == 2, "TECGetInfo");

    void *reader = NULL, *writer = NULL, *runs = NULL;
    uint16_t characters[16];
    unsigned long read = 0, written = 0;
    expect(toUnicodeInfo(0, &reader) == 0 && toTextInfo(0, &writer) == 0, "converters for Mac Roman");
    expect(toUnicode(reader, 3, "a\x8E.", 0, 0, NULL, NULL, NULL, sizeof characters, &read, &written, characters) == 0 && read == 3 && written == 6 && characters[1] == 0xE9,
           "ConvertFromTextToUnicode");
    expect(toText(writer, 6, characters, 0, 0, NULL, NULL, NULL, sizeof text, &read, &written, text) == 0 && read == 6 && written == 3 && memcmp(text, "a\x8E.", 3) == 0,
           "ConvertFromUnicodeToText");
    characters[0] = 0x4E2D;
    expect(toText(writer, 2, characters, 0, 0, NULL, NULL, NULL, sizeof text, &read, &written, text) == -8754, "a character that Mac Roman hasn't got");
    const uint32_t both[2] = { 0, 0x08000100 };
    struct { uint32_t offset, encoding; } places[4] = { { 9, 9 } };
    unsigned long placeCount = 0;
    characters[0] = 'a', characters[1] = 0x4E2D;
    expect(runInfo(2, both, &runs) == 0 && toRuns(runs, 4, characters, 0x80, 0, NULL, NULL, NULL, sizeof text, &read, &written, text, 4, &placeCount, places) == 0
           && written == 4 && placeCount == 2 && places[0].offset == 0 && base(places[0].encoding) == 0 && places[1].offset == 1 && base(places[1].encoding) >> 8 == 1,
           "ConvertFromUnicodeToTextRun");
    expect(disposeToUnicode(&reader) == 0 && disposeToText(&writer) == 0 && disposeRuns(&runs) == 0 && !reader && !writer && !runs, "the converters are disposed of");

    void *stream = NULL;
    expect(converter(&stream, utf8, utf16) == 0 && convert(stream, "\xC3\xA9" "b", 3, &read, characters, sizeof characters, &written) == 0 && read == 3 && written == 4
           && characters[0] == 0xE9 && characters[1] == 'b', "TECConvertText to UTF-16");
    if (stream) disposeConverter(stream);
    expect(converter(&stream, utf16, 0) == 0 && convert(stream, characters, 4, &read, text, sizeof text, &written) == 0 && written == 2 && memcmp(text, "\x8E" "b", 2) == 0,
           "TECConvertText from UTF-16");
    if (stream) disposeConverter(stream);
    // Whether Core Foundation has this one depends on how it was built.
    int32_t japanese = converter(&stream, utf8, 0xA01);
    if (japanese == 0) {
        expect(convert(stream, "\xE3\x81\x82", 3, &read, text, sizeof text, &written) == 0 && written == 2 && memcmp(text, "\x82\xA0", 2) == 0, "TECConvertText to Shift JIS");
        disposeConverter(stream);
    } else expect(japanese == -8738, "an encoding with no converter");
    expect(converter(&stream, 0x777, utf16) == -8738, "a number that is no encoding");
}

static void testUnicode(void *core) {
    int32_t (*compare)(uint32_t, const uint16_t *, unsigned long, const uint16_t *, unsigned long, unsigned char *, int32_t *) = dlsym(core, "UCCompareTextDefault");
    int32_t (*compareNames)(uint32_t, const uint16_t *, unsigned long, const uint16_t *, unsigned long, unsigned char *, int32_t *) = dlsym(core, "UCCompareTextNoLocale");
    int32_t (*createLocator)(void *, uint32_t, uint32_t, void **) = dlsym(core, "UCCreateTextBreakLocator"), (*disposeLocator)(void **) = dlsym(core, "UCDisposeTextBreakLocator");
    int32_t (*find)(void *, uint32_t, uint32_t, const uint16_t *, unsigned long, unsigned long, unsigned long *) = dlsym(core, "UCFindTextBreak");
    int32_t (*createSelector)(void *, uint32_t, uint32_t, void **) = dlsym(core, "UCTypeSelectCreateSelector"), (*releaseSelector)(void **) = dlsym(core, "UCTypeSelectReleaseSelector");
    int32_t (*addKey)(void *, const void *, double, unsigned char *) = dlsym(core, "UCTypeSelectAddKeyToSelector");
    int32_t (*findItem)(void *, uint32_t, void *, void *, void *, uint32_t *) = dlsym(core, "UCTypeSelectFindItem");
    int32_t (*translate)(const void *, uint16_t, uint16_t, uint32_t, uint32_t, uint32_t, uint32_t *, unsigned long, unsigned long *, uint16_t *) = dlsym(core, "UCKeyTranslate");
    int32_t (*locale)(const char *, void **) = dlsym(core, "LocaleRefFromLocaleString"), (*part)(void *, uint32_t, unsigned long, char *) = dlsym(core, "LocaleRefGetPartString");
    int32_t (*codes)(const char *, int16_t *, int16_t *) = dlsym(core, "LocaleStringToLangAndRegionCodes"), (*fromCodes)(int16_t, int16_t, void **) = dlsym(core, "LocaleRefFromLangOrRegionCode");
    int32_t (*localeCount)(uint32_t, unsigned long *) = dlsym(core, "LocaleOperationCountLocales");
    const void *(*makeString)(const void *, const char *, uint32_t) = dlsym(core, "CFStringCreateWithCString");
    void (*release)(const void *) = dlsym(core, "CFRelease");
    int found = compare && compareNames && createLocator && disposeLocator && find && createSelector && releaseSelector && addKey && findItem && translate && locale && part && codes
        && fromCodes && localeCount && makeString && release;
    expect(found, "the functions for Unicode text are found");
    if (!found) return;

    uint16_t a[32], b[32];
    unsigned char equal = 9;
    int32_t order = 9;
    unsigned long length = widen("a", a), place = 99;
    expect(compare(0, a, length, b, widen("b", b), &equal, &order) == 0 && order == -2 && !equal, "UCCompareTextDefault");
    expect(compare(10, a, length, b, widen("A", b), &equal, &order) == 0 && equal, "UCCompareTextDefault without case");
    expect(compareNames(0x01000000, a, length, b, widen("A", b), &equal, &order) == 0 && equal && order == 1, "UCCompareTextNoLocale");

    void *locator = NULL;
    length = widen("One two.\nThree", a);
    expect(createLocator(NULL, 0, 16 | 64 | 256, &locator) == 0 && locator, "UCCreateTextBreakLocator");
    expect(find(locator, 16, 1, a, length, 0, &place) == 0 && place == 3, "UCFindTextBreak finds a word");
    expect(find(locator, 64, 1, a, length, 0, &place) == 0 && place == 4, "UCFindTextBreak finds the end of a line");
    expect(find(locator, 256, 1, a, length, 2, &place) == 0 && place == 9, "UCFindTextBreak finds a paragraph");
    expect(disposeLocator(&locator) == 0 && !locator, "UCDisposeTextBreakLocator");

    void *selector = NULL;
    unsigned char updated = 0;
    uint32_t item = 99;
    const void *list[3] = { makeString(NULL, "apple", 0x0600), makeString(NULL, "banana", 0x0600), makeString(NULL, "cherry", 0x0600) }, *key = makeString(NULL, "c", 0x0600);
    expect(createSelector(NULL, 0, 0, &selector) == 0 && addKey(selector, key, 10, &updated) == 0 && updated, "UCTypeSelectAddKeyToSelector");
    expect(findItem(selector, 3, list, NULL, (void *)listItem, &item) == 0 && item == 2, "UCTypeSelectFindItem");
    expect(releaseSelector(&selector) == 0 && !selector, "UCTypeSelectReleaseSelector");
    for (int index = 0; index < 3; index++) release(list[index]);
    release(key);

    // A layout made for this, with one key: "a", or "A" with Shift.
    static const struct {
        uint16_t format, version;
        uint32_t features, keyboards, first, last, modifiers, characters, states, terminators, sequences; // 12: first
        uint16_t modifierFormat, defaultTable;                                                             // 40
        uint32_t combinations;
        uint8_t tables[4];
        uint16_t characterFormat, keys;                                                                    // 52
        uint32_t tableCount, tableOffsets[2];
        uint16_t plain, shifted;                                                                           // 68, 70
    } layout = { 0x1002, 0x100, 0, 1, 0, 0xFFFFFFFF, 40, 52, 0, 0, 0, 0x3001, 0, 3, { 0, 0, 1, 0 }, 0x4001, 1, 2, { 68, 70 }, 'a', 'A' };
    uint32_t dead = 0;
    unsigned long made = 0;
    expect(translate(&layout, 0, 0, 0, 40, 0, &dead, 4, &made, b) == 0 && made == 1 && b[0] == 'a', "UCKeyTranslate");
    expect(translate(&layout, 0, 0, 2, 40, 0, &dead, 4, &made, b) == 0 && made == 1 && b[0] == 'A', "UCKeyTranslate with Shift");

    void *place1 = NULL;
    char text[32] = "";
    int16_t language = -9, region = -9;
    expect(locale("fr_CA", &place1) == 0 && part(place1, 1, sizeof text, text) == 0 && strcmp(text, "fr") == 0, "LocaleRefFromLocaleString");
    expect(part(place1, 16, sizeof text, text) == 0 && strcmp(text, "_CA") == 0, "LocaleRefGetPartString");
    expect(codes("de_DE", &language, &region) == 0 && language == 2 && region == 3, "LocaleStringToLangAndRegionCodes");
    expect(fromCodes(2, 3, &place1) == 0 && part(place1, 63, sizeof text, text) == 0 && strcmp(text, "de_DE") == 0, "LocaleRefFromLangOrRegionCode");
    unsigned long known = 0;
    expect(localeCount(0x75636F6C, &known) == 0 && known > 0, "LocaleOperationCountLocales");

    int32_t (*property)(const uint16_t *, unsigned long, int32_t, uint32_t *) = dlsym(core, "UCGetCharProperty");
    int32_t (*regionName)(int16_t, unsigned char *) = dlsym(core, "LocaleGetRegionLanguageName");
    const void *(*userName)(unsigned char) = dlsym(core, "CSCopyUserName"), *(*machineName)(void) = dlsym(core, "CSCopyMachineName");
    uint32_t value = 99;
    unsigned char name[256] = "";
    expect(property && widen("7a", b) == 2 && property(b, 1, 4, &value) == 0 && value == 7 && property(b + 1, 1, 1, &value) == 0 && value == 15, "UCGetCharProperty");
    expect(property && property(b + 1, 1, 4, &value) == -50 && property(b + 1, 1, 77, &value) == -192, "a property that a character hasn't got");
    expect(regionName && regionName(0, name) == 0 && memcmp(name, "\007English", 8) == 0, "LocaleGetRegionLanguageName");
    const void *user = userName ? userName(1) : NULL, *machine = machineName ? machineName() : NULL;
    expect(user && machine, "CSCopyUserName and CSCopyMachineName");
    if (user) release(user);
    if (machine) release(machine);
}

// NumberFormatting.h's formats, and Script.h's tokens and the resource they are found by.
#pragma pack(push, 2)
typedef struct {
    const char *source; int32_t sourceLength;
    void *tokens; int32_t tokenRoom, tokenCount;
    void *strings; int32_t stringRoom, stringCount;
    unsigned char doString, doAppend, doAlphanumeric, doNest;
    int16_t leftDelims[2], rightDelims[2], leftComment[4], rightComment[4], escape, decimal;
    Handle resource;
    int32_t reserved[8];
} TokenBlock;
typedef struct { int16_t token; const char *position; int32_t length; unsigned char *string; } TokenRec;
#pragma pack(pop)

typedef int16_t (*FormatFromStringProc)(const unsigned char *, const void *, void *);
typedef int16_t (*FormatToStringProc)(const void *, const void *, unsigned char *, int16_t (*)[2]);
typedef int16_t (*NumberToStringProc)(const void *, const void *, const void *, unsigned char *);
typedef int16_t (*NumberFromStringProc)(const unsigned char *, const void *, const void *, void *);
typedef Handle (*GetIntlResourceProc)(int16_t);
typedef void (*GetIntlTableProc)(int16_t, int16_t, Handle *, int32_t *, int32_t *);
typedef int8_t (*TokenizeProc)(TokenBlock *);

static int isString(const unsigned char *string, const char *text) { return string[0] == strlen(text) && memcmp(string + 1, text, string[0]) == 0; }

static void testNumberFormats(void *core) {
    FormatFromStringProc parse = (FormatFromStringProc)dlsym(core, "StringToFormatRec");
    FormatToStringProc unparse = (FormatToStringProc)dlsym(core, "FormatRecToString");
    NumberToStringProc show = (NumberToStringProc)dlsym(core, "ExtendedToString");
    NumberFromStringProc read = (NumberFromStringProc)dlsym(core, "StringToExtended");
    void (*toExtended)(const double *, void *) = (void (*)(const double *, void *))dlsym(core, "dtox80");
    double (*fromExtended)(const void *) = (double (*)(const void *))dlsym(core, "x80tod");
    GetIntlResourceProc getResource = (GetIntlResourceProc)dlsym(core, "GetIntlResource");
    GetIntlTableProc getTable = (GetIntlTableProc)dlsym(core, "GetIntlResourceTable");
    TokenizeProc tokenize = (TokenizeProc)dlsym(core, "IntlTokenize");
    expect(parse && unparse && show && read && toExtended && fromExtended && getResource && getTable && tokenize, "the number format and token calls are found");
    if (failures) return;

    Handle tokens = NULL;
    int32_t offset = 0, length = 0;
    getTable(0, 2, &tokens, &offset, &length);
    expect(tokens && tokens == getResource(4) && length == 172, "GetIntlResourceTable finds the characters of numbers");
    if (!tokens) return;
    const unsigned char *parts = (const unsigned char *)*tokens + offset;
    int16_t version = 0;
    memcpy(&version, parts, 2);
    expect(version == 1, "their table is of version 1");

    unsigned char format[256], string[256];
    int16_t places[3][2];
    double value = -1234.5;
    unsigned char extended[12];
    expect(parse((const unsigned char *)"\030#,###.00;(#,###.00);zero", parts, format) == 3, "StringToFormatRec tells of characters that mean nothing");
    expect(parse((const unsigned char *)"\025#,###.00;(#,###.00);0", parts, format) == 0 && format[1] == 0, "StringToFormatRec reads a format");
    expect(unparse(format, parts, string, places) == 0 && isString(string, "#,###.00;(#,###.00);0") && places[1][0] == 10 && places[1][1] == 10 && places[2][0] == 21,
           "FormatRecToString writes it");
    toExtended(&value, extended);
    expect(show(extended, format, parts, string) == 0 && isString(string, "(1,234.50)"), "ExtendedToString");
    value = 0;
    memset(extended, 0, sizeof extended);
    expect(read((const unsigned char *)"\012(1,234.50)", format, parts, extended) == 0 && fromExtended(extended) == -1234.5, "StringToExtended");
    value = 99999;
    toExtended(&value, extended);
    expect(show(extended, format, parts, string) == 8, "a number with too many digits is fFormatOverflow");

    TokenRec list[16];
    unsigned char strings[64];
    TokenBlock block = { .source = "x := 'a' {b} 1.5", .sourceLength = 16, .tokens = list, .tokenRoom = 16, .strings = strings, .stringRoom = sizeof strings, .doString = 1,
                         .leftDelims = { 52, -2 }, .rightDelims = { 52, -2 }, .leftComment = { -2, 20, -2, -2 }, .rightComment = { -2, 21, -2, -2 },
                         .escape = 30, .decimal = 46, .resource = tokens };
    expect(sizeof(TokenBlock) == 100 && sizeof(TokenRec) == 14, "the blocks have the Mac's layout");
    static const int16_t codes[] = { 4, 1, 39, 1, 2, 9, 3, 1, 7, 9, 8, 1, 12 };
    int isSame = tokenize(&block) == 0 && block.tokenCount == 13;
    for (int index = 0; isSame && index < 13; index++) isSame = list[index].token == codes[index];
    expect(isSame, "IntlTokenize finds the tokens");
    expect(isSame && list[2].position == block.source + 2 && list[2].length == 2 && isString(list[2].string, ":=") && isString(list[12].string, "1.5"), "and their places and texts");
    block.tokenRoom = 3;
    expect(tokenize(&block) == 1 && block.tokenCount == 3, "a list without room is tokenOverflow");
}

// Volume operations, disks, file security objects and code fragments.
static int volumeCalls;
static int32_t volumeResult;
static void unmounted(void *operation, void *context, int32_t result, int16_t volume, int32_t dissenter) {
    volumeCalls++;
    volumeResult = result;
    expect(*(int *)context == 7 && volume == -100 && dissenter == 0, "the callback gets its context and the volume");
}

static void testVolumes(void *core) {
    int32_t (*createOperation)(void **) = dlsym(core, "FSCreateVolumeOperation"), (*disposeOperation)(void *) = dlsym(core, "FSDisposeVolumeOperation");
    int32_t (*unmount)(int16_t, uint32_t, int32_t *) = dlsym(core, "FSUnmountVolumeSync");
    int32_t (*unmountLater)(int16_t, uint32_t, void *, void *, const void *, const void *, const void *) = dlsym(core, "FSUnmountVolumeAsync");
    int32_t (*status)(void *, uint32_t *, int32_t *, int16_t *, int32_t *, void **) = dlsym(core, "FSGetAsyncUnmountStatus");
    int32_t (*copyURL)(int16_t, const void **) = dlsym(core, "FSCopyURLForVolume");
    int32_t (*toName)(const void *, UnicodeName *) = dlsym(core, "FSGetHFSUniStrFromString");
    const void *(*fromName)(const void *, const UnicodeName *) = dlsym(core, "FSCreateStringFromHFSUniStr");
    const void *(*pathOf)(const void *, int32_t) = dlsym(core, "CFURLCopyFileSystemPath");
    unsigned char (*equal)(const void *, const void *) = dlsym(core, "CFEqual");
    const void *(*makeString)(const void *, const char *, uint32_t) = dlsym(core, "CFStringCreateWithCString"), *(*mainLoop)(void) = dlsym(core, "CFRunLoopGetMain");
    int32_t (*runLoop)(const void *, double, unsigned char) = dlsym(core, "CFRunLoopRunInMode");
    void (*release)(const void *) = dlsym(core, "CFRelease");
    const void *const *defaultMode = dlsym(core, "kCFRunLoopDefaultMode");
    const void *(*createSecurity)(const void *) = dlsym(core, "FSFileSecurityCreate"), *(*copySecurity)(const void *, const void *) = dlsym(core, "FSFileSecurityRefCreateCopy");
    uint32_t (*securityType)(void) = dlsym(core, "FSFileSecurityGetTypeID"), (*typeOf)(const void *) = dlsym(core, "CFGetTypeID");
    int32_t (*getOwner)(const void *, uint32_t *) = dlsym(core, "FSFileSecurityGetOwner"), (*setOwner)(const void *, uint32_t) = dlsym(core, "FSFileSecuritySetOwner");
    int16_t (*getLibrary)(const unsigned char *, uint32_t, uint32_t, void **, void **, unsigned char *) = dlsym(core, "GetSharedLibrary"), (*eject)(const unsigned char *, int16_t) = dlsym(core, "Eject");
    int16_t (*volumeInfo)(void *) = dlsym(core, "PBGetVInfoSync");
    int found = createOperation && disposeOperation && unmount && unmountLater && status && copyURL && toName && fromName && pathOf && equal && makeString && mainLoop && runLoop && release
        && defaultMode && createSecurity && copySecurity && securityType && typeOf && getOwner && setOwner && getLibrary && eject && volumeInfo;
    expect(found, "the functions for volumes are found");
    if (!found) return;

    int32_t dissenter = 1, result = 0;
    expect(unmount(-100, 0, &dissenter) == -47 && dissenter == 0 && unmount(-101, 0, NULL) == -35 && eject(NULL, -100) == -47, "the volume stays mounted");
    void *operation = NULL, *context = NULL;
    int number = 7;
    uint32_t isDone = 9;
    int16_t volume = 0;
    expect(createOperation(&operation) == 0 && status(operation, &isDone, NULL, NULL, NULL, NULL) == -50, "FSCreateVolumeOperation");
    expect(unmountLater(-100, 0, operation, &number, unmounted, mainLoop(), *defaultMode) == 0 && volumeCalls == 0, "FSUnmountVolumeAsync");
    for (int wait = 0; wait < 200 && volumeCalls == 0; wait++) runLoop(*defaultMode, 0.05, 1);
    expect(volumeCalls == 1 && volumeResult == -47, "its end is told in the run loop");
    expect(status(operation, &isDone, &result, &volume, NULL, &context) == 0 && isDone == 1 && result == -47 && volume == -100 && context == &number, "FSGetAsyncUnmountStatus");
    expect(disposeOperation(operation) == 0 && disposeOperation(operation) == -50, "FSDisposeVolumeOperation");

    const void *url = NULL, *top = makeString(NULL, "/", 0x0600);
    expect(copyURL(-100, &url) == 0 && url, "FSCopyURLForVolume");
    if (url) {
        const void *path = pathOf(url, 0);
        expect(path && equal(path, top), "it is the top folder's");
        release(path);
        release(url);
    }
    release(top);
    UnicodeName name;
    const void *string = makeString(NULL, "Settings", 0x0600), *copy = NULL;
    expect(toName(string, &name) == 0 && name.length == 8 && name.characters[0] == 'S' && (copy = fromName(NULL, &name)) && equal(copy, string), "names from strings and back");
    release(string);
    if (copy) release(copy);
    unsigned char block[64] = {0};
    int16_t index = 1;
    memcpy(block + 28, &index, 2);
    expect(volumeInfo(block) == 0 && (memcpy(&volume, block + 22, 2), volume == -100), "PBGetVInfoSync");

    const void *security = createSecurity(NULL);
    uint32_t owner = 0;
    expect(security && typeOf(security) == securityType() && getOwner(security, &owner) == -1428, "FSFileSecurityCreate");
    if (security) {
        expect(setOwner(security, 501) == 0, "FSFileSecuritySetOwner");
        const void *second = copySecurity(NULL, security);
        release(security);
        expect(second && getOwner(second, &owner) == 0 && owner == 501, "FSFileSecurityRefCreateCopy");
        if (second) release(second);
    }

    void *connection = &number, *main = &number;
    unsigned char message[256];
    expect(getLibrary((const unsigned char *)"\003Lib", 0x70777063, 1, &connection, &main, message) == -2804 && !connection && !main && message[0] == 3, "GetSharedLibrary");
}

// A component whose code is a function of this program, described by a resource in a file.
int32_t load32FileComponent(void *parameters, void **storage) {
    int16_t what = 0;
    memcpy(&what, (char *)parameters + 2, 2);
    return what == -1 || what == -2 ? 0 : what == -4 ? 42 : (int32_t)0x80008002;
}

#pragma pack(push, 2)
typedef struct { uint32_t type; int16_t id; } ResourcePlace;
typedef struct {
    uint32_t description[5];
    ResourcePlace code, name, info, icon;
    uint32_t version, flags;
    int16_t iconFamily;
    int32_t count;
    struct { uint32_t flags; ResourcePlace code; int16_t platform; } platforms[2];
} ThingResource;
#pragma pack(pop)

static Handle newResource(const void *bytes, int32_t size, uint32_t type, int16_t id, void *core) {
    int16_t (*copy)(const void *, Handle *, int32_t) = dlsym(core, "PtrToHand");
    void (*add)(Handle, uint32_t, int16_t, const unsigned char *) = dlsym(core, "AddResource");
    Handle handle = NULL;
    copy(bytes, &handle, size);
    add(handle, type, id, (const unsigned char *)"");
    return handle;
}

static void testComponentFiles(void *core) {
    int32_t (*fromPath)(const char *, Ref *, unsigned char *) = dlsym(core, "FSPathMakeRef");
    int16_t (*createFile)(const Ref *, uint32_t, const uint16_t *, uint32_t, const void *, uint32_t, const uint16_t *, Ref *, void *) = dlsym(core, "FSCreateResourceFile");
    int16_t (*openFile)(const Ref *, int8_t) = dlsym(core, "FSOpenResFile"), (*forkName)(UnicodeName *) = dlsym(core, "FSGetResourceForkName"), (*current)(void) = dlsym(core, "CurResFile");
    void (*closeFile)(int16_t) = dlsym(core, "CloseResFile");
    int32_t (*registerOpen)(int16_t, int16_t) = dlsym(core, "RegisterComponentResourceFile");
    int16_t (*registerFile)(const Ref *, int16_t) = dlsym(core, "RegisterComponentFileRef");
    void *(*find)(void *, void *) = dlsym(core, "FindNextComponent"), *(*open)(void *) = dlsym(core, "OpenComponent");
    int32_t (*count)(void *) = dlsym(core, "CountComponents"), (*version)(void *) = dlsym(core, "GetComponentVersion");
    int16_t (*close)(void *) = dlsym(core, "CloseComponent"), (*unregister)(void *) = dlsym(core, "UnregisterComponent");
    int16_t (*getResource)(void *, uint32_t, int16_t, Handle *) = dlsym(core, "GetComponentResource");
    int found = fromPath && createFile && openFile && forkName && current && closeFile && registerOpen && registerFile && find && open && count && version && close && unregister && getResource;
    expect(found, "the functions for component files are found");
    if (!found) return;

    char folder[] = "/dev/shm/Load32.XXXXXX", item[64];
    expect(mkdtemp(folder) != NULL, "a folder for a component file is made");
    Ref place, file;
    UnicodeName name, fork;
    int16_t before = current();
    fromPath(folder, &place, NULL);
    forkName(&fork);
    uint16_t length = (uint16_t)wide(&name, "Thing");
    expect(createFile(&place, length, name.characters, 0, NULL, fork.length, fork.characters, &file, NULL) == 0, "the component file is made");
    int16_t reference = openFile(&file, 3);
    const uint32_t code = 0x646C6C65, thing = 0x74686E67;
    ThingResource described = { { 0x74737466, 1, 2, 0, 0 }, { 0, 0 }, { 0x53545220, 128 }, { 0, 0 }, { 0, 0 }, 1, 8, 0, 2, { { 3, { code, 256 }, 5 }, { 3, { code, 256 }, 6 } } };
    newResource("load32FileComponent", 20, code, 256, core);
    newResource("\005Thing", 6, 0x53545220, 128, core);
    newResource(&described, sizeof described, thing, 128, core);
    closeFile(reference);

    uint32_t wanted[5] = { 0x74737466, 0, 0, 0, 0 };
    expect(registerFile(&file, 0) == 0 && count(wanted) == 1 && current() == before, "RegisterComponentFileRef");
    void *component = find(NULL, wanted), *instance = open(component);
    expect(instance && version(instance) == 42, "its code is found by its name");
    Handle string = NULL;
    expect(getResource(component, 0x53545220, 128, &string) == 0 && string && memcmp(*string, "\005Thing", 6) == 0 && current() == before, "GetComponentResource");
    expect(getResource(component, 0x53545220, 129, &string) == -192 && !string, "a resource that its file doesn't have");
    expect(close(instance) == 0 && unregister(component) == 0 && count(wanted) == 0, "it can be taken off the list");
    reference = openFile(&file, 1);
    expect(registerOpen(reference, 0) == 1 && unregister(find(NULL, wanted)) == 0 && registerOpen(9999, 0) < 0, "RegisterComponentResourceFile");
    closeFile(reference);

    snprintf(item, sizeof item, "%s/Thing", folder);
    remove(item);
    snprintf(item, sizeof item, "%s/._Thing", folder);
    remove(item);
    rmdir(folder);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: Load32 <libCarbonCore.so>\n");
        return 2;
    }
    signal(SIGILL, stopped);
    signal(SIGSEGV, stopped);
    signal(SIGBUS, stopped);
    signal(SIGABRT, stopped);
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

    testFiles(core);
    testReferences(core);
    testBlocks(core);
    testReferenceBlocks(core);
    testResourceFiles(core);
    testFolders(core);
    testAliases(core);
    testArithmetic(core);
    testSystem(core);
    testText(core);
    testSearching(core);
    testTasks(core);
    testComponents(core);
    testDebugger(core);
    testCopies(core);
    testEncodings(core);
    testUnicode(core);
    testNumberFormats(core);
    testVolumes(core);
    testComponentFiles(core);

    remove(path);
    if (failures == 0) printf("CarbonCore Load32: all passed\n");
    return failures ? 1 : 0;
}
