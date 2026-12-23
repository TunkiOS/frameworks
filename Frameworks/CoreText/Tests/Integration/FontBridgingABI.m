// Fonts, font descriptors and font collections cross between Core Text and AppKit by a cast alone. The same program is
// run over the system's two frameworks and over this repository's: what it expects was observed on macOS 27.0.1.
#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>

static int failures;
static void check(BOOL holds, NSString *what) {
    if (!holds) { failures++; printf("FAIL: %s\n", what.UTF8String); }
}
static BOOL near(CGFloat a, CGFloat b) { return fabs(a - b) < 0.01; }

#define NS(font) ((__bridge NSFont *)(font))
#define CT(font) ((__bridge CTFontRef)(font))
#define NSD(descriptor) ((__bridge NSFontDescriptor *)(descriptor))
#define CTD(descriptor) ((__bridge CTFontDescriptorRef)(descriptor))

static void checkFonts(void) {
    CTFontRef made = CTFontCreateWithName(CFSTR("Menlo-Regular"), 14, NULL);
    NSFont *font = [NSFont fontWithName:@"Menlo-Regular" size:14];
    check([NS(made) isKindOfClass:NSFont.class], @"a CTFont is an NSFont");
    check(CFGetTypeID(CT(font)) == CTFontGetTypeID() && CFGetTypeID(made) == CTFontGetTypeID(), @"both have Core Text's type");
    check([font isEqual:NS(made)] && [NS(made) isEqual:font] && CFEqual(made, CT(font)) && CFEqual(CT(font), made), @"they are equal");
    check(![[NSFont fontWithName:@"Menlo-Regular" size:15] isEqual:NS(made)], @"but not at another size");
    check([NS(made).fontName isEqual:@"Menlo-Regular"] && NS(made).pointSize == 14 && near(NS(made).ascender, font.ascender) && near(NS(made).descender, font.descender),
          @"a CTFont answers as an NSFont");
    check(CTFontGetSize(CT(font)) == 14 && [CFBridgingRelease(CTFontCopyPostScriptName(CT(font))) isEqual:@"Menlo-Regular"] && near(CTFontGetAscent(CT(font)), font.ascender),
          @"Core Text takes an NSFont");
    check([[NSFont systemFontOfSize:13] isEqual:CFBridgingRelease(CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 13, NULL))], @"the system's fonts are equal");

    // A font that AppKit has no numbers of its own for.
    CTFontRef palatino = CTFontCreateWithName(CFSTR("Palatino-Italic"), 20, NULL);
    NSFont *named = [NSFont fontWithName:@"Palatino-Italic" size:20], *cast = NS(palatino);
    check(named && [named isEqual:cast], @"an installed font is found by name");
    check([cast.familyName isEqual:@"Palatino"] && near(cast.ascender, 16.455) && near(cast.capHeight, 13.857) && near(cast.xHeight, 9.531) && near(cast.italicAngle, -12) &&
          near(cast.underlinePosition, -2.031) && near(cast.maximumAdvancement.width, 34.424) && !cast.fixedPitch, @"and is measured");
    check(cast.matrix[0] == 20 && cast.matrix[3] == 20 && cast.matrix[1] == 0, @"its matrix has its size");
    NSFont *larger = [cast fontWithSize:30];
    check(larger.pointSize == 30 && [larger.fontName isEqual:@"Palatino-Italic"], @"and it can be made larger");

    CGAffineTransform slant = CGAffineTransformMake(1, 0, 0.3, 2, 0, 0);
    CTFontRef slanted = CTFontCreateWithName(CFSTR("Menlo-Regular"), 10, &slant);
    NSAffineTransformStruct seen = NS(slanted).textTransform.transformStruct;
    check(NS(slanted).pointSize == 20 && seen.m11 == 1 && seen.m21 == 0.3 && seen.m22 == 2, @"a matrix crosses");
    check(![NS(slanted) isEqual:[NSFont fontWithName:@"Menlo-Regular" size:10]] && ![NS(slanted) isEqual:[NSFont fontWithName:@"Menlo-Regular" size:20]], @"and tells fonts apart");
    CGAffineTransform kept = CTFontGetMatrix(CT(NS(slanted)));
    check(CTFontGetSize(CT(NS(slanted))) == 10 && kept.c == slant.c && kept.d == slant.d, @"and is there on the way back");

    check(CTFontCreateForString(CT(font), CFSTR("a"), CFRangeMake(0, 1)) == CT(font), @"a font that will do is given back");
    id copy = CFBridgingRelease(CTFontCreateCopyWithAttributes(CT(font), 20, NULL, NULL));
    check([copy isKindOfClass:NSFont.class] && [copy pointSize] == 20, @"a copy is an NSFont");
    check(CFBridgingRelease(CTFontCopyGraphicsFont(CT(font), NULL)) != nil, @"an NSFont has a graphics font");

    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:cast requiringSecureCoding:YES error:NULL];
    NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    [reader setClass:NSFont.class forClassName:@"NSFont"]; // The system's may be loaded too.
    check([[reader decodeObjectOfClass:NSFont.class forKey:NSKeyedArchiveRootObjectKey] isEqual:cast], @"a CTFont is archived as an NSFont");
}

