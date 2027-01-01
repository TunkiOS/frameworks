// QuickDraw's pictures drawn in Core Graphics contexts: QDPict, a counted
// reference to a picture's data. Graphite plays the picture into pixels, and
// Core Graphics draws those.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int16_t top, left, bottom, right; } Rect;
typedef struct Port *CGrafPtr;
typedef void *Ref;
typedef int32_t OSStatus;
typedef struct { float x, y, width, height; } CGRect;
// What begins a picture's record in memory, in the processor's own order; the
// operations after it stay as they are in a file.
typedef struct { int16_t size; Rect frame; } PictureHeader;
enum { headerSize = 10, fileHeaderSize = 512 };

// QuickDraw's, from Graphite. The procedures of a port are 20 pointers, the
// one that reads a picture the twelfth.
enum { procedures = 20, getPicProc = 11 };
extern char **GetPortPixMap(CGrafPtr port);
extern long GetPixRowBytes(char **pixels);
extern char *GetPixBaseAddr(char **pixels);
extern void GetGWorld(CGrafPtr *port, void **device);
extern void SetGWorld(CGrafPtr port, void *device);
extern short NewGWorld(CGrafPtr *world, short depth, const Rect *bounds, void *colors, void *device, uint32_t flags);
extern void DisposeGWorld(CGrafPtr world);
extern void EraseRect(const Rect *rect);
extern void PaintRect(const Rect *rect);
extern void DrawPicture(PictureHeader **picture, const Rect *target);
extern void SetStdCProcs(void **procs);
extern void SetPortGrafProcs(CGrafPtr port, void **procs);

// Core Foundation's and Core Graphics'.
extern void CFRelease(Ref object);
extern long CFDataGetLength(Ref data);
extern const uint8_t *CFDataGetBytePtr(Ref data);
extern Ref CGDataProviderCreateWithURL(Ref url);
extern Ref CGDataProviderCopyData(Ref provider);
extern void CGDataProviderRelease(Ref provider);
extern Ref CGColorSpaceCreateDeviceRGB(void);
extern void CGColorSpaceRelease(Ref space);
extern Ref CGBitmapContextCreate(void *data, size_t width, size_t height, size_t bits, size_t rowBytes, Ref space, uint32_t info);
extern Ref CGBitmapContextCreateImage(Ref context);
extern void CGContextRelease(Ref context);
extern void CGContextDrawImage(Ref context, CGRect rect, Ref image);
extern void CGImageRelease(Ref image);

enum { noErr = 0, paramErr = -50, memFullErr = -108, premultipliedLast = 1 };

typedef struct QDPict {
    int32_t references;
    PictureHeader *picture;
    size_t size;
    // In pixels, at the resolution the picture was recorded at.
    float left, top, width, height, horizontal, vertical;
} QDPict;

// MARK: A picture's header

static int16_t Short(const uint8_t *bytes) { return (int16_t)(bytes[0] << 8 | bytes[1]); }
static float Fixed(const uint8_t *bytes) { return Short(bytes) + (bytes[2] << 8 | bytes[3]) / 65536.0f; }

static Rect ReadRect(const uint8_t *bytes) {
    return (Rect) { Short(bytes), Short(bytes + 2), Short(bytes + 4), Short(bytes + 6) };
}

static int IsEmpty(Rect rect) { return rect.right <= rect.left || rect.bottom <= rect.top; }

// Whether a picture's header is at these bytes: a size, a frame that isn't
// empty, and the version operation of either version.
static int HasHeader(const uint8_t *bytes, size_t size) {
    if (size < headerSize + 2 || IsEmpty(ReadRect(bytes + 2))) return 0;
    const uint8_t *version = bytes + headerSize;
    if (version[0] == 0x11 && version[1] == 0x01) return 1;
    return size >= headerSize + 4 && version[0] == 0 && version[1] == 0x11 && version[2] == 0x02 && version[3] == 0xFF;
}

