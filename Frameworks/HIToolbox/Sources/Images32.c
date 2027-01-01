// Core Graphics images in the 32-bit HIToolbox, off Apple platforms: drawing
// one the right way up in a view's context, the selected and disabled looks
// of one, and images and contexts of QuickDraw's pixels.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolbox.h>
#include <stdlib.h>
#include <string.h>

// QuickDraw's functions called here.
extern PixMapHandle GetPortPixMap(CGrafPtr port);
extern Ptr GetPixBaseAddr(PixMapHandle pixels);
extern SInt32 GetPixRowBytes(PixMapHandle pixels);
extern Rect *GetPortBounds(CGrafPtr port, Rect *bounds);
extern const void *GetPortBitMapForCopyBits(CGrafPtr port);
extern void GetGWorld(CGrafPtr *port, GDHandle *device);
extern void SetGWorld(CGrafPtr port, GDHandle device);
extern void CopyBits(const void *from, const void *to, const Rect *source, const Rect *target, short mode, RgnHandle mask);

enum { noError = 0, parameterError = -50, memoryFullError = -108 };
// A pixel of a 32-bit port: a byte of no meaning, then red, green and blue.
enum { portPixels = kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Big };

static CGContextRef NewBitmap(void *pixels, size_t width, size_t height, size_t rowBytes, uint32_t info) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixels, width, height, 8, rowBytes, space, info);
    CGColorSpaceRelease(space);
    return context;
}

// MARK: Images in contexts

/// Draws an image the right way up where y grows downwards, as in the context
/// a view draws in.
OSStatus (HIViewDrawCGImage)(CGContextRef inContext, const HIRect *inBounds, CGImageRef inImage) {
    if (inContext == NULL || inBounds == NULL || inImage == NULL) return parameterError;
    CGContextSaveGState(inContext);
    CGContextTranslateCTM(inContext, inBounds->origin.x, inBounds->origin.y + inBounds->size.height);
    CGContextScaleCTM(inContext, 1, -1);
    CGContextDrawImage(inContext, CGRectMake(0, 0, inBounds->size.width, inBounds->size.height), inImage);
    CGContextRestoreGState(inContext);
    return noError;
}

/// Makes an image with the look of a disabled or a selected one, or both: a
/// disabled one lets half of what is behind it through, and a selected one is
/// darkened by half. No transformation gives the same image, kept once more.
/// These looks are ours; a Mac's haven't been compared.
OSStatus (HICreateTransformedCGImage)(CGImageRef inImage, OptionBits inTransform, CGImageRef *outImage) {
    if (outImage == NULL) return parameterError;
    *outImage = NULL;
    if (inImage == NULL) return parameterError;
    if ((inTransform & (kHITransformDisabled | kHITransformSelected)) == 0) {
        *outImage = CGImageRetain(inImage);
        return noError;
    }
    size_t width = CGImageGetWidth(inImage), height = CGImageGetHeight(inImage);
    CGContextRef context = NewBitmap(NULL, width, height, width * 4, kCGImageAlphaPremultipliedLast);
    if (context == NULL) return memoryFullError;
    CGRect all = CGRectMake(0, 0, width, height);
    if (inTransform & kHITransformDisabled) CGContextSetAlpha(context, 0.5);
    CGContextDrawImage(context, all, inImage);
    if (inTransform & kHITransformSelected) {
        // Only over the image's own pixels.
        CGContextSetAlpha(context, 1);
        CGContextSetBlendMode(context, kCGBlendModeSourceAtop);
        CGContextSetRGBFillColor(context, 0, 0, 0, 0.5);
        CGContextFillRect(context, all);
    }
    *outImage = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    return *outImage ? noError : memoryFullError;
}

// MARK: QuickDraw's pixels

// A graphics world of 32 bits with a copy of a pixel map's pixels, its
// bounds the pixel map's moved to 0, 0.
static GWorldPtr CopyOfPixels(PixMapHandle pixels) {
    Rect from = (*pixels)->bounds, to = { 0, 0, from.bottom - from.top, from.right - from.left };
    const RGBColor black = { 0, 0, 0 }, white = { 0xFFFF, 0xFFFF, 0xFFFF };
    GWorldPtr world = NULL;
    CGrafPtr port;
    GDHandle device;
    if (to.right <= 0 || to.bottom <= 0 || NewGWorld(&world, 32, &to, NULL, NULL, 0) != noError || world == NULL) return NULL;
    GetGWorld(&port, &device);
    SetGWorld(world, NULL);
    RGBForeColor(&black);
    RGBBackColor(&white);
    CopyBits((const void *)*pixels, GetPortBitMapForCopyBits(world), &from, &to, 0, NULL);
    SetGWorld(port, device);
    return world;
}

