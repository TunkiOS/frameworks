// Fonts and font descriptors cross between Core Text and UIKit by a cast alone. The same program is run on Mac Catalyst
// over the system's two frameworks and over this repository's: what it expects was observed on macOS 27.0.1.
#import <CoreText/CoreText.h>
#import <UIKit/UIKit.h>

static int failures;
static void check(BOOL holds, NSString *what) {
    if (!holds) { failures++; printf("FAIL: %s\n", what.UTF8String); }
}
static BOOL near(CGFloat a, CGFloat b) { return fabs(a - b) < 0.01; }

#define UI(font) ((__bridge UIFont *)(font))
#define CT(font) ((__bridge CTFontRef)(font))
#define UID(descriptor) ((__bridge UIFontDescriptor *)(descriptor))
#define CTD(descriptor) ((__bridge CTFontDescriptorRef)(descriptor))

static void checkFonts(void) {
    CTFontRef made = CTFontCreateWithName(CFSTR("Menlo-Regular"), 14, NULL);
    UIFont *font = [UIFont fontWithName:@"Menlo-Regular" size:14];
    check([UI(made) isKindOfClass:UIFont.class], @"a CTFont is a UIFont");
    check(CFGetTypeID(CT(font)) == CTFontGetTypeID() && CFGetTypeID(made) == CTFontGetTypeID(), @"both have Core Text's type");
    check([font isEqual:UI(made)] && [UI(made) isEqual:font] && CFEqual(made, CT(font)) && CFEqual(CT(font), made), @"they are equal");
    check(![[UIFont fontWithName:@"Menlo-Regular" size:15] isEqual:UI(made)], @"but not at another size");
    check([UI(made).fontName isEqual:@"Menlo-Regular"] && UI(made).pointSize == 14 && near(UI(made).ascender, font.ascender) && near(UI(made).descender, font.descender),
          @"a CTFont answers as a UIFont");
    check(CTFontGetSize(CT(font)) == 14 && [CFBridgingRelease(CTFontCopyPostScriptName(CT(font))) isEqual:@"Menlo-Regular"] && near(CTFontGetAscent(CT(font)), font.ascender),
          @"Core Text takes a UIFont");
    check([[UIFont systemFontOfSize:17] isEqual:CFBridgingRelease(CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 17, NULL))], @"the system's fonts are equal");

    CTFontRef palatino = CTFontCreateWithName(CFSTR("Palatino-Italic"), 20, NULL);
    UIFont *named = [UIFont fontWithName:@"Palatino-Italic" size:20], *cast = UI(palatino);
    check(named && [named isEqual:cast], @"an installed font is found by name");
    check([cast.familyName isEqual:@"Palatino"] && near(cast.capHeight, CTFontGetCapHeight(palatino)) && near(cast.xHeight, CTFontGetXHeight(palatino)), @"and is measured");
    UIFont *larger = [cast fontWithSize:30];
    check(larger.pointSize == 30 && [larger.fontName isEqual:@"Palatino-Italic"], @"and it can be made larger");

    check(CTFontCreateForString(CT(font), CFSTR("a"), CFRangeMake(0, 1)) == CT(font), @"a font that will do is given back");
    id copy = CFBridgingRelease(CTFontCreateCopyWithAttributes(CT(font), 20, NULL, NULL));
    check([copy isKindOfClass:UIFont.class] && [copy pointSize] == 20, @"a copy is a UIFont");
    check(CFBridgingRelease(CTFontCopyGraphicsFont(CT(font), NULL)) != nil, @"a UIFont has a graphics font");
}

static void checkSystemFonts(void) {
    UIFont *regular = [UIFont systemFontOfSize:17], *bold = [UIFont boldSystemFontOfSize:17], *mono = [UIFont monospacedSystemFontOfSize:17 weight:UIFontWeightRegular];
    CGFloat wide = [@"Hamburg" sizeWithAttributes:@{NSFontAttributeName: bold}].width, narrow = [@"Hamburg" sizeWithAttributes:@{NSFontAttributeName: regular}].width;
    check(wide > narrow, @"bold text is wider");
    check(CTFontGetSymbolicTraits(CT(bold)) & kCTFontTraitBold, @"Core Text sees a bold UIFont is bold");
    CGFloat i = [@"iiii" sizeWithAttributes:@{NSFontAttributeName: mono}].width, m = [@"MMMM" sizeWithAttributes:@{NSFontAttributeName: mono}].width;
    check(i > 0 && near(i, m), @"the monospaced font's letters are as wide as each other");
    check(CTFontGetSymbolicTraits(CT(mono)) & kCTFontTraitMonoSpace, @"and Core Text sees it");
}

