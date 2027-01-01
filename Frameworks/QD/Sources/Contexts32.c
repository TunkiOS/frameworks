// Core Graphics contexts that draw in a port. Graphite has the port and Silica,
// behind our Core Graphics, the context: QD is where both are at hand.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int16_t top, left, bottom, right; } Rect;
typedef struct { uint16_t red, green, blue; } RGBColor;
typedef struct Port *CGrafPtr;
typedef struct Region **RgnHandle;
typedef void *Ref;
typedef int32_t OSStatus;
typedef struct { float x, y, width, height; } CGRect;
typedef struct { float a, b, c, d, tx, ty; } CGAffineTransform;

// QuickDraw's, from Graphite.
extern uint8_t IsValidPort(CGrafPtr port);
extern Rect *GetPortBounds(CGrafPtr port, Rect *bounds);
extern char **GetPortPixMap(CGrafPtr port);
extern Rect *GetPixBounds(char **pixels, Rect *bounds);
extern short GetPixDepth(char **pixels);
extern long GetPixRowBytes(char **pixels);
extern char *GetPixBaseAddr(char **pixels);
extern const void *GetPortBitMapForCopyBits(CGrafPtr port);
extern RgnHandle GetPortClipRegion(CGrafPtr port, RgnHandle clip);
extern RgnHandle GetPortVisibleRegion(CGrafPtr port, RgnHandle visible);
extern void GetGWorld(CGrafPtr *port, void **device);
extern void SetGWorld(CGrafPtr port, void *device);
extern short NewGWorld(CGrafPtr *world, short depth, const Rect *bounds, void *colors, void *device, uint32_t flags);
extern void DisposeGWorld(CGrafPtr world);
extern void EraseRect(const Rect *rect);
extern void ClipRect(const Rect *rect);
extern void SetClip(RgnHandle clip);
extern void SetOrigin(short h, short v);
extern void GetForeColor(RGBColor *color);
extern void GetBackColor(RGBColor *color);
extern void RGBForeColor(const RGBColor *color);
extern void RGBBackColor(const RGBColor *color);
extern void CopyBits(const void *from, const void *to, const Rect *source, const Rect *target, short mode, RgnHandle mask);
extern RgnHandle NewRgn(void);
extern void DisposeRgn(RgnHandle region);
typedef OSStatus (*RectanglesProc)(uint16_t message, RgnHandle region, const Rect *rect, void *data);
extern OSStatus QDRegionToRects(RgnHandle region, int32_t direction, RectanglesProc proc, void *data);

// Core Graphics'.
extern Ref CGColorSpaceCreateDeviceRGB(void);
extern void CGColorSpaceRelease(Ref space);
extern Ref CGBitmapContextCreate(void *data, size_t width, size_t height, size_t bits, size_t rowBytes, Ref space, uint32_t info);
extern void CGContextRelease(Ref context);
extern CGAffineTransform CGContextGetCTM(Ref context);
extern CGAffineTransform CGAffineTransformInvert(CGAffineTransform transform);
extern void CGContextConcatCTM(Ref context, CGAffineTransform transform);
extern void CGContextTranslateCTM(Ref context, float x, float y);
extern void CGContextResetClip(Ref context);
extern void CGContextClipToRects(Ref context, const CGRect *rects, size_t count);

enum { noErr = 0, paramErr = -50, memFullErr = -108, cDepthErr = -157 };
enum { rectanglesMessage = 2, fromTopLeft = 5, srcCopy = 0 };
// A pixel of a 32-bit port: a byte of no meaning, then red, green and blue.
enum { portPixels = 6 | 4 << 12 };

// MARK: Where a port's points are

// A port's point (h, v) is at (h, height - v) in its context, height being
// the port's, whatever its origin. `left` and `bottom` are the port's
// coordinates of the lower left corner of the context's own pixels.
static void Place(Ref context, const Rect *bounds, int left, int bottom) {
    CGContextTranslateCTM(context, -left, bottom - (bounds->bottom - bounds->top));
}

static Ref BitmapContext(void *pixels, int width, int height, long rowBytes) {
    Ref space = CGColorSpaceCreateDeviceRGB();
    Ref context = CGBitmapContextCreate(pixels, width, height, 8, rowBytes, space, portPixels);
    CGColorSpaceRelease(space);
    return context;
}