// An extended version 2 header, as OpenCPicture writes, has the resolution and
// the rectangle at it. The others are of 72 pixels an inch.
static void ReadResolution(QDPict *pict, const uint8_t *bytes, size_t size, Rect frame) {
    pict->horizontal = pict->vertical = 72;
    const uint8_t *header = bytes + headerSize + 4;
    if (size >= headerSize + 4 + 26 && bytes[headerSize] == 0 && Short(header) == 0x0C00 && Short(header + 2) == -2) {
        float horizontal = Fixed(header + 6), vertical = Fixed(header + 10);
        Rect source = ReadRect(header + 14);
        if (horizontal > 0 && vertical > 0 && !IsEmpty(source)) {
            pict->horizontal = horizontal;
            pict->vertical = vertical;
            frame = source;
        }
    }
    pict->left = frame.left;
    pict->top = frame.top;
    pict->width = frame.right - frame.left;
    pict->height = frame.bottom - frame.top;
}

// MARK: References

/// Makes a picture of a data provider's data, which starts with the picture
/// or with the 512 bytes before it in a file. NULL if there is none there.
QDPict *QDPictCreateWithProvider(Ref provider) {
    Ref data = provider ? CGDataProviderCopyData(provider) : NULL;
    if (data == NULL) return NULL;
    const uint8_t *bytes = CFDataGetBytePtr(data);
    size_t size = CFDataGetLength(data);
    if (!HasHeader(bytes, size)) {
        size_t skipped = size < fileHeaderSize ? size : fileHeaderSize;
        bytes += skipped;
        size -= skipped;
    }
    QDPict *pict = HasHeader(bytes, size) ? calloc(1, sizeof *pict) : NULL;
    if (pict && (pict->picture = malloc(size))) {
        PictureHeader header = { Short(bytes), ReadRect(bytes + 2) };
        memcpy(pict->picture, bytes, size);
        memcpy(pict->picture, &header, headerSize);
        pict->references = 1;
        pict->size = size;
        ReadResolution(pict, bytes, size, header.frame);
    } else {
        free(pict);
        pict = NULL;
    }
    CFRelease(data);
    return pict;
}

/// Makes a picture of a file's contents.
QDPict *QDPictCreateWithURL(Ref url) {
    Ref provider = url ? CGDataProviderCreateWithURL(url) : NULL;
    if (provider == NULL) return NULL;
    QDPict *pict = QDPictCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    return pict;
}

/// Keeps a picture for another owner.
QDPict *QDPictRetain(QDPict *pict) {
    if (pict) __atomic_add_fetch(&pict->references, 1, __ATOMIC_RELAXED);
    return pict;
}

/// Lets go of a picture, which ends with its last owner.
void QDPictRelease(QDPict *pict) {
    if (pict == NULL || __atomic_sub_fetch(&pict->references, 1, __ATOMIC_ACQ_REL) > 0) return;
    free(pict->picture);
    free(pict);
}

/// A picture's rectangle in points, 72 to the inch.
CGRect QDPictGetBounds(QDPict *pict) {
    if (pict == NULL) return (CGRect) { 0, 0, 0, 0 };
    float x = 72 / pict->horizontal, y = 72 / pict->vertical;
    return (CGRect) { pict->left * x, pict->top * y, pict->width * x, pict->height * y };
}

/// The pixels to the inch a picture was recorded at.
void QDPictGetResolution(QDPict *pict, float *horizontal, float *vertical) {
    if (horizontal) *horizontal = pict ? pict->horizontal : 0;
    if (vertical) *vertical = pict ? pict->vertical : 0;
}

// MARK: Drawing

// The picture being drawn and how far it has been read.
static _Thread_local struct { const QDPict *pict; size_t at; } reading;

// Reads the picture, and after its data the operation that ends one: 0x00FF
// from an even place on, which a version 1 picture reads as nothing to do,
// then the end.
static void ReadPicture(void *bytes, int16_t count) {
    uint8_t *to = bytes;
    for (int i = 0; i < count; i++, reading.at++)
        to[i] = reading.at < reading.pict->size ? ((const uint8_t *)reading.pict->picture)[reading.at] : reading.at % 2 ? 0xFF : 0;
}