/// Makes an image of a pixel map, with a second one of the same size as its
/// mask: black lets none of what is behind the image through and white all of
/// it, as a mask of one bit does, with the grays between. Without a mask the
/// image is opaque.
OSStatus (CreateCGImageFromPixMaps)(PixMapHandle inImage, PixMapHandle inMask, CGImageRef *outImage) {
    if (outImage == NULL) return parameterError;
    *outImage = NULL;
    if (inImage == NULL || *inImage == NULL || (inMask != NULL && *inMask == NULL)) return parameterError;
    GWorldPtr image = CopyOfPixels(inImage), mask = inMask ? CopyOfPixels(inMask) : NULL;
    Rect size = { 0, 0, 0, 0 }, maskSize = size;
    if (image) GetPortBounds(image, &size);
    if (mask) GetPortBounds(mask, &maskSize);
    uint8_t *pixels = image && (mask || !inMask) ? malloc((size_t)size.right * size.bottom * 4) : NULL;
    if (pixels) {
        PixMapHandle from = GetPortPixMap(image), alphas = mask ? GetPortPixMap(mask) : NULL;
        for (int y = 0; y < size.bottom; y++) {
            const uint8_t *source = (const uint8_t *)GetPixBaseAddr(from) + y * (GetPixRowBytes(from) & 0x3FFF);
            const uint8_t *alpha = alphas && y < maskSize.bottom ? (const uint8_t *)GetPixBaseAddr(alphas) + y * (GetPixRowBytes(alphas) & 0x3FFF) : NULL;
            uint8_t *to = pixels + (size_t)y * size.right * 4;
            for (int x = 0; x < size.right; x++, source += 4, to += 4) {
                // The mask's darkness, of its three colors.
                int opacity = 255;
                if (alphas) opacity = alpha && x < maskSize.right ? 255 - (alpha[x * 4 + 1] + alpha[x * 4 + 2] + alpha[x * 4 + 3]) / 3 : 0;
                for (int i = 0; i < 3; i++) to[i] = (source[i + 1] * opacity + 127) / 255;
                to[3] = opacity;
            }
        }
        CGContextRef context = NewBitmap(pixels, size.right, size.bottom, (size_t)size.right * 4, kCGImageAlphaPremultipliedLast);
        if (context) {
            *outImage = CGBitmapContextCreateImage(context);
            CGContextRelease(context);
        }
        free(pixels);
    }
    if (image) DisposeGWorld(image);
    if (mask) DisposeGWorld(mask);
    return *outImage ? noError : memoryFullError;
}

/// An image of part of a port's pixels, as they are now.
CGImageRef HIToolboxCreateImageOfPort(CGrafPtr port, const Rect *part) {
    Rect to = { 0, 0, part->bottom - part->top, part->right - part->left };
    const RGBColor black = { 0, 0, 0 }, white = { 0xFFFF, 0xFFFF, 0xFFFF };
    GWorldPtr world = NULL;
    CGrafPtr current;
    GDHandle device;
    if (to.right <= 0 || to.bottom <= 0 || NewGWorld(&world, 32, &to, NULL, NULL, 0) != noError || world == NULL) return NULL;
    GetGWorld(&current, &device);
    SetGWorld(world, NULL);
    RGBForeColor(&black);
    RGBBackColor(&white);
    EraseRect(&to);
    CopyBits(GetPortBitMapForCopyBits(port), GetPortBitMapForCopyBits(world), part, &to, 0, NULL);
    SetGWorld(current, device);
    PixMapHandle pixels = GetPortPixMap(world);
    CGContextRef context = NewBitmap(GetPixBaseAddr(pixels), to.right, to.bottom, GetPixRowBytes(pixels) & 0x3FFF, portPixels);
    CGImageRef image = context ? CGBitmapContextCreateImage(context) : NULL;
    if (context) CGContextRelease(context);
    DisposeGWorld(world);
    return image;
}

/// A context that draws in a 32-bit graphics world's pixels, its y upwards
/// from the bottom, for as long as the world lasts.
CGContextRef HIToolboxCreateContextOfWorld(GWorldPtr world) {
    Rect bounds;
    GetPortBounds(world, &bounds);
    PixMapHandle pixels = GetPortPixMap(world);
    return NewBitmap(GetPixBaseAddr(pixels), bounds.right - bounds.left, bounds.bottom - bounds.top, GetPixRowBytes(pixels) & 0x3FFF, portPixels);
}

// MARK: Drawing in part of a port

// Core Graphics drawing in part of a port: a 32-bit world that starts with
// what the port shows there, the context on its pixels, and the pixels as
// they were, to tell what the context drew.
struct HIToolboxPortDrawing {
    GWorldPtr world;
    CGContextRef context;
    uint8_t *before;
    Rect part;
};