/// Puts a context's coordinates back to those of its port, as the port's
/// origin is now: what was done to them since is lost.
OSStatus SyncCGContextOriginWithPort(Ref context, CGrafPtr port) {
    if (context == NULL || !IsValidPort(port)) return paramErr;
    Rect bounds;
    GetPortBounds(port, &bounds);
    CGContextConcatCTM(context, CGAffineTransformInvert(CGContextGetCTM(context)));
    Place(context, &bounds, bounds.left, bounds.bottom);
    return noErr;
}

// MARK: Clipping

typedef struct { CGRect *rects; size_t count, room; int height; } Rectangles;

static OSStatus AddRectangle(uint16_t message, RgnHandle region, const Rect *rect, void *data) {
    (void)region;
    Rectangles *all = data;
    if (message != rectanglesMessage) return noErr;
    if (all->count == all->room) {
        size_t room = all->room ? all->room * 2 : 16;
        CGRect *rects = realloc(all->rects, room * sizeof *rects);
        if (rects == NULL) return memFullErr;
        all->rects = rects;
        all->room = room;
    }
    all->rects[all->count++] = (CGRect) { rect->left, all->height - rect->bottom, rect->right - rect->left, rect->bottom - rect->top };
    return noErr;
}

/// Makes a region a context's clip, in place of the one it had.
// QUIRK: the region's point (h, v) is at (h, height - v) in the context, height
// being the rectangle's, wherever the rectangle is; an empty region lets
// nothing through; and a call without one of the three does nothing and
// answers noErr. Observed through the public API on macOS 27.0.1, whose Carbon
// still exports the function; pinned by contexts() in Tests/Load32.c.
OSStatus ClipCGContextToRegion(Ref context, const Rect *portRect, RgnHandle region) {
    if (context == NULL || portRect == NULL || region == NULL) return noErr;
    Rectangles all = { .height = portRect->bottom - portRect->top };
    OSStatus status = QDRegionToRects(region, fromTopLeft, AddRectangle, &all);
    if (status == noErr) {
        const CGRect nothing = { 0, 0, 0, 0 };
        CGContextResetClip(context);
        CGContextClipToRects(context, all.count ? all.rects : &nothing, all.count ? all.count : 1);
    }
    free(all.rects);
    return status;
}

// MARK: Contexts on a port's own pixels

/// Makes a context that draws in a port's pixels, which the caller releases.
/// Only 32-bit ports have pixels Core Graphics draws in.
OSStatus CreateCGContextForPort(CGrafPtr port, Ref *context) {
    if (context == NULL) return paramErr;
    *context = NULL;
    if (!IsValidPort(port)) return paramErr;
    char **pixels = GetPortPixMap(port);
    if (pixels == NULL) return paramErr;
    if (GetPixDepth(pixels) != 32) return cDepthErr;
    Rect bounds, all;
    GetPortBounds(port, &bounds);
    GetPixBounds(pixels, &all);
    // The part of the port that has pixels.
    Rect part = {
        bounds.top > all.top ? bounds.top : all.top, bounds.left > all.left ? bounds.left : all.left,
        bounds.bottom < all.bottom ? bounds.bottom : all.bottom, bounds.right < all.right ? bounds.right : all.right,
    };
    char *base = GetPixBaseAddr(pixels);
    if (base == NULL || part.right <= part.left || part.bottom <= part.top) return paramErr;
    long rowBytes = GetPixRowBytes(pixels) & 0x3FFF;
    base += (part.top - all.top) * rowBytes + (part.left - all.left) * 4;
    Ref made = BitmapContext(base, part.right - part.left, part.bottom - part.top, rowBytes);
    if (made == NULL) return memFullErr;
    Place(made, &bounds, part.left, part.bottom);
    RgnHandle visible = NewRgn();
    OSStatus status = visible ? ClipCGContextToRegion(made, &bounds, GetPortVisibleRegion(port, visible)) : memFullErr;
    if (visible) DisposeRgn(visible);
    if (status != noErr) {
        CGContextRelease(made);
        return status;
    }
    *context = made;
    return noErr;
}

// MARK: Contexts between a beginning and an end

