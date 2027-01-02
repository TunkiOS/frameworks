// The Font Manager's calls that take or give a font's file: Graphite has the
// fonts and works with paths, and CarbonCore has the File Manager's records
// for them. A program's fonts are activated for the program alone, whichever
// context it asks for: nothing here is shared between programs.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

// Carbon's 32-bit records, two-byte aligned.
typedef struct FSSpec { int16_t volume; int32_t folder; unsigned char name[64]; } __attribute__((packed, aligned(2))) FSSpec;
typedef struct FSRef { uint8_t hidden[80]; } FSRef;

extern int16_t FSpMakeFSRef(const FSSpec *spec, FSRef *ref);
extern int32_t FSRefMakePath(const FSRef *ref, uint8_t *path, uint32_t size);
extern int32_t FSPathMakeRef(const uint8_t *path, FSRef *ref, unsigned char *isDirectory);
extern int16_t FSGetCatalogInfo(const FSRef *ref, uint32_t which, void *info, void *name, FSSpec *spec, FSRef *parent);
extern int32_t FMGetFontFromFontFamilyInstance(int16_t family, int16_t style, uint32_t *font, int16_t *intrinsicStyle);
extern int32_t GraphiteFontFilePath(uint32_t font, char *buffer, unsigned long size);
extern int32_t GraphiteFontsActivate(const char *path);
extern int32_t GraphiteFontsDeactivate(const char *path);

enum { ParameterError = -50, PathSize = 4096 };

// The path of the file or folder a specification names; the File Manager's error for one that names none.
static int32_t PathOfSpec(const FSSpec *spec, char path[PathSize]) {
    FSRef reference;
    if (spec == 0) return ParameterError;
    int32_t error = FSpMakeFSRef(spec, &reference);
    if (error != 0) return error;
    return FSRefMakePath(&reference, (uint8_t *)path, PathSize);
}

// Activates the fonts of a file, or of the font files of a folder, for this program. The filter and its reference
// are kept for later by the Font Manager and aren't used. kFMFontContainerAccessErr for a file that is no font, or
// whose fonts are there already.
int32_t FMActivateFonts(const FSSpec *fontContainer, const void *filter, void *refCon, uint32_t options) {
    char path[PathSize];
    int32_t error = PathOfSpec(fontContainer, path);
    return error != 0 ? error : GraphiteFontsActivate(path);
}

// Deactivates the fonts that were activated from a file or a folder. kFMFontContainerAccessErr for one none were
// activated from: the fonts of the system stay.
int32_t FMDeactivateFonts(const FSSpec *fontContainer, const void *filter, void *refCon, uint32_t options) {
    char path[PathSize];
    int32_t error = PathOfSpec(fontContainer, path);
    return error != 0 ? error : GraphiteFontsDeactivate(path);
}

// The file a font is in. paramErr for a number that is no font's or with nowhere to put the file.
int32_t FMGetFontContainer(uint32_t font, FSSpec *fontContainer) {
    char path[PathSize];
    FSRef reference;
    if (fontContainer == 0) return ParameterError;
    int32_t error = GraphiteFontFilePath(font, path, sizeof path);
    if (error == 0) error = FSPathMakeRef((const uint8_t *)path, &reference, 0);
    if (error == 0) error = FSGetCatalogInfo(&reference, 0, 0, 0, fontContainer, 0);
    return error;
}

// The file of the font a family has for a style; the size makes no difference, every font here being an outline.
// The error FMGetFontFromFontFamilyInstance gives for a family or a style with no font.
int32_t FMGetFontContainerFromFontFamilyInstance(int16_t family, int16_t style, int16_t size, FSSpec *fontContainer) {
    uint32_t font = 0;
    if (fontContainer == 0) return ParameterError;
    int32_t error = FMGetFontFromFontFamilyInstance(family, style, &font, 0);
    return error != 0 ? error : FMGetFontContainer(font, fontContainer);
}
#endif
