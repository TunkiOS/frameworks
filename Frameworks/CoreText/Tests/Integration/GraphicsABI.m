// Core Text drawing through Core Graphics: the system's two, or this repository's. It is told by two programs
// from this one file, so what is checked is true of both. Only C functions are called, as this repository's
// Core Graphics has no Swift ones.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { failures++; printf("GraphicsABI.m:%d: %s\n", __LINE__, #condition); } } while (0)

enum { width = 200, height = 100 };

static CGContextRef context(void) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef made = CGBitmapContextCreate(NULL, width, height, 8, width * 4, space, kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    CGContextSetRGBFillColor(made, 0, 0, 0, 1);
    return made;
}

/// Whether there is something in a pixel, counted from the bottom.
static bool isInked(CGContextRef drawn, int x, int y) {
    return ((const unsigned char *)CGBitmapContextGetData(drawn))[((height - 1 - y) * width + x) * 4 + 3] > 100;
}

/// Whether what is drawn in some rows is from one column to another, within a pixel; nothing if the first is past the last.
static bool covers(CGContextRef drawn, NSRange rows, int first, int last) {
    int left = width, right = -1;
    for (int y = (int)rows.location; y < (int)NSMaxRange(rows); y++)
        for (int x = 0; x < width; x++)
            if (isInked(drawn, x, y)) { left = MIN(left, x); right = MAX(right, x); }
    bool isRight = first > last ? right < 0 : abs(left - first) <= 1 && abs(right - last) <= 1;
    if (!isRight) printf("covers %d to %d, not %d to %d\n", left, right, first, last);
    return isRight;
}

static bool isAt(CGContextRef drawn, double x, double y) {
    CGPoint place = CGContextGetTextPosition(drawn);
    bool isRight = fabs(place.x - x) < 0.01 && fabs(place.y - y) < 0.01;
    if (!isRight) printf("at %g, %g and not %g, %g\n", place.x, place.y, x, y);
    return isRight;
}

static const NSRange everywhere = {0, height};

static CTFontRef helvetica;

static CFAttributedStringRef string(NSString *text, NSDictionary *more) CF_RETURNS_RETAINED {
    NSMutableDictionary *attributes = [@{(id)kCTFontAttributeName: (__bridge id)helvetica} mutableCopy];
    [attributes addEntriesFromDictionary:more ?: @{}];
    return (__bridge_retained CFAttributedStringRef)[[NSAttributedString alloc] initWithString:text attributes:attributes];
}

static CTLineRef line(NSString *text, NSDictionary *more) CF_RETURNS_RETAINED {
    CFAttributedStringRef made = string(text, more);
    CTLineRef line = CTLineCreateWithAttributedString(made);
    CFRelease(made);
    return line;
}