static void checkDescriptors(void) {
    CTFontDescriptorRef made = CTFontDescriptorCreateWithNameAndSize(CFSTR("Menlo-Regular"), 14);
    NSFontDescriptor *descriptor = [NSFontDescriptor fontDescriptorWithName:@"Menlo-Regular" size:14];
    check([NSD(made) isKindOfClass:NSFontDescriptor.class] && CFGetTypeID(CTD(descriptor)) == CTFontDescriptorGetTypeID(), @"a CTFontDescriptor is an NSFontDescriptor");
    check([descriptor isEqual:NSD(made)] && CFEqual(made, CTD(descriptor)) && descriptor.hash == CFHash(made), @"they are equal");
    check([NSD(made).postscriptName isEqual:@"Menlo-Regular"] && NSD(made).pointSize == 14 && NSD(made).fontAttributes.count == 2, @"it answers as one");
    check([CFBridgingRelease(CTFontDescriptorCopyAttribute(CTD(descriptor), kCTFontNameAttribute)) isEqual:@"Menlo-Regular"], @"Core Text takes an NSFontDescriptor");

    NSFont *font = [NSFont fontWithName:@"Menlo-Regular" size:14];
    check([CFBridgingRelease(CTFontCreateWithFontDescriptor(CTD(font.fontDescriptor), 0, NULL)) isEqual:font], @"a CTFont from an NSFontDescriptor");
    check([[NSFont fontWithDescriptor:NSD(made) size:0] isEqual:font], @"an NSFont from a CTFontDescriptor");
    check([CFBridgingRelease(CTFontCopyFontDescriptor(CT(font))) isKindOfClass:NSFontDescriptor.class], @"a font's descriptor is one");

    NSFontDescriptor *family = [NSFontDescriptor fontDescriptorWithFontAttributes:@{NSFontFamilyAttribute: @"Menlo"}];
    NSArray *found = CFBridgingRelease(CTFontDescriptorCreateMatchingFontDescriptors(CTD(family), NULL));
    BOOL all = found.count == 4;
    for (id each in found) all = all && [each isKindOfClass:NSFontDescriptor.class];
    check(all, @"so are those it finds");

    NSAffineTransform *tripled = [NSAffineTransform transform];
    [tripled scaleBy:3];
    NSData *numbers = CFBridgingRelease(CTFontDescriptorCopyAttribute(CTD([NSFontDescriptor fontDescriptorWithName:@"Menlo-Regular" matrix:tripled]), kCTFontMatrixAttribute));
    CGAffineTransform matrix = CGAffineTransformIdentity;
    if (numbers.length == sizeof matrix) [numbers getBytes:&matrix length:sizeof matrix];
    check(matrix.a == 3 && matrix.d == 3, @"a descriptor's matrix is Core Text's numbers");
}