// A context begun in a port draws in a copy of its pixels, which
// QDEndCGContext copies back with CopyBits: so it draws in ports of any depth,
// and only where the port's visible region lets QuickDraw draw.
typedef struct Drawing {
    struct Drawing *next;
    CGrafPtr port, copy;
    Ref context;
    Rect bounds;
} Drawing;

static Drawing *drawings;

static Drawing **DrawingIn(CGrafPtr port) {
    Drawing **found = &drawings;
    while (*found && (*found)->port != port) found = &(*found)->next;
    return found;
}

// Copies all of one port's pixels to another's, in black and white, so that
// the colors stay as they are. The ports' coordinates are the same.
static void CopyPixels(CGrafPtr from, CGrafPtr to, const Rect *bounds) {
    const RGBColor black = { 0, 0, 0 }, white = { 0xFFFF, 0xFFFF, 0xFFFF };
    CGrafPtr port;
    void *device;
    RGBColor front, back;
    RgnHandle clip = NewRgn();
    if (clip == NULL) return;
    GetGWorld(&port, &device);
    SetGWorld(to, NULL);
    GetPortClipRegion(to, clip);
    GetForeColor(&front);
    GetBackColor(&back);
    ClipRect(bounds);
    RGBForeColor(&black);
    RGBBackColor(&white);
    CopyBits(GetPortBitMapForCopyBits(from), GetPortBitMapForCopyBits(to), bounds, bounds, srcCopy, NULL);
    RGBForeColor(&front);
    RGBBackColor(&back);
    SetClip(clip);
    SetGWorld(port, device);
    DisposeRgn(clip);
}

static void Forget(Drawing *drawing) {
    if (drawing->context) CGContextRelease(drawing->context);
    if (drawing->copy) DisposeGWorld(drawing->copy);
    free(drawing);
}

/// Gives a context to draw in a port with, until QDEndCGContext. A port has
/// one at a time.
OSStatus QDBeginCGContext(CGrafPtr port, Ref *context) {
    if (context == NULL) return paramErr;
    *context = NULL;
    if (!IsValidPort(port) || *DrawingIn(port)) return paramErr;
    Drawing *drawing = calloc(1, sizeof *drawing);
    if (drawing == NULL) return memFullErr;
    drawing->port = port;
    GetPortBounds(port, &drawing->bounds);
    const Rect *bounds = &drawing->bounds;
    OSStatus status = NewGWorld(&drawing->copy, 32, bounds, NULL, NULL, 0);
    if (status != noErr || drawing->copy == NULL) {
        drawing->copy = NULL;
        Forget(drawing);
        return status != noErr ? status : memFullErr;
    }
    CGrafPtr current;
    void *device;
    GetGWorld(&current, &device);
    SetGWorld(drawing->copy, NULL);
    EraseRect(bounds);
    SetGWorld(current, device);
    CopyPixels(port, drawing->copy, bounds);
    char **pixels = GetPortPixMap(drawing->copy);
    drawing->context = BitmapContext(GetPixBaseAddr(pixels), bounds->right - bounds->left, bounds->bottom - bounds->top,
                                     GetPixRowBytes(pixels) & 0x3FFF);
    if (drawing->context == NULL) {
        Forget(drawing);
        return memFullErr;
    }
    Place(drawing->context, bounds, bounds->left, bounds->bottom);
    drawing->next = drawings;
    drawings = drawing;
    *context = drawing->context;
    return noErr;
}

/// Ends drawing with the context QDBeginCGContext gave: what it drew is in
/// the port, and the program's reference becomes NULL.
OSStatus QDEndCGContext(CGrafPtr port, Ref *context) {
    if (context == NULL || *context == NULL) return paramErr;
    Drawing **place = DrawingIn(port), *drawing = *place;
    if (drawing == NULL || drawing->context != *context) return paramErr;
    *place = drawing->next;
    // The port's origin may have moved since.
    Rect now;
    GetPortBounds(port, &now);
    CGrafPtr current;
    void *device;
    if (now.left != drawing->bounds.left || now.top != drawing->bounds.top) {
        GetGWorld(&current, &device);
        SetGWorld(drawing->copy, NULL);
        SetOrigin(now.left, now.top);
        SetGWorld(current, device);
        GetPortBounds(drawing->copy, &now);
    } else {
        now = drawing->bounds;
    }
    CopyPixels(drawing->copy, port, &now);
    Forget(drawing);
    *context = NULL;
    return noErr;
}

#endif
