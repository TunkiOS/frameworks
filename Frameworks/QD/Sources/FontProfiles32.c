// FontSync's profiles in files: Graphite has the profiles and what their
// files hold, and CarbonCore the File Manager that keeps them.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>
#include <stdlib.h>

// Carbon's 32-bit records, two-byte aligned.
typedef struct FSSpec { int16_t volume; int32_t folder; unsigned char name[64]; } __attribute__((packed, aligned(2))) FSSpec;
typedef struct FSRef { uint8_t hidden[80]; } FSRef;
typedef struct OpaqueFNSFontProfile *FNSFontProfile;
typedef int32_t (*WriteProc)(void *refCon, const void *bytes, unsigned long size);
typedef int32_t (*CloseProc)(void *refCon);

extern int16_t FSpCreate(const FSSpec *spec, uint32_t creator, uint32_t type, int16_t script);
extern int16_t FSpOpenDF(const FSSpec *spec, int8_t permission, int16_t *file);
extern int16_t GetEOF(int16_t file, int32_t *size);
extern int16_t SetEOF(int16_t file, int32_t size);
extern int16_t SetFPos(int16_t file, int16_t mode, int32_t offset);
extern int16_t FSRead(int16_t file, int32_t *count, void *buffer);
extern int16_t FSWrite(int16_t file, int32_t *count, const void *buffer);
extern int16_t FSClose(int16_t file);
extern int16_t FSCreateFileUnicode(const FSRef *parent, unsigned long length, const uint16_t *name, uint32_t which, const void *info, FSRef *made,
                                   FSSpec *spec);
extern int16_t FSGetCatalogInfo(const FSRef *ref, uint32_t which, void *info, void *name, FSSpec *spec, FSRef *parent);
extern int16_t FSpGetFInfo(const FSSpec *spec, void *info);
extern int16_t FSpSetFInfo(const FSSpec *spec, const void *info);
extern int16_t FSpDelete(const FSSpec *spec);
extern int32_t GraphiteFNSProfileMake(const void *bytes, unsigned long size, uint32_t version, WriteProc write, CloseProc close, void *refCon,
                                      FNSFontProfile *profile);

enum { ProfileType = 0x666E7370 /* 'fnsp' */, FontSyncCreator = 0x666E7320 /* 'fns ' */ };
enum { ReadPermission = 1, ReadWritePermission = 3, FromStart = 1 };

// The open file is what the profile's routines are given.
static void *RefCon(int16_t file) { return (void *)(intptr_t)file; }

static int32_t WriteProfile(void *refCon, const void *bytes, unsigned long size) {
    int16_t file = (int16_t)(intptr_t)refCon;
    int32_t count = (int32_t)size;
    int16_t error = SetFPos(file, FromStart, 0);
    if (error == 0) error = FSWrite(file, &count, bytes);
    return error != 0 ? error : SetEOF(file, (int32_t)size);
}

static int32_t CloseProfile(void *refCon) { return FSClose((int16_t)(intptr_t)refCon); }

// An empty profile in a file that has just been made.
static int32_t StartProfile(const FSSpec *spec, uint32_t version, FNSFontProfile *profile) {
    int16_t file = 0;
    int32_t status = FSpOpenDF(spec, ReadWritePermission, &file);
    if (status != 0) return status;
    status = GraphiteFNSProfileMake(NULL, 0, version, WriteProfile, CloseProfile, RefCon(file), profile);
    if (status != 0) FSClose(file);
    return status;
}

/// Makes a file and an empty profile in it, which can be added to.
int32_t FNSProfileCreate(const FSSpec *iFile, uint32_t iCreator, unsigned long iEstNumRefs, uint32_t iDesiredVersion, FNSFontProfile *oProfile) {
    (void)iEstNumRefs;
    if (iFile == NULL || oProfile == NULL) return -50;
    int32_t status = FSpCreate(iFile, iCreator != 0 ? iCreator : FontSyncCreator, ProfileType, 0);
    if (status != 0) return status;
    status = StartProfile(iFile, iDesiredVersion, oProfile);
    if (status != 0) FSpDelete(iFile);
    return status;
}

/// Makes a file with a Unicode name in a folder, and an empty profile in it.
int32_t FNSProfileCreateWithFSRef(const FSRef *iParentDirectory, unsigned long iNameLength, const uint16_t *iName, uint32_t iCreator,
                                  unsigned long iEstNumRefs, uint32_t iDesiredVersion, FNSFontProfile *oProfile) {
    (void)iEstNumRefs;
    if (iParentDirectory == NULL || iName == NULL || oProfile == NULL) return -50;
    FSSpec spec;
    int32_t status = FSCreateFileUnicode(iParentDirectory, iNameLength, iName, 0, NULL, NULL, &spec);
    if (status != 0) return status;
    // The file's type and creator come first in its 16 bytes of Finder information.
    uint32_t info[4] = { 0 };
    status = FSpGetFInfo(&spec, info);
    info[0] = ProfileType;
    info[1] = iCreator != 0 ? iCreator : FontSyncCreator;
    if (status == 0) status = FSpSetFInfo(&spec, info);
    if (status == 0) status = StartProfile(&spec, iDesiredVersion, oProfile);
    if (status != 0) FSpDelete(&spec);
    return status;
}

/// Opens a profile's file, to be read or changed too. One that nothing was
/// ever added to isn't a profile yet.
int32_t FNSProfileOpen(const FSSpec *iFile, unsigned char iOpenForWrite, FNSFontProfile *oProfile) {
    if (iFile == NULL || oProfile == NULL) return -50;
    int16_t file = 0;
    int32_t status = FSpOpenDF(iFile, iOpenForWrite ? ReadWritePermission : ReadPermission, &file), size = 0;
    if (status != 0) return status;
    status = GetEOF(file, &size);
    void *bytes = status == 0 ? malloc(size > 0 ? (size_t)size : 1) : NULL;
    if (status == 0 && bytes == NULL) status = -108;
    if (status == 0 && size > 0) status = FSRead(file, &size, bytes);
    if (status == 0) {
        status = GraphiteFNSProfileMake(bytes, (unsigned long)size, 0, iOpenForWrite ? WriteProfile : NULL, CloseProfile, RefCon(file), oProfile);
    }
    free(bytes);
    if (status != 0) FSClose(file);
    return status;
}

/// Opens the file a reference is to, as FNSProfileOpen does.
int32_t FNSProfileOpenWithFSRef(const FSRef *iFile, unsigned char iOpenForWrite, FNSFontProfile *oProfile) {
    if (iFile == NULL || oProfile == NULL) return -50;
    FSSpec spec;
    int32_t status = FSGetCatalogInfo(iFile, 0, NULL, NULL, &spec, NULL);
    return status != 0 ? status : FNSProfileOpen(&spec, iOpenForWrite, oProfile);
}

#endif
