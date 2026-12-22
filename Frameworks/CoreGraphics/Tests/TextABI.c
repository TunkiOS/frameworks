// Fonts and the drawing of glyphs and text, against the system's library or this one: what is
// expected was observed of the system's on macOS 27.0.1.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int failures;
#define CHECK(condition) do { if (!(condition)) { failures++; printf("TextABI.c:%d: %s\n", __LINE__, #condition); } } while (0)

enum { width = 200, height = 100 };

static CGContextRef context(void) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef made = CGBitmapContextCreate(NULL, width, height, 8, width * 4, space, kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    CGContextSetRGBFillColor(made, 0, 0, 0, 1);
    return made;
}

/// Whether what is drawn reaches from one column to another, within a pixel; nothing is if the first is past the second.
static bool covers(CGContextRef drawn, int first, int last) {
    const unsigned char *pixels = CGBitmapContextGetData(drawn);
    int left = width, right = -1;
    for (int y = 0; y < height; y++)
        for (int x = 0; x < width; x++)
            if (pixels[(y * width + x) * 4 + 3] > 100) { left = x < left ? x : left; right = x > right ? x : right; }
    bool isRight = first > last ? right < 0 : abs(left - first) <= 1 && abs(right - last) <= 1;
    if (!isRight) printf("covers %d to %d, not %d to %d\n", left, right, first, last);
    return isRight;
}

/// The same for rows, from the bottom.
static bool rises(CGContextRef drawn, int first, int last) {
    const unsigned char *pixels = CGBitmapContextGetData(drawn);
    int bottom = height, top = -1;
    for (int y = 0; y < height; y++)
        for (int x = 0; x < width; x++)
            if (pixels[((height - 1 - y) * width + x) * 4 + 3] > 100) { bottom = y < bottom ? y : bottom; top = y > top ? y : top; }
    bool isRight = abs(bottom - first) <= 1 && abs(top - last) <= 1;
    if (!isRight) printf("rises from %d to %d, not %d to %d\n", bottom, top, first, last);
    return isRight;
}

static bool isAt(CGContextRef drawn, double x, double y) {
    CGPoint place = CGContextGetTextPosition(drawn);
    bool isRight = fabs(place.x - x) < 0.001 && fabs(place.y - y) < 0.001;
    if (!isRight) printf("at %g, %g and not %g, %g\n", place.x, place.y, x, y);
    return isRight;
}

static bool isNamed(CFStringRef name, const char *expected) {
    char text[256] = "none";
    if (name) { CFStringGetCString(name, text, sizeof text, kCFStringEncodingUTF8); CFRelease(name); }
    if (strcmp(text, expected)) printf("%s, not %s\n", text, expected);
    return !strcmp(text, expected);
}

static CGFontRef named(CFStringRef name) { return CGFontCreateWithFontName(name); }

static CGFontRef opened(const char *path) {
    CGDataProviderRef provider = CGDataProviderCreateWithFilename(path);
    CGFontRef font = CGFontCreateWithDataProvider(provider);
    CGDataProviderRelease(provider);
    return font;
}

#define FILES "/System/Library/Fonts/Supplemental/"

static void checkNames(void) {
    struct { CFStringRef name; const char *expected; } names[] = {
        {CFSTR("Helvetica"), "Helvetica"}, {CFSTR("Helvetica-Bold"), "Helvetica-Bold"}, {CFSTR("Helvetica Bold"), "Helvetica-Bold"},
        {CFSTR("helvetica-bold"), "Helvetica-Bold"}, {CFSTR("Times New Roman"), "TimesNewRomanPSMT"}, {CFSTR("Menlo"), "Menlo-Regular"},
        {CFSTR("Menlo Regular"), "Menlo-Regular"}, {CFSTR("Avenir Next"), "AvenirNext-Regular"}, {CFSTR("AvenirNext-BoldItalic"), "AvenirNext-BoldItalic"},
        {CFSTR("Futura"), "Futura-Medium"}, {CFSTR("Courier New"), "CourierNewPSMT"}, {CFSTR("Noteworthy"), "Noteworthy-Light"},
        {CFSTR("Skia Bold"), "Skia-Regular_Bold"}, {CFSTR("Times"), "Times-Roman"},
    };
    for (size_t index = 0; index < sizeof names / sizeof *names; index++) {
        CGFontRef font = named(names[index].name);
        CHECK(isNamed(CGFontCopyPostScriptName(font), names[index].expected));
        CGFontRelease(font);
    }
    CHECK(!named(CFSTR("No Such Font")) && !named(CFSTR("")));
}