static void checkCollections(void) {
    NSFontDescriptor *menlo = [NSFontDescriptor fontDescriptorWithFontAttributes:@{NSFontFamilyAttribute: @"Menlo"}];
    id made = CFBridgingRelease(CTFontCollectionCreateWithFontDescriptors((__bridge CFArrayRef)@[menlo], NULL));
    check([made isKindOfClass:NSMutableFontCollection.class], @"a CTFontCollection is an NSMutableFontCollection");
    check([made queryDescriptors].count == 1 && [made matchingDescriptors].count == 4, @"and answers as one");
    NSFontCollection *collection = [NSFontCollection fontCollectionWithDescriptors:@[menlo]];
    check(CFGetTypeID((__bridge CFTypeRef)collection) == CTFontCollectionGetTypeID(), @"an NSFontCollection has Core Text's type");
    check([CFBridgingRelease(CTFontCollectionCreateMatchingFontDescriptors((__bridge CTFontCollectionRef)collection)) count] == 4, @"Core Text takes an NSFontCollection");

    NSMutableFontCollection *mutable = [collection mutableCopy];
    CTFontCollectionSetQueryDescriptors((__bridge CTMutableFontCollectionRef)mutable, (__bridge CFArrayRef)@[[NSFont fontWithName:@"Helvetica" size:12].fontDescriptor]);
    check(mutable.queryDescriptors.count == 1 && [mutable.queryDescriptors[0].postscriptName isEqual:@"Helvetica"], @"AppKit sees what Core Text changes");
    mutable.queryDescriptors = @[menlo, menlo];
    check([CFBridgingRelease(CTFontCollectionCopyQueryDescriptors((__bridge CTFontCollectionRef)mutable)) count] == 2, @"and the other way round");
    check([CFBridgingRelease(CTFontCollectionCreateFromAvailableFonts(NULL)) matchingDescriptors].count > 50, @"a collection of every font has them");
}

static void checkText(void) {
    NSFont *font = [NSFont fontWithName:@"Palatino-Italic" size:20];
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.firstLineHeadIndent = 33;
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:@"a日" attributes:@{NSFontAttributeName: font, NSParagraphStyleAttributeName: style}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)string);
    NSArray *runs = (__bridge NSArray *)CTLineGetGlyphRuns(line);
    check(runs.count == 2, @"two fonts, two runs");
    for (id run in runs) {
        NSFont *used = ((__bridge NSDictionary *)CTRunGetAttributes((__bridge CTRunRef)run))[NSFontAttributeName];
        check([used isKindOfClass:NSFont.class] && used.pointSize == 20, @"a run's font is an NSFont");
        if (run == runs[0]) check(used == font, @"and the one it was given, if it will do");
    }
    CTFramesetterRef setter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef)string);
    CTFrameRef frame = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), CGPathCreateWithRect(CGRectMake(0, 0, 300, 100), NULL), NULL);
    CGPoint origin = CGPointZero;
    CTFrameGetLineOrigins(frame, CFRangeMake(0, 1), &origin);
    check(origin.x == 33, @"an NSParagraphStyle is followed");

    // Paragraph styles and tabs aren't bridged.
    id plain = CFBridgingRelease(CTParagraphStyleCreate(NULL, 0)), tab = CFBridgingRelease(CTTextTabCreate(kCTTextAlignmentLeft, 10, NULL));
    check(![plain isKindOfClass:NSParagraphStyle.class] && CFGetTypeID((__bridge CFTypeRef)style) != CTParagraphStyleGetTypeID(), @"a CTParagraphStyle isn't an NSParagraphStyle");
    check(![tab isKindOfClass:NSTextTab.class], @"nor a CTTextTab an NSTextTab");
}

int main(void) {
    setbuf(stdout, NULL);
    @autoreleasepool {
        checkFonts();
        checkDescriptors();
        checkCollections();
        checkText();
    }
    if (failures) { printf("%d font bridging checks failed\n", failures); return 1; }
    printf("Font bridging tests passed\n");
    return 0;
}