static void checkDescriptors(void) {
    CTFontDescriptorRef made = CTFontDescriptorCreateWithNameAndSize(CFSTR("Menlo-Regular"), 14);
    UIFontDescriptor *descriptor = [UIFontDescriptor fontDescriptorWithName:@"Menlo-Regular" size:14];
    check([UID(made) isKindOfClass:UIFontDescriptor.class] && CFGetTypeID(CTD(descriptor)) == CTFontDescriptorGetTypeID(), @"a CTFontDescriptor is a UIFontDescriptor");
    check([descriptor isEqual:UID(made)] && CFEqual(made, CTD(descriptor)), @"they are equal");
    check([UID(made).postscriptName isEqual:@"Menlo-Regular"] && UID(made).pointSize == 14 && UID(made).fontAttributes.count == 2, @"it answers as one");
    check([CFBridgingRelease(CTFontDescriptorCopyAttribute(CTD(descriptor), kCTFontNameAttribute)) isEqual:@"Menlo-Regular"], @"Core Text takes a UIFontDescriptor");

    UIFont *font = [UIFont fontWithName:@"Menlo-Regular" size:14];
    check([CFBridgingRelease(CTFontCreateWithFontDescriptor(CTD(font.fontDescriptor), 0, NULL)) isEqual:font], @"a CTFont from a UIFontDescriptor");
    check([[UIFont fontWithDescriptor:UID(made) size:0] isEqual:font], @"a UIFont from a CTFontDescriptor");
    check([CFBridgingRelease(CTFontCopyFontDescriptor(CT(font))) isKindOfClass:UIFontDescriptor.class], @"a font's descriptor is one");

    UIFontDescriptor *family = [UIFontDescriptor fontDescriptorWithFontAttributes:@{UIFontDescriptorFamilyAttribute: @"Menlo"}];
    NSArray *found = CFBridgingRelease(CTFontDescriptorCreateMatchingFontDescriptors(CTD(family), NULL));
    BOOL all = found.count == 4;
    for (id each in found) all = all && [each isKindOfClass:UIFontDescriptor.class];
    check(all, @"so are those it finds");
}

static BOOL hasInk(NSAttributedString *string, CGSize size) {
    CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray();
    size_t width = (size_t)ceil(size.width), height = (size_t)ceil(size.height);
    NSMutableData *pixels = [NSMutableData dataWithLength:width * height];
    CGContextRef context = CGBitmapContextCreate(pixels.mutableBytes, width, height, 8, width, gray, (CGBitmapInfo)kCGImageAlphaNone);
    CGColorSpaceRelease(gray);
    UIGraphicsPushContext(context);
    [string drawAtPoint:CGPointZero];
    UIGraphicsPopContext();
    CGContextRelease(context);
    const uint8_t *bytes = pixels.bytes;
    for (size_t at = 0; at < pixels.length; at++) if (bytes[at] > 128) return YES;
    return NO;
}

static void checkText(void) {
    UIFont *font = [UIFont fontWithName:@"Palatino-Italic" size:20];
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.firstLineHeadIndent = 33;
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:@"a日" attributes:@{NSFontAttributeName: font, NSParagraphStyleAttributeName: style}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)string);
    NSArray *runs = (__bridge NSArray *)CTLineGetGlyphRuns(line);
    check(runs.count == 2, @"two fonts, two runs");
    for (id run in runs) {
        UIFont *used = ((__bridge NSDictionary *)CTRunGetAttributes((__bridge CTRunRef)run))[NSFontAttributeName];
        check([used isKindOfClass:UIFont.class] && used.pointSize == 20, @"a run's font is a UIFont");
        if (run == runs[0]) check(used == font, @"and the one it was given, if it will do");
    }
    CTFramesetterRef setter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef)string);
    CTFrameRef frame = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), CGPathCreateWithRect(CGRectMake(0, 0, 300, 100), NULL), NULL);
    CGPoint origin = CGPointZero;
    CTFrameGetLineOrigins(frame, CFRangeMake(0, 1), &origin);
    check(origin.x == 33, @"an NSParagraphStyle is followed");

    NSAttributedString *plain = [[NSAttributedString alloc] initWithString:@"Hamburg" attributes:@{NSFontAttributeName: font, NSForegroundColorAttributeName: UIColor.whiteColor}];
    CTLineRef same = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)plain);
    check(near(plain.size.width, CTLineGetTypographicBounds(same, NULL, NULL, NULL)), @"UIKit measures a string as Core Text does");
    check(hasInk(plain, plain.size), @"and draws it");
}

int main(void) {
    setbuf(stdout, NULL);
    @autoreleasepool {
        checkFonts();
        checkSystemFonts();
        checkDescriptors();
        checkText();
    }
    if (failures) { printf("%d font bridging checks failed\n", failures); return 1; }
    printf("Font bridging tests passed\n");
    return 0;
}
