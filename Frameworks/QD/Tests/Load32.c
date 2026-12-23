// Opens the 32-bit Linux QD as a loader would, by its path, and finds its
// functions through the library: Graphite's QuickDraw behind it answers the
// ones it implements, and the others resolve to placeholders. A graphics
// world's pixel map has Carbon's 32-bit layout, two-byte aligned.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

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
    int failures = 0;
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
    if (dlsym(qd, "GetFNum") == NULL) {
        printf("GetFNum: no placeholder\n");
        failures++;
    }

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
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