// The picture drawn in a graphics world of a size, over black or white.
static CGrafPtr Play(const QDPict *pict, const Rect *size, int isOverBlack) {
    CGrafPtr world = NULL, current;
    void *device, *procs[procedures + 12] = { NULL };
    if (NewGWorld(&world, 32, size, NULL, NULL, 0) != noErr || world == NULL) return NULL;
    GetGWorld(&current, &device);
    SetGWorld(world, NULL);
    if (isOverBlack) PaintRect(size); else EraseRect(size);
    SetStdCProcs(procs);
    procs[getPicProc] = (void *)ReadPicture;
    SetPortGrafProcs(world, procs);
    reading.pict = pict;
    reading.at = headerSize;
    PictureHeader *picture = pict->picture;
    DrawPicture(&picture, size);
    reading.pict = NULL;
    SetPortGrafProcs(world, NULL);
    SetGWorld(current, device);
    return world;
}

// The picture's own pixels, without what it was drawn over. A pixel that is the
// same over black and white is the picture's; one that stays black and white
// isn't; and one between lets as much through as the two differ.
static Ref Image(CGrafPtr overBlack, CGrafPtr overWhite, int width, int height) {
    Ref image = NULL;
    uint8_t *pixels = malloc((size_t)width * height * 4);
    if (pixels == NULL) return NULL;
    char **black = GetPortPixMap(overBlack), **white = GetPortPixMap(overWhite);
    for (int y = 0; y < height; y++) {
        const uint8_t *b = (const uint8_t *)GetPixBaseAddr(black) + y * (GetPixRowBytes(black) & 0x3FFF);
        const uint8_t *w = (const uint8_t *)GetPixBaseAddr(white) + y * (GetPixRowBytes(white) & 0x3FFF);
        uint8_t *to = pixels + (size_t)y * width * 4;
        for (int x = 0; x < width; x++, b += 4, w += 4, to += 4) {
            int through = 255;
            for (int i = 1; i < 4; i++) {
                int difference = w[i] > b[i] ? w[i] - b[i] : 0;
                if (difference < through) through = difference;
            }
            int alpha = 255 - through;
            for (int i = 0; i < 3; i++) to[i] = b[i + 1] < alpha ? b[i + 1] : alpha;
            to[3] = alpha;
        }
    }
    Ref space = CGColorSpaceCreateDeviceRGB();
    Ref context = CGBitmapContextCreate(pixels, width, height, 8, width * 4, space, premultipliedLast);
    CGColorSpaceRelease(space);
    if (context) {
        image = CGBitmapContextCreateImage(context);
        CGContextRelease(context);
    }
    free(pixels);
    return image;
}

/// Draws a picture in a rectangle of a context, scaled to fill it as
/// DrawPicture does: patterns aren't scaled by it, and are by the context.
OSStatus QDPictDrawToCGContext(Ref context, CGRect rect, QDPict *pict) {
    if (context == NULL || pict == NULL) return paramErr;
    if (!(rect.width > 0 && rect.height > 0)) return noErr;
    float width = ceilf(rect.width), height = ceilf(rect.height);
    // More than a graphics world holds: the context scales the rest.
    if (width > 4000) width = 4000;
    if (height > 4000) height = 4000;
    const Rect size = { 0, 0, (int16_t)height, (int16_t)width };
    CGrafPtr overBlack = Play(pict, &size, 1), overWhite = overBlack ? Play(pict, &size, 0) : NULL;
    Ref image = overWhite ? Image(overBlack, overWhite, size.right, size.bottom) : NULL;
    if (overBlack) DisposeGWorld(overBlack);
    if (overWhite) DisposeGWorld(overWhite);
    if (image == NULL) return memFullErr;
    CGContextDrawImage(context, rect, image);
    CGImageRelease(image);
    return noErr;
}

#endif