static void checkLines(void) {
    CTLineRef letters = line(@"HH", nil);
    CGContextRef drawn = context();
    CGContextSetTextPosition(drawn, 10, 20);
    CTLineDraw(letters, drawn);
    CHECK(covers(drawn, everywhere, 11, 36) && covers(drawn, NSMakeRange(0, 19), 1, 0) && covers(drawn, NSMakeRange(36, 64), 1, 0));
    // The next line goes on from it.
    CHECK(isAt(drawn, 38.8867, 20));
    CTLineDraw(letters, drawn);
    CHECK(covers(drawn, everywhere, 11, 65) && isAt(drawn, 67.7734, 20));
    CGContextRelease(drawn);

    drawn = context();
    CGContextSetTextMatrix(drawn, CGAffineTransformMakeScale(2, 2));
    CGContextSetTextPosition(drawn, 10, 20);
    CTLineDraw(letters, drawn);
    CHECK(covers(drawn, everywhere, 13, 49) && isInked(drawn, 15, 46) && isAt(drawn, 38.8867, 20));
    CGRect bounds = CTLineGetImageBounds(letters, drawn);
    CHECK(fabs(bounds.origin.x - 40.459) < 0.01 && bounds.origin.y == 20 && fabs(bounds.size.width - 25.83) < 0.01);
    CGContextRelease(drawn);

    // A run leaves the position.
    drawn = context();
    CGContextSetTextPosition(drawn, 10, 20);
    CTRunDraw(CFArrayGetValueAtIndex(CTLineGetGlyphRuns(letters), 0), drawn, CFRangeMake(1, 1));
    CHECK(covers(drawn, everywhere, 26, 36) && isAt(drawn, 10, 20));
    CGContextRelease(drawn);

    // What is behind and under text goes where it does.
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGColorRef red = CGColorCreate(space, (CGFloat[]){1, 0, 0, 1});
    CTLineRef marked = line(@"HH", @{(id)kCTBackgroundColorAttributeName: (__bridge id)red, (id)kCTUnderlineStyleAttributeName: @(kCTUnderlineStyleSingle)});
    drawn = context();
    CGContextSetTextPosition(drawn, 10, 20);
    CTLineDraw(marked, drawn);
    CHECK(covers(drawn, everywhere, 10, 38) && isInked(drawn, 24, 32) && !isInked(drawn, 24, 2));
    CGContextRelease(drawn);
    CFRelease(marked);
    CGColorRelease(red);
    CGColorSpaceRelease(space);
    CFRelease(letters);
}

static void checkGlyphs(void) {
    CGGlyph letters[] = {0, 0};
    CHECK(CTFontGetGlyphsForCharacters(helvetica, (const UniChar[]){'H', 'H'}, letters, 2));
    CGContextRef drawn = context();
    CGContextSetTextPosition(drawn, 20, 20);
    CTFontDrawGlyphs(helvetica, letters, (const CGPoint[]){{0, 0}, {30, 10}}, 2, drawn);
    CHECK(covers(drawn, NSMakeRange(20, 8), 21, 32) && covers(drawn, NSMakeRange(36, 8), 51, 62) && isAt(drawn, 20, 20));
    CGContextRelease(drawn);
    CGPathRef path = CTFontCreatePathForGlyph(helvetica, letters[0], &(CGAffineTransform){1, 0, 0, 1, 100, 0});
    CGRect box = CGPathGetPathBoundingBox(path);
    CHECK(box.origin.x > 100 && box.origin.x < 103 && box.size.height > 13 && box.size.height < 16);
    CGPathRelease(path);
}

static void checkFrames(void) {
    CFAttributedStringRef text = string(@"H\nHH\nHHH", nil);
    CTFramesetterRef setter = CTFramesetterCreateWithAttributedString(text);
    CGPathRef shape = CGPathCreateWithRect(CGRectMake(20, 10, 150, 80), NULL);
    CTFrameRef frame = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), shape, NULL);
    CGPoint places[3];
    CHECK(CFArrayGetCount(CTFrameGetLines(frame)) == 3);
    CTFrameGetLineOrigins(frame, CFRangeMake(0, 3), places);
    CGContextRef drawn = context();
    CTFrameDraw(frame, drawn);
    // Each line is by itself, as long as it is.
    const int ends[] = {32, 46, 61};
    for (int index = 0; index < 3; index++) {
        CHECK(covers(drawn, NSMakeRange((NSUInteger)(10 + places[index].y + 3), 8), 21, ends[index]));
        CHECK(covers(drawn, NSMakeRange((NSUInteger)(10 + places[index].y - 3), 2), 1, 0));
    }
    CHECK(isAt(drawn, 63.33, 10 + places[2].y));
    CGContextRelease(drawn);
    CFRelease(frame);
    CGPathRelease(shape);
    CFRelease(setter);
    CFRelease(text);
}

static bool isSame(CFStringRef one CF_CONSUMED, CFStringRef other CF_CONSUMED) {
    bool isSame = one && other && CFEqual(one, other);
    if (!isSame) NSLog(@"%@ and %@", one, other);
    if (one) CFRelease(one);
    if (other) CFRelease(other);
    return isSame;
}