static void checkMeasures(void) {
    struct { const char *path, *full; int glyphs, units, ascent, descent, leading, capital, small; CGRect box; double stem; } fonts[] = {
        {FILES "Georgia.ttf", "Georgia", 1134, 2048, 1878, -449, 0, 1419, 986, {{-1004, -621}, {4683, 2822}}, 0},
        {FILES "Skia.ttf", "Skia Regular", 591, 2048, 1591, -457, 0, 1357, 1036, {{-1024, -803}, {3789, 2699}}, 0},
        {FILES "STIXGeneral.otf", "STIXGeneral-Regular", 3302, 1000, 1055, -455, 0, 662, 450, {{-970, -443}, {2970, 1466}}, 66},
        {FILES "Futura.ttc", "Futura Medium", 429, 2048, 2127, -532, 61, 1559, 988, {{-1074, -591}, {3781, 2755}}, 0},
    };
    for (size_t index = 0; index < sizeof fonts / sizeof *fonts; index++) {
        CGFontRef font = opened(fonts[index].path);
        CHECK(font && CFGetTypeID(font) == CGFontGetTypeID());
        CHECK(isNamed(CGFontCopyFullName(font), fonts[index].full));
        CHECK(CGFontGetNumberOfGlyphs(font) == (size_t)fonts[index].glyphs && CGFontGetUnitsPerEm(font) == fonts[index].units);
        CHECK(CGFontGetAscent(font) == fonts[index].ascent && CGFontGetDescent(font) == fonts[index].descent && CGFontGetLeading(font) == fonts[index].leading);
        CHECK(CGFontGetCapHeight(font) == fonts[index].capital && CGFontGetXHeight(font) == fonts[index].small);
        CHECK(CGRectEqualToRect(CGFontGetFontBBox(font), fonts[index].box));
        CHECK(CGFontGetStemV(font) == fonts[index].stem && CGFontGetItalicAngle(font) == 0);
        CGFontRelease(font);
    }
    CGFontRef leaning = opened(FILES "Georgia Italic.ttf");
    CHECK(CGFontGetItalicAngle(leaning) < -5);
    CGFontRelease(leaning);
    CFDataRef junk = CFDataCreate(NULL, (const UInt8 *)"not a font", 10);
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(junk);
    CHECK(!CGFontCreateWithDataProvider(provider));
    CGDataProviderRelease(provider);
    CFRelease(junk);
}

static void checkGlyphs(void) {
    CGFontRef georgia = opened(FILES "Georgia.ttf"), stix = opened(FILES "STIXGeneral.otf");
    CGGlyph glyphs[] = {0, 3, 36, 60000};
    int advances[4];
    CGRect boxes[4];
    CHECK(CGFontGetGlyphAdvances(georgia, glyphs, 4, advances));
    CHECK(advances[0] == 2048 && advances[1] == 494 && advances[2] == 1374 && advances[3] == 0);
    CHECK(CGFontGetGlyphBBoxes(georgia, glyphs, 4, boxes));
    CHECK(CGRectEqualToRect(boxes[0], CGRectMake(256, 0, 1536, 1536)) && CGRectEqualToRect(boxes[1], CGRectZero));
    CHECK(CGRectEqualToRect(boxes[2], CGRectMake(-41, 0, 1462, 1439)) && CGRectEqualToRect(boxes[3], CGRectZero));
    CHECK(CGFontGetGlyphAdvances(stix, glyphs, 3, advances) && advances[0] == 250 && advances[1] == 408 && advances[2] == 667);
    CHECK(CGFontGetGlyphBBoxes(stix, glyphs, 3, boxes));
    CHECK(CGRectEqualToRect(boxes[1], CGRectMake(77, 431, 254, 245)) && CGRectEqualToRect(boxes[2], CGRectMake(28, -14, 605, 690)));
    CHECK(isNamed(CGFontCopyGlyphNameForGlyph(georgia, 36), "A") && isNamed(CGFontCopyGlyphNameForGlyph(georgia, 0), ".notdef"));
    CHECK(isNamed(CGFontCopyGlyphNameForGlyph(stix, 3), "quotedbl") && isNamed(CGFontCopyGlyphNameForGlyph(stix, 36), "C"));
    CHECK(!CGFontCopyGlyphNameForGlyph(georgia, 60000));
    CHECK(CGFontGetGlyphWithGlyphName(georgia, CFSTR("eacute")) == 112 && CGFontGetGlyphWithGlyphName(stix, CFSTR("eacute")) == 169);
    CHECK(CGFontGetGlyphWithGlyphName(georgia, CFSTR("nope")) == 0 && CGFontGetGlyphWithGlyphName(georgia, CFSTR("uni0041")) == 0);

    CFArrayRef tags = CGFontCopyTableTags(stix);
    CHECK(CFArrayGetCount(tags) == 13);
    CHECK((uintptr_t)CFArrayGetValueAtIndex(tags, 0) == 'CFF ' && (uintptr_t)CFArrayGetValueAtIndex(tags, 12) == 'post');
    CFRelease(tags);
    CFDataRef table = CGFontCopyTableForTag(stix, 'head');
    CHECK(table && CFDataGetLength(table) == 54);
    CFRelease(table);
    CHECK(!CGFontCopyTableForTag(stix, 'nope'));
    CGFontRelease(georgia);
    CGFontRelease(stix);
}