/// Begins drawing with Core Graphics in part of a port, given in the port's
/// coordinates. The context's coordinates are the port's, y downwards. NULL
/// for an empty part or with no memory.
struct HIToolboxPortDrawing *HIToolboxBeginDrawingInPort(CGrafPtr port, const Rect *part) {
    Rect to = { 0, 0, part->bottom - part->top, part->right - part->left };
    if (to.right <= 0 || to.bottom <= 0) return NULL;
    struct HIToolboxPortDrawing *drawing = calloc(1, sizeof *drawing);
    if (drawing == NULL) return NULL;
    const RGBColor black = { 0, 0, 0 }, white = { 0xFFFF, 0xFFFF, 0xFFFF };
    CGrafPtr current;
    GDHandle device;
    if (NewGWorld(&drawing->world, 32, &to, NULL, NULL, 0) != noError || drawing->world == NULL) {
        free(drawing);
        return NULL;
    }
    GetGWorld(&current, &device);
    SetGWorld(drawing->world, NULL);
    RGBForeColor(&black);
    RGBBackColor(&white);
    EraseRect(&to);
    CopyBits(GetPortBitMapForCopyBits(port), GetPortBitMapForCopyBits(drawing->world), part, &to, 0, NULL);
    SetGWorld(current, device);
    PixMapHandle pixels = GetPortPixMap(drawing->world);
    size_t rowBytes = GetPixRowBytes(pixels) & 0x3FFF, size = rowBytes * to.bottom;
    drawing->part = *part;
    drawing->before = malloc(size);
    drawing->context = drawing->before ? NewBitmap(GetPixBaseAddr(pixels), to.right, to.bottom, rowBytes, portPixels) : NULL;
    if (drawing->context == NULL) {
        free(drawing->before);
        DisposeGWorld(drawing->world);
        free(drawing);
        return NULL;
    }
    memcpy(drawing->before, GetPixBaseAddr(pixels), size);
    // The port's coordinates, from the part's top left corner downwards.
    CGContextTranslateCTM(drawing->context, -part->left, to.bottom + part->top);
    CGContextScaleCTM(drawing->context, 1, -1);
    return drawing;
}

/// The context of drawing begun in part of a port.
CGContextRef HIToolboxContextOfDrawing(struct HIToolboxPortDrawing *drawing) { return drawing->context; }

/// Ends drawing in part of a port. The smallest rectangle around the pixels
/// the context changed is copied into the port, which must be the current
/// one, so its clip holds and what QuickDraw drew elsewhere in the part
/// meanwhile stays; nothing is copied with no port.
void HIToolboxEndDrawingInPort(struct HIToolboxPortDrawing *drawing, CGrafPtr port) {
    CGContextFlush(drawing->context);
    CGContextRelease(drawing->context);
    PixMapHandle pixels = GetPortPixMap(drawing->world);
    int width = drawing->part.right - drawing->part.left, height = drawing->part.bottom - drawing->part.top;
    size_t rowBytes = GetPixRowBytes(pixels) & 0x3FFF;
    const uint8_t *now = (const uint8_t *)GetPixBaseAddr(pixels);
    int top = height, bottom = 0, left = width, right = 0;
    for (int y = 0; port != NULL && y < height; y++) {
        const uint8_t *row = now + y * rowBytes, *was = drawing->before + y * rowBytes;
        if (memcmp(row, was, (size_t)width * 4) == 0) continue;
        int first = 0, last = width - 1;
        while (memcmp(row + first * 4, was + first * 4, 4) == 0) first++;
        while (memcmp(row + last * 4, was + last * 4, 4) == 0) last--;
        if (y < top) top = y;
        bottom = y + 1;
        if (first < left) left = first;
        if (last + 1 > right) right = last + 1;
    }
    if (top < bottom) {
        Rect from = { top, left, bottom, right };
        Rect to = { drawing->part.top + top, drawing->part.left + left, drawing->part.top + bottom, drawing->part.left + right };
        const RGBColor black = { 0, 0, 0 }, white = { 0xFFFF, 0xFFFF, 0xFFFF };
        RGBColor fore, back;
        GetForeColor(&fore);
        GetBackColor(&back);
        RGBForeColor(&black);
        RGBBackColor(&white);
        CopyBits(GetPortBitMapForCopyBits(drawing->world), GetPortBitMapForCopyBits(port), &from, &to, 0, NULL);
        RGBForeColor(&fore);
        RGBBackColor(&back);
    }
    free(drawing->before);
    DisposeGWorld(drawing->world);
    free(drawing);
}

/// Sets the gray a context fills with: black, or the gray of text that is
/// dimmed.
void HIToolboxSetTextFill(CGContextRef context, Boolean isDimmed) {
    CGFloat gray = isDimmed ? 0.5 : 0;
    CGContextSetRGBFillColor(context, gray, gray, gray, 1);
}

/// Keeps an image once more, or lets go of one.
CGImageRef HIToolboxKeepImage(CGImageRef image) { return CGImageRetain(image); }
void HIToolboxForgetImage(CGImageRef image) { CGImageRelease(image); }
void HIToolboxForgetContext(CGContextRef context) { CGContextRelease(context); }

#endif