static CGFontRef opened(const char *path) CF_RETURNS_RETAINED {
    CGDataProviderRef provider = CGDataProviderCreateWithFilename(path);
    CGFontRef font = CGFontCreateWithDataProvider(provider);
    CGDataProviderRelease(provider);
    return font;
}

static void checkFonts(void) {
    CGFontRef graphics = CTFontCopyGraphicsFont(helvetica, NULL);
    CHECK(graphics && CFGetTypeID(graphics) == CGFontGetTypeID());
    CHECK(isSame(CGFontCopyPostScriptName(graphics), CTFontCopyPostScriptName(helvetica)));
    CTFontRef back = CTFontCreateWithGraphicsFont(graphics, 30, NULL, NULL);
    CHECK(isSame(CTFontCopyPostScriptName(back), CTFontCopyPostScriptName(helvetica)) && CTFontGetSize(back) == 30);
    CHECK(fabs(CTFontGetAscent(back) - 30.0 * CGFontGetAscent(graphics) / CGFontGetUnitsPerEm(graphics)) < 0.01);
    CFRelease(back);

    // Both have the same glyphs, and draw them in the same places.
    CGGlyph letter = CGFontGetGlyphWithGlyphName(graphics, CFSTR("H")), same;
    CHECK(CTFontGetGlyphsForCharacters(helvetica, (const UniChar[]){'H'}, &same, 1) && letter == same);
    CGContextRef drawn = context();
    CGContextSetFont(drawn, graphics);
    CGContextSetFontSize(drawn, 20);
    CGContextSetTextPosition(drawn, 10, 20);
    CGContextShowGlyphsAtPositions(drawn, &letter, &CGPointZero, 1);
    CHECK(covers(drawn, everywhere, 11, 22));
    CGContextRelease(drawn);
    CGFontRelease(graphics);

    // A font keeps its place on its axes both ways.
    CGFontRef skia = opened("/System/Library/Fonts/Supplemental/Skia.ttf");
    CGFontRef heavy = CGFontCreateCopyWithVariations(skia, (__bridge CFDictionaryRef)@{@"Weight": @2});
    CTFontRef text = CTFontCreateWithGraphicsFont(heavy, 20, NULL, NULL);
    CFDictionaryRef places = CTFontCopyVariation(text);
    CHECK(places && [((__bridge NSDictionary *)places)[@((int)'wght')] doubleValue] == 2);
    if (places) CFRelease(places);
    CGFontRef again = CTFontCopyGraphicsFont(text, NULL);
    CHECK(isSame(CGFontCopyPostScriptName(again), CGFontCopyPostScriptName(heavy)));
    CGFontRelease(again);
    CFRelease(text);
    CGFontRelease(heavy);
    CGFontRelease(skia);

    CGFontRef georgia = opened("/System/Library/Fonts/Supplemental/Georgia.ttf");
    CHECK(CTFontManagerRegisterGraphicsFont(georgia, NULL));
    CHECK(CTFontManagerUnregisterGraphicsFont(georgia, NULL));
    CGFontRelease(georgia);
}

/// Whether a function is in the library the program was made to use.
static bool isIn(void *function, const char *folder) {
    Dl_info info;
    return dladdr(function, &info) && strncmp(info.dli_fname, folder, strlen(folder)) == 0;
}

int main(int count, char **arguments) {
    @autoreleasepool {
        if (count != 2) { puts("usage: GraphicsABI <folder of the libraries>"); return 2; }
        CHECK(isIn((void *)CGContextSetTextPosition, arguments[1]) && isIn((void *)CTLineDraw, arguments[1]));
        helvetica = CTFontCreateWithName(CFSTR("Helvetica"), 20, NULL);
        checkLines();
        checkGlyphs();
        checkFrames();
        checkFonts();
        CFRelease(helvetica);
    }
    if (failures) printf("Core Text over Core Graphics: %d failures\n", failures);
    else puts("Core Text over Core Graphics passed");
    return failures != 0;
}