static CGFontRef varied(CGFontRef font, CFStringRef axis, double value) {
    CFNumberRef number = CFNumberCreate(NULL, kCFNumberDoubleType, &value);
    CFDictionaryRef values = CFDictionaryCreate(NULL, (const void **)&axis, (const void **)&number, 1, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CGFontRef made = CGFontCreateCopyWithVariations(font, values);
    CFRelease(values);
    CFRelease(number);
    return made;
}

static double variation(CGFontRef font, CFStringRef axis) {
    double value = -1;
    CFDictionaryRef values = CGFontCopyVariations(font);
    if (values) { CFNumberGetValue(CFDictionaryGetValue(values, axis), kCFNumberDoubleType, &value); CFRelease(values); }
    return value;
}

static void checkVariations(void) {
    CGFontRef skia = opened(FILES "Skia.ttf"), georgia = opened(FILES "Georgia.ttf");
    CFArrayRef axes = CGFontCopyVariationAxes(skia);
    CHECK(axes && CFArrayGetCount(axes) == 2);
    CFDictionaryRef axis = CFArrayGetValueAtIndex(axes, 0);
    double end = 0;
    CHECK(CFEqual(CFDictionaryGetValue(axis, kCGFontVariationAxisName), CFSTR("Weight")));
    CHECK(CFNumberGetValue(CFDictionaryGetValue(axis, kCGFontVariationAxisMaxValue), kCFNumberDoubleType, &end) && end == 3.1999);
    CFRelease(axes);
    CHECK(variation(skia, CFSTR("Weight")) == 1);
    CGFontRef bold = varied(skia, CFSTR("Weight"), 2);
    CHECK(variation(bold, CFSTR("Weight")) == 2 && variation(bold, CFSTR("Width")) == 1);
    CHECK(isNamed(CGFontCopyPostScriptName(bold), "Skia-Regular_wght20000_wdth"));
    CGFontRef wide = varied(bold, CFSTR("Width"), 1.25), part = varied(skia, CFSTR("Weight"), 1.7), past = varied(skia, CFSTR("Weight"), 99);
    CHECK(isNamed(CGFontCopyPostScriptName(wide), "Skia-Regular_wght20000_wdth14000") && isNamed(CGFontCopyPostScriptName(part), "Skia-Regular_wght1B333_wdth"));
    CHECK(isNamed(CGFontCopyFullName(part), "Skia Weight 1.7 Width 1") && isNamed(CGFontCopyFullName(bold), "Skia Weight 2 Width 1"));
    CGFontRef light = varied(skia, CFSTR("Weight"), 0.48);
    CHECK(isNamed(CGFontCopyPostScriptName(light), "Skia-Regular_Light") && isNamed(CGFontCopyFullName(light), "Skia Light"));
    CGFontRelease(light);
    CHECK(isNamed(CGFontCopyPostScriptName(past), "Skia-Regular_wght630000_wdth"));
    // An axis goes by the name people see, not its tag.
    CGFontRef same = varied(skia, CFSTR("wght"), 2), fixed = varied(georgia, CFSTR("Weight"), 2);
    CHECK(variation(same, CFSTR("Weight")) == 1);
    CHECK(fixed == georgia && !CGFontCopyVariations(georgia) && !CGFontCopyVariationAxes(georgia));
    CGFontRef fonts[] = {skia, georgia, bold, wide, part, past, same, fixed};
    for (int index = 0; index < 8; index++) CGFontRelease(fonts[index]);
}

static void checkNone(void) {
    CHECK(!CGFontRetain(NULL) && !CGFontGetNumberOfGlyphs(NULL) && !CGFontGetUnitsPerEm(NULL) && !CGFontCopyPostScriptName(NULL) && !CGFontCopyTableTags(NULL));
    CGGlyph glyph = 0;
    int advance = 0;
    CHECK(!CGFontGetGlyphAdvances(NULL, &glyph, 1, &advance) && !CGFontGetGlyphWithGlyphName(NULL, CFSTR("A")));
    CHECK(CGAffineTransformIsIdentity(CGContextGetTextMatrix(NULL)));
}

static void checkState(void) {
    CGContextRef drawn = context();
    CHECK(CGAffineTransformIsIdentity(CGContextGetTextMatrix(drawn)));
    CGContextSetTextMatrix(drawn, CGAffineTransformMake(2, 0, 0, 2, 5, 6));
    CHECK(isAt(drawn, 5, 6));
    CGContextSetTextPosition(drawn, 10, 20);
    CHECK(CGAffineTransformEqualToTransform(CGContextGetTextMatrix(drawn), CGAffineTransformMake(2, 0, 0, 2, 10, 20)));
    // The matrix isn't a part of what is saved.
    CGContextSaveGState(drawn);
    CGContextSetTextMatrix(drawn, CGAffineTransformIdentity);
    CGContextSetTextPosition(drawn, 1, 2);
    CGContextRestoreGState(drawn);
    CHECK(CGAffineTransformEqualToTransform(CGContextGetTextMatrix(drawn), CGAffineTransformMake(1, 0, 0, 1, 1, 2)));
    CGContextRelease(drawn);
}

static CGFontRef helvetica;
static const CGGlyph letters[] = {43, 43, 43};

/// A context to draw Helvetica's H in, from a place.
static CGContextRef ready(double scale) {
    CGContextRef made = context();
    CGContextSetFont(made, helvetica);
    CGContextSetFontSize(made, 20);
    CGContextSetTextMatrix(made, CGAffineTransformMakeScale(scale, scale));
    CGContextSetTextPosition(made, 10, 20);
    return made;
}

static void checkGlyphDrawing(void) {
    CHECK(CGFontGetGlyphWithGlyphName(helvetica, CFSTR("H")) == letters[0]);
    CGContextRef drawn = ready(1);
    CGContextMoveToPoint(drawn, 3, 4);
    CGContextShowGlyphs(drawn, letters, 3);
    CHECK(covers(drawn, 11, 51) && rises(drawn, 20, 34) && isAt(drawn, 53.3301, 20));
    CHECK(CGPointEqualToPoint(CGContextGetPathCurrentPoint(drawn), CGPointMake(3, 4)));
    CGContextRelease(drawn);

    drawn = ready(1);
    CGContextSetCharacterSpacing(drawn, 5);
    CGContextShowGlyphs(drawn, letters, 3);
    CHECK(covers(drawn, 11, 61) && isAt(drawn, 68.3301, 20));
    CGContextRelease(drawn);

    drawn = ready(2);
    CGContextSetCharacterSpacing(drawn, 5);
    CGContextShowGlyphs(drawn, letters, 2);
    CHECK(covers(drawn, 13, 73) && rises(drawn, 20, 48) && isAt(drawn, 87.7734, 20));
    CGContextRelease(drawn);

    const CGPoint places[] = {{0, 0}, {30, 10}};
    drawn = ready(2);
    CGContextShowGlyphsAtPositions(drawn, letters, places, 2);
    CHECK(covers(drawn, 13, 95) && rises(drawn, 20, 68) && isAt(drawn, 10, 20));
    CGContextRelease(drawn);

    // The matrix doesn't turn the advances.
    const CGSize advances[] = {{30, 0}, {30, 10}};
    drawn = ready(2);
    CGContextSetCharacterSpacing(drawn, 5);
    CGContextShowGlyphsWithAdvances(drawn, letters, advances, 2);
    CHECK(covers(drawn, 13, 65) && isAt(drawn, 70, 30));
    CGContextRelease(drawn);

    drawn = ready(1);
    CGContextTranslateCTM(drawn, 50, 10);
    CGContextShowGlyphsAtPoint(drawn, 30, 40, letters, 1);
    CHECK(covers(drawn, 81, 92) && rises(drawn, 50, 64) && isAt(drawn, 44.4434, 40));
    CGContextRelease(drawn);
}

static void checkFontState(void) {
    // A size may be set first, is saved, and is 0 until then.
    CGContextRef drawn = context();
    CGContextSetFont(drawn, helvetica);
    CGContextShowGlyphs(drawn, letters, 2);
    CHECK(covers(drawn, 1, 0) && isAt(drawn, 0, 0));
    CGContextRelease(drawn);
    drawn = context();
    CGContextSetFontSize(drawn, 20);
    CGContextShowGlyphs(drawn, letters, 2);
    CHECK(covers(drawn, 1, 0) && isAt(drawn, 0, 0));
    CGContextSetFont(drawn, helvetica);
    CGContextSaveGState(drawn);
    CGContextSetFontSize(drawn, 40);
    CGContextSetCharacterSpacing(drawn, 9);
    CGContextRestoreGState(drawn);
    CGContextSetTextPosition(drawn, 10, 20);
    CGContextShowGlyphs(drawn, letters, 1);
    CHECK(covers(drawn, 11, 22) && isAt(drawn, 24.4434, 20));
    CGContextSetFont(drawn, NULL);
    CGContextShowGlyphs(drawn, letters, 1);
    CHECK(covers(drawn, 11, 22) && isAt(drawn, 24.4434, 20));
    CGContextRelease(drawn);
}

static void checkModes(void) {
    // What each mode covers, and what filling everything then does.
    struct { CGTextDrawingMode mode; int left, right, first, last; } modes[] = {
        {kCGTextFill, 11, 36, 0, 199}, {kCGTextStroke, 11, 37, 0, 199}, {kCGTextFillStroke, 11, 37, 0, 199}, {kCGTextInvisible, 1, 0, 0, 199},
        {kCGTextFillClip, 11, 36, 11, 37}, {kCGTextStrokeClip, 11, 37, 11, 37}, {kCGTextFillStrokeClip, 11, 37, 11, 37}, {kCGTextClip, 1, 0, 11, 37},
        {(CGTextDrawingMode)99, 1, 0, 0, 199},
    };
    for (size_t index = 0; index < sizeof modes / sizeof *modes; index++) {
        CGContextRef drawn = ready(1);
        CGContextSetTextDrawingMode(drawn, modes[index].mode);
        CGContextShowGlyphs(drawn, letters, 2);
        CHECK(covers(drawn, modes[index].left, modes[index].right) && isAt(drawn, 38.8867, 20));
        CGContextFillRect(drawn, CGRectMake(0, 0, width, height));
        CHECK(covers(drawn, modes[index].first, modes[index].last));
        CGContextRelease(drawn);
    }
    // Clipping to two letters in turn leaves nothing.
    CGContextRef drawn = ready(1);
    CGContextSetTextDrawingMode(drawn, kCGTextClip);
    CGContextShowGlyphs(drawn, letters, 1);
    CGContextShowGlyphs(drawn, letters, 1);
    CGContextFillRect(drawn, CGRectMake(0, 0, width, height));
    CHECK(covers(drawn, 1, 0));
    CGContextRelease(drawn);
}

static void checkText(void) {
    CGContextRef drawn = context();
    CGContextSelectFont(drawn, "Helvetica", 20, kCGEncodingMacRoman);
    CGContextShowTextAtPoint(drawn, 10, 20, "HH", 2);
    CHECK(covers(drawn, 11, 36) && isAt(drawn, 38.8867, 20));
    // An e and an E with accents, and two characters there are no glyphs for.
    CGContextShowTextAtPoint(drawn, 10, 20, "\x8e\xe9\t\x01", 4);
    CHECK(isAt(drawn, 59.8145, 20));
    // The currency sign and a mathematical symbol, which has no glyph either.
    CGContextShowTextAtPoint(drawn, 0, 0, "\xdb", 1);
    CHECK(isAt(drawn, 1139 * 20 / 2048.0, 0));
    CGContextShowTextAtPoint(drawn, 0, 0, "\xb2", 1);
    CHECK(isAt(drawn, 1298 * 20 / 2048.0, 0));
    // A font of another kind isn't for text.
    CGContextSetFont(drawn, helvetica);
    CGContextShowTextAtPoint(drawn, 10, 20, "HH", 2);
    CHECK(isAt(drawn, 10, 20));
    CGContextSelectFont(drawn, "No Such Font", 20, kCGEncodingMacRoman);
    CGContextShowTextAtPoint(drawn, 10, 20, "HH", 2);
    CHECK(isAt(drawn, 10, 20));
    // The bytes are glyphs.
    CGContextSelectFont(drawn, "Helvetica", 20, kCGEncodingFontSpecific);
    CGContextShowTextAtPoint(drawn, 30, 40, "H", 1);
    CHECK(isAt(drawn, 41.123, 40));
    CGContextRelease(drawn);
}

int main(void) {
    helvetica = named(CFSTR("Helvetica"));
    checkNames();
    checkMeasures();
    checkGlyphs();
    checkVariations();
    checkNone();
    checkState();
    checkGlyphDrawing();
    checkFontState();
    checkModes();
    checkText();
    CGFontRelease(helvetica);
    printf(failures ? "CoreGraphics text ABI: %d failures\n" : "CoreGraphics text ABI passed\n", failures);
    return failures != 0;
}
