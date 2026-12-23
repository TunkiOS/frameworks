// Writes, reads and describes images through ImageIO's C functions. Every expectation was recorded with the system's own library on macOS
// 27.0, on which this program passes too.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>

// The program uses Core Graphics itself, which nobody has to name to the linker this way.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");

static int failures, checks;
#define CHECK(...) do { checks++; if (!(__VA_ARGS__)) { failures++; printf("line %d failed: %s\n", __LINE__, #__VA_ARGS__); } } while (0)
/// Compares two objects, and shows the first when they differ.
#define SAME(a, ...) do { checks++; id value = (a), wanted = (__VA_ARGS__); if (value != wanted && ![value isEqual:wanted]) { failures++; printf("line %d failed: %s is %s\n", __LINE__, #a, [[value description] UTF8String]); } } while (0)
#define KEY(name) ((__bridge NSString *)(name))
#define DICTIONARY(...) ((__bridge CFDictionaryRef)(__VA_ARGS__))

static NSString *const PNG = @"public.png", *const JPEG = @"public.jpeg", *const GIF = @"com.compuserve.gif", *const TIFF = @"public.tiff",
                *const BMP = @"com.microsoft.bmp", *const ICO = @"com.microsoft.ico", *const ICNS = @"com.apple.icns";

typedef NS_ENUM(NSInteger, Kind) { Clear, Opaque, Gray };

/// An image whose colors change with the place: opaque, gray, or with a half clear and a clear column.
static CGImageRef Make(size_t width, size_t height, Kind kind) CF_RETURNS_RETAINED;
static CGImageRef Make(size_t width, size_t height, Kind kind) {
    size_t channels = kind == Gray ? 1 : 4;
    NSMutableData *data = [NSMutableData dataWithLength:width * height * channels];
    for (size_t y = 0; y < height; y++) {
        for (size_t x = 0; x < width; x++) {
            UInt8 *pixel = (UInt8 *)data.mutableBytes + (y * width + x) * channels;
            if (kind == Gray) { pixel[0] = (UInt8)(x * 40 + y * 10); continue; }
            int alpha = kind == Clear && x < 2 ? (x ? 0 : 128) : 255;
            pixel[0] = (UInt8)((x * 60 % 256) * alpha / 255);
            pixel[1] = (UInt8)((y * 60 % 256) * alpha / 255);
            pixel[2] = (UInt8)(200 * alpha / 255);
            pixel[3] = (UInt8)alpha;
        }
    }
    CGColorSpaceRef space = kind == Gray ? CGColorSpaceCreateDeviceGray() : CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    CGBitmapInfo info = (CGBitmapInfo)(kind == Gray ? kCGImageAlphaNone : kind == Clear ? kCGImageAlphaPremultipliedLast : kCGImageAlphaNoneSkipLast);
    CGImageRef image = CGImageCreate(width, height, 8, channels * 8, width * channels, space, info, provider, NULL, false, kCGRenderingIntentDefault);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return image;
}

/// The file with images that share their properties; nil when it can't be written.
static NSData *Encode(NSArray *images, NSString *type, NSDictionary *properties, NSDictionary *common) {
    NSMutableData *data = [NSMutableData data];
    CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, (__bridge CFStringRef)type, images.count, NULL);
    if (!destination) return nil;
    if (common) CGImageDestinationSetProperties(destination, DICTIONARY(common));
    for (id image in images) CGImageDestinationAddImage(destination, (__bridge CGImageRef)image, DICTIONARY(properties));
    BOOL done = CGImageDestinationFinalize(destination);
    CFRelease(destination);
    return done ? data : nil;
}
static NSData *EncodeOne(size_t width, size_t height, Kind kind, NSString *type, NSDictionary *properties) {
    return Encode(@[CFBridgingRelease(Make(width, height, kind))], type, properties, nil);
}
static id Source(NSData *data) { return CFBridgingRelease(CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL)); }
#define SOURCE(object) ((__bridge CGImageSourceRef)(object))
static NSDictionary *Properties(NSData *data, size_t index) { return CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(SOURCE(Source(data)), index, NULL)); }
static id Image(NSData *data, size_t index, NSDictionary *options) { return CFBridgingRelease(CGImageSourceCreateImageAtIndex(SOURCE(Source(data)), index, DICTIONARY(options))); }
#define IMAGE(object) ((__bridge CGImageRef)(object))
static NSData *Pixels(id image) { return CFBridgingRelease(CGDataProviderCopyData(CGImageGetDataProvider(IMAGE(image)))); }
/// "width x height, bits of a channel, bits of a pixel, bytes of a row, layout".
static NSString *Layout(id image) {
    CGImageRef ref = IMAGE(image);
    return image ? [NSString stringWithFormat:@"%zux%zu %zu %zu %zu %x", CGImageGetWidth(ref), CGImageGetHeight(ref), CGImageGetBitsPerComponent(ref),
                                              CGImageGetBitsPerPixel(ref), CGImageGetBytesPerRow(ref), CGImageGetBitmapInfo(ref)] : nil;
}
static NSString *SpaceName(id image) { return CFBridgingRelease(CGColorSpaceCopyName(CGImageGetColorSpace(IMAGE(image)))); }
static BOOL Near(NSData *first, NSData *second, int most) {
    if (first.length != second.length) return NO;
    for (NSUInteger at = 0; at < first.length; at++) if (abs(((const UInt8 *)first.bytes)[at] - ((const UInt8 *)second.bytes)[at]) > most) return NO;
    return YES;
}

// MARK: - Sources and destinations

static void TestTypes(void) {
    NSArray *read = CFBridgingRelease(CGImageSourceCopyTypeIdentifiers()), *written = CFBridgingRelease(CGImageDestinationCopyTypeIdentifiers());
    for (NSString *type in @[PNG, JPEG, GIF, TIFF, BMP, ICO, ICNS]) CHECK([read containsObject:type] && [written containsObject:type]);
    CHECK([read containsObject:@"com.microsoft.cur"] && ![written containsObject:@"com.microsoft.cur"]);
    SAME(CFBridgingRelease(CFCopyTypeIDDescription(CGImageSourceGetTypeID())), @"CGImageSource");
    SAME(CFBridgingRelease(CFCopyTypeIDDescription(CGImageDestinationGetTypeID())), @"CGImageDestination");
    SAME(CFBridgingRelease(CFCopyTypeIDDescription(CGImageMetadataGetTypeID())), @"CGImageMetadata");
    SAME(CFBridgingRelease(CFCopyTypeIDDescription(CGImageMetadataTagGetTypeID())), @"CGImageMetadataTag");
    id source = Source(NSData.data);
    CHECK(CFGetTypeID((__bridge CFTypeRef)source) == CGImageSourceGetTypeID());
    CHECK([[source description] hasPrefix:@"<CGImageSource: 0x"]);
}

static void TestRoundTrips(void) {
    // The pixels of a file, and the layout of an image, for each type.
    struct { NSString *__unsafe_unretained type; size_t side; NSString *__unsafe_unretained clear, *__unsafe_unretained opaque, *__unsafe_unretained gray; } cases[] = {
        {PNG, 4, @"4x4 8 32 16 3", @"4x4 8 32 16 5", @"4x4 8 8 4 0"}, {JPEG, 4, @"4x4 8 32 16 5", @"4x4 8 32 16 5", @"4x4 8 8 4 0"},
        {GIF, 4, @"4x4 8 32 16 3", @"4x4 8 32 16 5", @"4x4 8 32 16 5"}, {TIFF, 4, @"4x4 8 32 16 1", @"4x4 8 32 16 5", @"4x4 8 8 4 0"},
        {BMP, 4, @"4x4 8 32 16 4003", @"4x4 8 32 16 4005", nil}, {ICNS, 16, @"16x16 8 32 64 4003", @"16x16 8 32 64 4003", @"16x16 8 32 64 4003"},
    };
    for (size_t at = 0; at < sizeof cases / sizeof *cases; at++) {
        size_t side = cases[at].side;
        NSArray *layouts = cases[at].gray ? @[cases[at].clear, cases[at].opaque, cases[at].gray] : @[cases[at].clear, cases[at].opaque];
        for (Kind kind = Clear; kind < (Kind)layouts.count; kind++) {
            NSData *data = EncodeOne(side, side, kind, cases[at].type, nil);
            id source = Source(data), image = Image(data, 0, nil);
            SAME(KEY(CGImageSourceGetType(SOURCE(source))), cases[at].type);
            CHECK(CGImageSourceGetCount(SOURCE(source)) == 1 && CGImageSourceGetPrimaryImageIndex(SOURCE(source)) == 0);
            CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusComplete);
            CHECK(CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusComplete);
            CHECK(CGImageSourceGetStatusAtIndex(SOURCE(source), 9) == kCGImageStatusInvalidData);
            CHECK(!Image(data, 9, nil) && !Properties(data, 9));
            SAME(Layout(image), layouts[kind]);
            SAME(SpaceName(image), KEY([layouts[kind] hasSuffix:@" 0"] ? kCGColorSpaceGenericGrayGamma2_2 : kCGColorSpaceSRGB));
            CHECK(CGImageGetRenderingIntent(IMAGE(image)) == kCGRenderingIntentPerceptual && CGImageGetShouldInterpolate(IMAGE(image)));
            SAME(((__bridge_transfer NSDictionary *)CGImageSourceCopyProperties(SOURCE(source), NULL))[KEY(kCGImagePropertyFileSize)], @(data.length));
            NSDictionary *properties = Properties(data, 0);
            SAME(properties[KEY(kCGImagePropertyPixelWidth)], @(side));
            SAME(properties[KEY(kCGImagePropertyColorModel)], [layouts[kind] hasSuffix:@" 0"] ? KEY(kCGImagePropertyColorModelGray) : KEY(kCGImagePropertyColorModelRGB));
            // Formats that lose nothing give opaque pixels back.
            if (kind == Opaque && cases[at].type != JPEG && cases[at].type != ICNS) SAME(Pixels(image), Pixels(CFBridgingRelease(Make(side, side, Opaque))));
        }
    }
    // A half clear pixel: a premultiplied one is divided by its alpha, but in TIFF.
    const UInt8 *pixels = Pixels(Image(EncodeOne(4, 3, Clear, PNG, nil), 0, nil)).bytes;
    CHECK(pixels[2] == 199 && pixels[3] == 128 && pixels[7] == 0);
    pixels = Pixels(Image(EncodeOne(4, 3, Clear, TIFF, nil), 0, nil)).bytes;
    CHECK(pixels[2] == 100 && pixels[3] == 128);
    SAME(Properties(EncodeOne(4, 3, Clear, PNG, nil), 0)[KEY(kCGImagePropertyHasAlpha)], @YES);
    SAME(Properties(EncodeOne(4, 3, Opaque, PNG, nil), 0)[KEY(kCGImagePropertyHasAlpha)], nil);
    // An icon has a size that icons have.
    SAME(Layout(Image(EncodeOne(16, 16, Clear, ICO, nil), 0, nil)), @"16x16 8 32 64 3");
}

static void TestColors(void) {
    // Colors of no device in particular are taken for sRGB; others keep their profile, where a format has room for it.
    for (NSString *type in @[PNG, JPEG, TIFF, GIF, BMP]) {
        CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceDisplayP3);
        CGContextRef context = CGBitmapContextCreate(NULL, 4, 3, 8, 0, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        NSData *data = Encode(@[CFBridgingRelease(CGBitmapContextCreateImage(context))], type, nil, nil);
        BOOL keeps = type == PNG || type == JPEG || type == TIFF;
        SAME(SpaceName(Image(data, 0, nil)), KEY(keeps ? kCGColorSpaceDisplayP3 : kCGColorSpaceSRGB));
        if (keeps) SAME(Properties(data, 0)[KEY(kCGImagePropertyProfileName)], @"Display P3");
        CGColorSpaceRelease(space);
        CGContextRelease(context);
    }
    CGColorSpaceRef device = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 4, 3, 8, 0, device, kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little);
    CGContextSetRGBFillColor(context, 1, 0, 0, 1);
    CGContextFillRect(context, CGRectMake(0, 0, 2, 3));
    NSData *data = Encode(@[CFBridgingRelease(CGBitmapContextCreateImage(context))], PNG, nil, nil);
    const UInt8 *pixels = Pixels(Image(data, 0, nil)).bytes;
    CHECK(pixels[0] == 255 && pixels[1] == 0 && pixels[2] == 0 && pixels[3] == 255 && pixels[11] == 0);
    NSDictionary *properties = Properties(data, 0);
    SAME(properties[KEY(kCGImagePropertyProfileName)], @"sRGB IEC61966-2.1");
    SAME(properties[KEY(kCGImagePropertyExifDictionary)][KEY(kCGImagePropertyExifColorSpace)], nil);
    SAME(Properties(EncodeOne(4, 3, Opaque, PNG, nil), 0)[KEY(kCGImagePropertyExifDictionary)][KEY(kCGImagePropertyExifColorSpace)], @1);
    // A PNG that says it is sRGB is said to have that gamma and these colors.
    NSDictionary *png = properties[KEY(kCGImagePropertyPNGDictionary)];
    SAME(png[KEY(kCGImagePropertyPNGGamma)], @0.45455);
    double colors[] = {0.3127, 0.329, 0.64, 0.33, 0.3, 0.6, 0.15, 0.06};
    NSArray *read = png[KEY(kCGImagePropertyPNGChromaticities)];
    CHECK(read.count == 8);
    for (NSUInteger at = 0; at < read.count; at++) CHECK(fabs([read[at] doubleValue] - colors[at]) < 1e-9);
    CGColorSpaceRelease(device);
    CGContextRelease(context);
    // Sixteen bits.
    UInt16 wide[] = {0, 0x1234, 0x8000, 0xffff};
    NSData *numbers = [NSData dataWithBytes:wide length:sizeof wide];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)numbers);
    CGColorSpaceRef gray = CGColorSpaceCreateWithName(kCGColorSpaceGenericGrayGamma2_2);
    id image = CFBridgingRelease(CGImageCreate(4, 1, 16, 16, 8, gray, (CGBitmapInfo)kCGImageByteOrder16Little, provider, NULL, false, kCGRenderingIntentDefault));
    for (NSString *type in @[PNG, TIFF]) {
        id read = Image(Encode(@[image], type, nil, nil), 0, nil);
        SAME(Layout(read), @"4x1 16 16 8 1000");
        SAME(Pixels(read), numbers);
    }
    SAME(Layout(Image(Encode(@[image], JPEG, nil, nil), 0, nil)), @"4x1 8 8 4 0");
    CGDataProviderRelease(provider);
    CGColorSpaceRelease(gray);
}

static void TestDamage(void) {
    struct { NSData *__unsafe_unretained data; int status; } cases[] = {
        {NSData.data, kCGImageStatusUnexpectedEOF}, {[@"none" dataUsingEncoding:NSUTF8StringEncoding], kCGImageStatusUnexpectedEOF},
        {[@"garbage that is no image at all" dataUsingEncoding:NSUTF8StringEncoding], kCGImageStatusUnknownType},
    };
    for (size_t at = 0; at < 3; at++) {
        id source = Source(cases[at].data);
        CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusInvalidData && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == cases[at].status);
        CHECK(CGImageSourceGetCount(SOURCE(source)) == 0 && !CGImageSourceGetType(SOURCE(source)));
        CHECK(!CFBridgingRelease(CGImageSourceCopyProperties(SOURCE(source), NULL)));
    }
    CHECK(!CFBridgingRelease(CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent/a.png"], NULL)));
    // A file that was cut off is complete when no more is to come, and has the pixels that are there.
    for (NSString *type in @[PNG, JPEG, BMP]) {
        NSData *data = EncodeOne(40, 30, Opaque, type, nil), *part = [data subdataWithRange:NSMakeRange(0, data.length - 20)];
        id source = Source(part);
        CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusComplete && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusComplete);
        SAME(Properties(part, 0)[KEY(kCGImagePropertyPixelWidth)], @40);
        CHECK(CGImageGetWidth(IMAGE(Image(part, 0, nil))) == 40);
    }
    // One that ends before the pixels has an image without anything.
    NSData *start = [EncodeOne(40, 30, Opaque, PNG, nil) subdataWithRange:NSMakeRange(0, 40)];
    CHECK(CGImageSourceGetCount(SOURCE(Source(start))) == 1);
    SAME(Properties(start, 0), @{});
    CHECK(!Image(start, 0, nil));
}

static void TestIncremental(void) {
    NSData *data = EncodeOne(40, 30, Opaque, PNG, nil);
    id source = CFBridgingRelease(CGImageSourceCreateIncremental(NULL));
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusInvalidData && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusUnexpectedEOF);
    void (^give)(NSUInteger, BOOL) = ^(NSUInteger count, BOOL isAll) {
        CGImageSourceUpdateData(SOURCE(source), (__bridge CFDataRef)[data subdataWithRange:NSMakeRange(0, count)], isAll);
    };
    give(0, NO);
    CHECK(CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusReadingHeader);
    give(5, NO);
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusInvalidData && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusUnknownType);
    CHECK(CGImageSourceGetCount(SOURCE(source)) == 0 && !CGImageSourceGetType(SOURCE(source)));
    give(10, NO);
    SAME(KEY(CGImageSourceGetType(SOURCE(source))), PNG);
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusIncomplete && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusIncomplete);
    CHECK(CGImageSourceGetCount(SOURCE(source)) == 1);
    SAME(CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(SOURCE(source), 0, NULL)), @{});
    // All of the pixels, but not the end of the file: there is no knowing until the image was made.
    give(data.length - 1, NO);
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusIncomplete && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusIncomplete);
    give(data.length, YES);
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusComplete && CGImageSourceGetStatusAtIndex(SOURCE(source), 0) == kCGImageStatusComplete);
    SAME(Pixels(CFBridgingRelease(CGImageSourceCreateImageAtIndex(SOURCE(source), 0, NULL))), Pixels(CFBridgingRelease(Make(40, 30, Opaque))));
    CGImageSourceRemoveCacheAtIndex(SOURCE(source), 0);
    CHECK(CFBridgingRelease(CGImageSourceCreateImageAtIndex(SOURCE(source), 0, NULL)) != nil);
    // The same from providers.
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    source = CFBridgingRelease(CGImageSourceCreateIncremental(NULL));
    CGImageSourceUpdateDataProvider(SOURCE(source), provider, true);
    CHECK(CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusComplete);
    CHECK(CFBridgingRelease(CGImageSourceCreateImageAtIndex(SOURCE(source), 0, NULL)) != nil);
    source = CFBridgingRelease(CGImageSourceCreateWithDataProvider(provider, NULL));
    SAME(KEY(CGImageSourceGetType(SOURCE(source))), PNG);
    CGDataProviderRelease(provider);
}

/// The callback of a consumer that adds the bytes to data.
static size_t AppendBytes(void *info, const void *bytes, size_t count) {
    [(__bridge NSMutableData *)info appendBytes:bytes length:count];
    return count;
}

static void TestDestinations(void) {
    CGImageRef image = Make(4, 3, Opaque);
    NSMutableData *data = [NSMutableData dataWithBytes:"old" length:3];
    CFMutableDataRef target = (__bridge CFMutableDataRef)data;
    CGImageDestinationRef destination = CGImageDestinationCreateWithData(target, (__bridge CFStringRef)PNG, 1, NULL);
    CHECK(CFGetTypeID(destination) == CGImageDestinationGetTypeID());
    CHECK(data.length == 0 && !CGImageDestinationFinalize(destination));
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(CGImageDestinationFinalize(destination) && data.length > 0);
    CFRelease(destination);
    // More images than were announced spoil it, fewer don't.
    destination = CGImageDestinationCreateWithData(target, (__bridge CFStringRef)PNG, 1, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(!CGImageDestinationFinalize(destination) && data.length == 0);
    CFRelease(destination);
    destination = CGImageDestinationCreateWithData(target, (__bridge CFStringRef)GIF, 3, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(CGImageDestinationFinalize(destination) && CGImageSourceGetCount(SOURCE(Source(data))) == 1);
    CFRelease(destination);
    CHECK(!CGImageDestinationCreateWithData(target, CFSTR("foo.bar"), 1, NULL));
    CHECK(!CGImageDestinationCreateWithData(target, (__bridge CFStringRef)JPEG, 2, NULL));
    CHECK(!CGImageDestinationCreateWithData(target, (__bridge CFStringRef)BMP, 2, NULL));
    CHECK(!CGImageDestinationCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent/a.png"], (__bridge CFStringRef)PNG, 1, NULL));
    // A file, which is there at the end only.
    NSURL *url = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingString:@".png"]]];
    destination = CGImageDestinationCreateWithURL((__bridge CFURLRef)url, (__bridge CFStringRef)PNG, 1, NULL);
    CHECK(![NSFileManager.defaultManager fileExistsAtPath:url.path]);
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(CGImageDestinationFinalize(destination));
    CFRelease(destination);
    id source = CFBridgingRelease(CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL));
    SAME(KEY(CGImageSourceGetType(SOURCE(source))), PNG);
    [NSFileManager.defaultManager removeItemAtURL:url error:NULL];
    // A consumer, which gets the bytes in its callback.
    NSMutableData *consumed = [NSMutableData data];
    CGDataConsumerCallbacks callbacks = {.putBytes = AppendBytes};
    CGDataConsumerRef consumer = CGDataConsumerCreate((__bridge void *)consumed, &callbacks);
    destination = CGImageDestinationCreateWithDataConsumer(consumer, (__bridge CFStringRef)PNG, 1, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(CGImageDestinationFinalize(destination));
    CFRelease(destination);
    CGDataConsumerRelease(consumer);
    SAME(Pixels(Image(consumed, 0, nil)), Pixels((__bridge id)image));
    CGImageRelease(image);
}

static void TestOptions(void) {
    NSDictionary *(^quality)(double) = ^(double value) { return @{KEY(kCGImageDestinationLossyCompressionQuality): @(value)}; };
    NSUInteger low = EncodeOne(40, 30, Opaque, JPEG, quality(0.1)).length, high = EncodeOne(40, 30, Opaque, JPEG, quality(1)).length;
    NSUInteger usual = EncodeOne(40, 30, Opaque, JPEG, nil).length;
    CHECK(low < usual && usual < high && EncodeOne(40, 30, Opaque, JPEG, quality(2)).length == high);
    // What is clear gets a color in a format without alpha.
    CGColorRef red = CGColorCreateGenericRGB(1, 0, 0, 1);
    id image = CFBridgingRelease(CGBitmapContextCreateImage((CGContextRef)CFAutorelease(CGBitmapContextCreate(NULL, 16, 16, 8, 0, (CGColorSpaceRef)CFAutorelease(CGColorSpaceCreateWithName(kCGColorSpaceSRGB)), (CGBitmapInfo)kCGImageAlphaPremultipliedLast))));
    const UInt8 *pixels = Pixels(Image(Encode(@[image], JPEG, nil, nil), 0, nil)).bytes;
    CHECK(pixels[0] > 250 && pixels[1] > 250 && pixels[2] > 250);
    NSData *colored = Encode(@[image], JPEG, @{KEY(kCGImageDestinationBackgroundColor): (__bridge id)red}, nil);
    pixels = Pixels(Image(colored, 0, nil)).bytes;
    CHECK(pixels[0] > 240 && pixels[1] < 50 && pixels[2] < 50);
    CGColorRelease(red);
    // The longer side gets this size, whether it was longer or shorter.
    SAME(Layout(Image(EncodeOne(40, 30, Opaque, PNG, @{KEY(kCGImageDestinationImageMaxPixelSize): @10}), 0, nil)), @"10x7 8 32 40 5");
    SAME(Layout(Image(EncodeOne(4, 3, Opaque, PNG, @{KEY(kCGImageDestinationImageMaxPixelSize): @10}), 0, nil)), @"10x7 8 32 40 5");
    // Compressions of TIFF; those that are none for this are left out.
    for (NSNumber *compression in @[@1, @5, @8, @32773, @2]) {
        NSData *data = EncodeOne(4, 3, Gray, TIFF, @{KEY(kCGImagePropertyTIFFDictionary): @{KEY(kCGImagePropertyTIFFCompression): compression}});
        SAME(Properties(data, 0)[KEY(kCGImagePropertyTIFFDictionary)][KEY(kCGImagePropertyTIFFCompression)], [compression isEqual:@2] ? @1 : compression);
        SAME(Pixels(Image(data, 0, nil)), Pixels(CFBridgingRelease(Make(4, 3, Gray))));
    }
}

static NSDictionary *FullProperties(void) {
    return @{
        KEY(kCGImagePropertyDPIWidth): @144, KEY(kCGImagePropertyDPIHeight): @72, KEY(kCGImagePropertyOrientation): @6,
        KEY(kCGImagePropertyExifDictionary): @{KEY(kCGImagePropertyExifUserComment): @"hi", KEY(kCGImagePropertyExifDateTimeOriginal): @"2020:01:02 03:04:05",
                                               KEY(kCGImagePropertyExifISOSpeedRatings): @[@200], KEY(kCGImagePropertyExifFNumber): @2.8},
        KEY(kCGImagePropertyTIFFDictionary): @{KEY(kCGImagePropertyTIFFMake): @"Make", KEY(kCGImagePropertyTIFFSoftware): @"Sw"},
        KEY(kCGImagePropertyGPSDictionary): @{KEY(kCGImagePropertyGPSLatitude): @12.5, KEY(kCGImagePropertyGPSLatitudeRef): @"N"},
        KEY(kCGImagePropertyPNGDictionary): @{KEY(kCGImagePropertyPNGAuthor): @"Au", KEY(kCGImagePropertyPNGDescription): @"De"},
        KEY(kCGImagePropertyIPTCDictionary): @{KEY(kCGImagePropertyIPTCObjectName): @"On"},
    };
}

static void TestProperties(void) {
    for (NSString *type in @[PNG, JPEG, TIFF]) {
        NSDictionary *read = Properties(EncodeOne(4, 3, Opaque, type, FullProperties()), 0);
        SAME(read[KEY(kCGImagePropertyDPIWidth)], @144);
        SAME(read[KEY(kCGImagePropertyDPIHeight)], @72);
        SAME(read[KEY(kCGImagePropertyOrientation)], @6);
        // The pixels aren't turned.
        SAME(read[KEY(kCGImagePropertyPixelWidth)], @4);
        NSDictionary *exif = read[KEY(kCGImagePropertyExifDictionary)], *tiff = read[KEY(kCGImagePropertyTIFFDictionary)], *iptc = read[KEY(kCGImagePropertyIPTCDictionary)];
        SAME(exif[KEY(kCGImagePropertyExifUserComment)], @"hi");
        SAME(exif[KEY(kCGImagePropertyExifDateTimeOriginal)], @"2020:01:02 03:04:05");
        SAME(exif[KEY(kCGImagePropertyExifISOSpeedRatings)], @[@200]);
        SAME(exif[KEY(kCGImagePropertyExifFNumber)], @2.8);
        SAME(tiff[KEY(kCGImagePropertyTIFFMake)], @"Make");
        SAME(tiff[KEY(kCGImagePropertyTIFFXResolution)], @144);
        SAME(read[KEY(kCGImagePropertyGPSDictionary)], @{@"Latitude": @12.5, @"LatitudeRef": @"N"});
        // What is said for people is said under all its names.
        SAME(tiff[KEY(kCGImagePropertyTIFFArtist)], @"Au");
        SAME(tiff[KEY(kCGImagePropertyTIFFImageDescription)], @"De");
        SAME(iptc[KEY(kCGImagePropertyIPTCByline)], @[@"Au"]);
        SAME(iptc[KEY(kCGImagePropertyIPTCCaptionAbstract)], @"De");
        SAME(iptc[KEY(kCGImagePropertyIPTCObjectName)], @"On");
        SAME(iptc[KEY(kCGImagePropertyIPTCDateCreated)], type == PNG ? nil : @"20200102");
        SAME(iptc[KEY(kCGImagePropertyIPTCTimeCreated)], type == PNG ? nil : @"030405");
        if (type == PNG) {
            NSDictionary *png = read[KEY(kCGImagePropertyPNGDictionary)];
            SAME(png[KEY(kCGImagePropertyPNGAuthor)], @"Au");
            SAME(png[KEY(kCGImagePropertyPNGTitle)], @"On");
            SAME(png[KEY(kCGImagePropertyPNGComment)], nil);
            SAME(png[KEY(kCGImagePropertyPNGXPixelsPerMeter)], @5669);
        }
    }
    // Formats without an orientation have their pixels turned.
    NSDictionary *read = Properties(EncodeOne(4, 3, Opaque, GIF, FullProperties()), 0);
    SAME(read[KEY(kCGImagePropertyPixelWidth)], @3);
    SAME(read[KEY(kCGImagePropertyOrientation)], nil);
    SAME(read[KEY(kCGImagePropertyExifDictionary)][KEY(kCGImagePropertyExifUserComment)], @"hi");
    read = Properties(EncodeOne(4, 3, Opaque, BMP, FullProperties()), 0);
    SAME(read[KEY(kCGImagePropertyPixelWidth)], @3);
    SAME(read[KEY(kCGImagePropertyDPIHeight)], @72);
    // What is set for all images isn't said of each.
    read = Properties(Encode(@[CFBridgingRelease(Make(4, 3, Opaque))], PNG, nil, @{KEY(kCGImagePropertyDPIWidth): @144, KEY(kCGImagePropertyOrientation): @3}), 0);
    CHECK(!read[KEY(kCGImagePropertyDPIWidth)] && !read[KEY(kCGImagePropertyOrientation)]);
}

static void TestFromSource(void) {
    id source = Source(EncodeOne(4, 3, Opaque, JPEG, FullProperties()));
    NSData *(^copy)(NSString *, size_t, NSDictionary *) = ^NSData *(NSString *type, size_t index, NSDictionary *options) {
        NSMutableData *data = [NSMutableData data];
        CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, (__bridge CFStringRef)type, 1, NULL);
        CGImageDestinationAddImageFromSource(destination, SOURCE(source), index, DICTIONARY(options));
        BOOL done = CGImageDestinationFinalize(destination);
        CFRelease(destination);
        return done ? data : nil;
    };
    NSDictionary *read = Properties(copy(PNG, 0, @{KEY(kCGImagePropertyOrientation): @1, KEY(kCGImagePropertyGPSDictionary): NSNull.null}), 0);
    SAME(read[KEY(kCGImagePropertyOrientation)], @1);
    SAME(read[KEY(kCGImagePropertyGPSDictionary)], nil);
    SAME(read[KEY(kCGImagePropertyTIFFDictionary)][KEY(kCGImagePropertyTIFFMake)], @"Make");
    SAME(read[KEY(kCGImagePropertyExifDictionary)][KEY(kCGImagePropertyExifUserComment)], @"hi");
    CHECK(copy(PNG, 5, nil) == nil);
    // A copy with another orientation, and with the same pixels.
    NSMutableData *data = [NSMutableData data];
    CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, (__bridge CFStringRef)JPEG, 1, NULL);
    CFErrorRef error = NULL;
    CHECK(CGImageDestinationCopyImageSource(destination, SOURCE(source), DICTIONARY(@{KEY(kCGImageDestinationOrientation): @3}), &error) && !error);
    CFRelease(destination);
    SAME(Properties(data, 0)[KEY(kCGImagePropertyOrientation)], @3);
    SAME(Pixels(Image(data, 0, nil)), Pixels(CFBridgingRelease(CGImageSourceCreateImageAtIndex(SOURCE(source), 0, NULL))));
    destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, (__bridge CFStringRef)PNG, 1, NULL);
    CHECK(!CGImageDestinationCopyImageSource(destination, SOURCE(source), NULL, &error));
    CFRelease(destination);
    NSError *failure = CFBridgingRelease(error);
    SAME(failure.domain, NSOSStatusErrorDomain);
    CHECK(failure.code == 1);
    CHECK(!CGImageSourceCopyAuxiliaryDataInfoAtIndex(SOURCE(source), 0, kCGImageAuxiliaryDataTypeDepth));
}

static void TestThumbnails(void) {
    NSString *always = KEY(kCGImageSourceCreateThumbnailFromImageAlways), *size = KEY(kCGImageSourceThumbnailMaxPixelSize);
    NSString *(^thumbnail)(NSData *, NSDictionary *) = ^(NSData *data, NSDictionary *options) {
        return Layout(CFBridgingRelease(CGImageSourceCreateThumbnailAtIndex(SOURCE(Source(data)), 0, DICTIONARY(options))));
    };
    NSData *image = EncodeOne(40, 30, Opaque, PNG, @{KEY(kCGImagePropertyOrientation): @6});
    SAME(thumbnail(image, @{always: @YES, size: @20}), @"20x15 8 32 80 6");
    SAME(thumbnail(image, @{always: @YES, size: @7}), @"7x5 8 32 32 6");
    SAME(thumbnail(image, @{always: @YES, size: @100}), @"40x30 8 32 160 6");
    SAME(thumbnail(image, @{always: @YES, size: @20, KEY(kCGImageSourceCreateThumbnailWithTransform): @YES}), @"15x20 8 32 64 6");
    // Without a size it is the image itself.
    SAME(thumbnail(image, @{always: @YES}), @"40x30 8 32 160 5");
    SAME(thumbnail(EncodeOne(40, 30, Clear, PNG, nil), @{always: @YES, size: @20}), @"20x15 8 32 80 2");
    SAME(thumbnail(EncodeOne(40, 30, Gray, PNG, nil), @{always: @YES, size: @20}), @"20x15 8 8 32 0");
    CHECK(!CFBridgingRelease(CGImageSourceCreateThumbnailAtIndex(SOURCE(Source(image)), 3, DICTIONARY(@{always: @YES, size: @20}))));
    // Smaller images: the factor goes down to one that there is.
    SAME(Layout(Image(image, 0, @{KEY(kCGImageSourceSubsampleFactor): @2})), @"20x15 8 32 80 5");
    SAME(Layout(Image(image, 0, @{KEY(kCGImageSourceSubsampleFactor): @3})), @"20x15 8 32 80 5");
    SAME(Layout(Image(image, 0, @{KEY(kCGImageSourceSubsampleFactor): @8})), @"5x3 8 32 20 5");
}

// MARK: - Animations

static NSData *Animated(NSString *type, NSUInteger count, NSNumber *loops, double delay) {
    NSString *group = KEY(type == GIF ? kCGImagePropertyGIFDictionary : kCGImagePropertyPNGDictionary);
    NSMutableArray *images = [NSMutableArray array];
    // Images that are all different, so that none is left out.
    for (NSUInteger at = 0; at < count; at++) {
        CGImageRef wide = Make(8, 3, Opaque);
        [images addObject:CFBridgingRelease(CGImageCreateWithImageInRect(wide, CGRectMake(at, 0, 4, 3)))];
        CGImageRelease(wide);
    }
    return Encode(images, type, @{group: @{@"DelayTime": @(delay)}}, loops ? @{group: @{@"LoopCount": loops}} : nil);
}

static void TestAnimations(void) {
    NSData *gif = Animated(GIF, 3, @0, 0.05), *png = Animated(PNG, 3, @2, 0.05);
    NSDictionary *common = [CFBridgingRelease(CGImageSourceCopyProperties(SOURCE(Source(gif)), NULL)) objectForKey:KEY(kCGImagePropertyGIFDictionary)];
    CHECK(CGImageSourceGetCount(SOURCE(Source(gif))) == 3 && CGImageSourceGetCount(SOURCE(Source(png))) == 3);
    SAME(common[KEY(kCGImagePropertyGIFLoopCount)], @0);
    SAME(common[KEY(kCGImagePropertyGIFCanvasPixelWidth)], @4);
    SAME(common[KEY(kCGImagePropertyGIFHasGlobalColorMap)], @YES);
    SAME([common[KEY(kCGImagePropertyGIFFrameInfoArray)] valueForKey:@"DelayTime"], (@[@0.05, @0.05, @0.05]));
    common = [CFBridgingRelease(CGImageSourceCopyProperties(SOURCE(Source(png)), NULL)) objectForKey:KEY(kCGImagePropertyPNGDictionary)];
    SAME(common[KEY(kCGImagePropertyAPNGLoopCount)], @2);
    // Without a number of rounds it has one.
    common = [CFBridgingRelease(CGImageSourceCopyProperties(SOURCE(Source(Animated(GIF, 2, nil, 0.05))), NULL)) objectForKey:KEY(kCGImagePropertyGIFDictionary)];
    SAME(common[KEY(kCGImagePropertyGIFLoopCount)], @1);
    // A delay too short to be meant is made longer, and the one of the file is said too.
    NSDictionary *read = Properties(Animated(GIF, 2, nil, 0.004), 1)[KEY(kCGImagePropertyGIFDictionary)];
    SAME(read[KEY(kCGImagePropertyGIFDelayTime)], @0.1);
    SAME(read[KEY(kCGImagePropertyGIFUnclampedDelayTime)], @0);
    CHECK(Near(Pixels(Image(gif, 2, nil)), Pixels(Image(png, 2, nil)), 0));

    __block NSMutableArray *shown;
    __block BOOL isInside;
    /// Shows an animation for some time; which images came, each with "in" when that was before the function returned.
    NSString *(^show)(NSData *, NSDictionary *, NSUInteger, double, OSStatus) = ^(NSData *data, NSDictionary *options, NSUInteger most, double seconds, OSStatus wanted) {
        NSMutableArray *own = shown = [NSMutableArray array];
        isInside = YES;
        OSStatus status = CGAnimateImageDataWithBlock((__bridge CFDataRef)data, DICTIONARY(options), ^(size_t index, CGImageRef image, bool *stop) {
            CHECK(NSThread.isMainThread && CGImageGetWidth(image) == 4);
            [own addObject:[NSString stringWithFormat:@"%zu%@", index, isInside ? @"in" : @""]];
            if (own.count >= most) *stop = true;
        });
        isInside = NO;
        CHECK(status == wanted);
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, seconds, false);
        return [own componentsJoinedByString:@" "];
    };
    // It begins once the function has returned, and goes on until it is told to stop, whatever the file says.
    SAME(show(gif, nil, 5, 0.8, 0), @"0 1 2 0 1");
    SAME(show(png, nil, 8, 1, 0), @"0 1 2 0 1 2 0 1");
    SAME(show(gif, @{KEY(kCGImageAnimationStartIndex): @1}, 3, 0.5, 0), @"1 2 0");
    SAME(show(gif, @{KEY(kCGImageAnimationLoopCount): @2}, 99, 1, 0), @"0 1 2 0 1 2");
    SAME(show(gif, @{KEY(kCGImageAnimationLoopCount): @0}, 99, 0.5, 0), @"0 1 2");
    // A single image is shown at once.
    SAME(show(Animated(GIF, 1, nil, 0.05), nil, 9, 0.2, 0), @"0in");
    SAME(show(EncodeOne(4, 3, Opaque, PNG, nil), nil, 9, 0.1, kCGImageAnimationStatus_CorruptInputImage), @"");
    SAME(show(EncodeOne(4, 3, Opaque, JPEG, nil), nil, 9, 0.1, kCGImageAnimationStatus_CorruptInputImage), @"");
    SAME(show(NSData.data, nil, 9, 0.1, kCGImageAnimationStatus_CorruptInputImage), @"");
    CHECK(CGAnimateImageAtURLWithBlock((__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent.gif"], NULL, ^(size_t index, CGImageRef image, bool *stop) { CHECK(false); }) == -50);
}

// MARK: - Metadata

static NSString *Text(CGImageMetadataRef metadata, NSString *path) {
    return CFBridgingRelease(CGImageMetadataCopyStringValueWithPath(metadata, NULL, (__bridge CFStringRef)path));
}
static id Tag(CGImageMetadataRef metadata, NSString *path) { return CFBridgingRelease(CGImageMetadataCopyTagWithPath(metadata, NULL, (__bridge CFStringRef)path)); }
#define TAG(object) ((__bridge CGImageMetadataTagRef)(object))
static BOOL Set(CGMutableImageMetadataRef metadata, NSString *path, id value) {
    return CGImageMetadataSetValueWithPath(metadata, NULL, (__bridge CFStringRef)path, (__bridge CFTypeRef)value);
}

static void TestTags(void) {
    id (^make)(CFStringRef, CFStringRef, CGImageMetadataType, id) = ^id(CFStringRef namespace, CFStringRef prefix, CGImageMetadataType type, id value) {
        return CFBridgingRelease(CGImageMetadataTagCreate(namespace, prefix, CFSTR("A"), type, (__bridge CFTypeRef)value));
    };
    id tag = make(kCGImageMetadataNamespaceTIFF, NULL, kCGImageMetadataTypeDefault, @"x");
    SAME(CFBridgingRelease(CGImageMetadataTagCopyPrefix(TAG(tag))), @"tiff");
    SAME(CFBridgingRelease(CGImageMetadataTagCopyNamespace(TAG(tag))), KEY(kCGImageMetadataNamespaceTIFF));
    SAME(CFBridgingRelease(CGImageMetadataTagCopyName(TAG(tag))), @"A");
    SAME(CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(tag))), @"x");
    CHECK(CGImageMetadataTagGetType(TAG(tag)) == kCGImageMetadataTypeString && !CGImageMetadataTagCopyQualifiers(TAG(tag)));
    CHECK(CFGetTypeID((__bridge CFTypeRef)tag) == CGImageMetadataTagGetTypeID());
    tag = make(CFSTR("http://x.y/"), CFSTR("xy"), kCGImageMetadataTypeDefault, @[@"a", @"b"]);
    CHECK(CGImageMetadataTagGetType(TAG(tag)) == kCGImageMetadataTypeArrayOrdered);
    NSArray *members = CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(tag)));
    SAME(CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(members[1]))), @"b");
    tag = make(CFSTR("http://x.y/"), CFSTR("xy"), kCGImageMetadataTypeDefault, @{@"F": @"v"});
    CHECK(CGImageMetadataTagGetType(TAG(tag)) == kCGImageMetadataTypeStructure);
    NSDictionary *fields = CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(tag)));
    SAME(CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(fields[@"F"]))), @"v");
    CHECK(!make(CFSTR("http://x.y/"), CFSTR("xy"), kCGImageMetadataTypeInvalid, @"x"));
    CHECK(!make(CFSTR("http://x.y/"), CFSTR("xy"), (CGImageMetadataType)9, @"x"));
    CHECK(!make(CFSTR("http://x.y/"), CFSTR("xy"), kCGImageMetadataTypeDefault, NSDate.date));
}

static void TestMetadata(void) {
    CGMutableImageMetadataRef metadata = CGImageMetadataCreateMutable();
    CHECK(CFGetTypeID(metadata) == CGImageMetadataGetTypeID());
    SAME(CFBridgingRelease(CGImageMetadataCopyTags(metadata)), @[]);
    CHECK([CFBridgingRelease(CGImageMetadataCreateXMPData(metadata, NULL)) length] == 0);
    CHECK(Set(metadata, @"xmp:CreatorTool", @"Tool") && Set(metadata, @"tiff:Orientation", @6) && Set(metadata, @"xmp:Rating", @YES));
    SAME(Text(metadata, @"xmp:CreatorTool"), @"Tool");
    SAME(Text(metadata, @"tiff:Orientation"), @"6");
    SAME(Text(metadata, @"xmp:Rating"), @"True");
    // Lists, fields, and texts in languages.
    CHECK(Set(metadata, @"dc:subject", @[@"a", @"b"]) && Set(metadata, @"dc:subject[2]", @"c") && !Set(metadata, @"dc:subject[7]", @"x"));
    SAME(Text(metadata, @"dc:subject"), @"a");
    SAME(Text(metadata, @"dc:subject[2]"), @"c");
    CHECK(Set(metadata, @"exif:Flash.Fired", @"True"));
    CHECK(CGImageMetadataTagGetType(TAG(Tag(metadata, @"exif:Flash"))) == kCGImageMetadataTypeStructure);
    SAME(Text(metadata, @"exif:Flash"), nil);
    CHECK(Set(metadata, @"dc:title[x-default]", @"Title"));
    CHECK(CGImageMetadataTagGetType(TAG(Tag(metadata, @"dc:title"))) == kCGImageMetadataTypeAlternateText);
    NSArray *qualifiers = CFBridgingRelease(CGImageMetadataTagCopyQualifiers(TAG(Tag(metadata, @"dc:title[x-default]"))));
    SAME(CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(qualifiers.firstObject))), @"x-default");
    CHECK(!Set(metadata, @"nobody:Knows", @"x") && !Set(metadata, @"NoPrefix", @"x"));
    CHECK(!Tag(metadata, @"xmp:Nothing"));
    // Namespaces of the program's own.
    CFErrorRef error = NULL;
    CHECK(CGImageMetadataRegisterNamespaceForPrefix(metadata, CFSTR("http://ns.example.com/foo/"), CFSTR("foo"), &error) && !error);
    CHECK(Set(metadata, @"foo:Bar", @"x"));
    CHECK(CGImageMetadataRegisterNamespaceForPrefix(metadata, CFSTR("http://ns.example.com/foo/"), CFSTR("foo"), NULL));
    CHECK(!CGImageMetadataRegisterNamespaceForPrefix(metadata, CFSTR("http://ns.example.com/foo/"), CFSTR("foo2"), &error));
    NSError *failure = CFBridgingRelease(error);
    SAME(failure.domain, KEY(kCFErrorDomainCGImageMetadata));
    CHECK(failure.code == kCGImageMetadataErrorPrefixConflict);
    // A packet of it all, and the metadata of that.
    CGImageMetadataRef read = CGImageMetadataCreateFromXMPData((__bridge CFDataRef)CFBridgingRelease(CGImageMetadataCreateXMPData(metadata, NULL)));
    for (NSString *path in @[@"xmp:CreatorTool", @"dc:subject[1]", @"exif:Flash.Fired", @"dc:title[x-default]", @"foo:Bar"]) SAME(Text(read, path), Text(metadata, path));
    CFRelease(read);
    CHECK(!CGImageMetadataCreateFromXMPData((__bridge CFDataRef)[@"garbage" dataUsingEncoding:NSUTF8StringEncoding]));
    // All tags, and those inside them.
    NSMutableSet *(^paths)(NSDictionary *) = ^(NSDictionary *options) {
        NSMutableSet *result = [NSMutableSet set];
        CGImageMetadataEnumerateTagsUsingBlock(metadata, NULL, DICTIONARY(options), ^bool(CFStringRef path, CGImageMetadataTagRef tag) { [result addObject:KEY(path)]; return true; });
        return result;
    };
    CHECK(paths(nil).count == 7 && ![paths(nil) containsObject:@"exif:Flash.Fired"]);
    CHECK([paths(@{KEY(kCGImageMetadataEnumerateRecursively): @YES}) containsObject:@"exif:Flash.Fired"]);
    CHECK([CFBridgingRelease(CGImageMetadataCopyTags(metadata)) count] == 7);
    __block int calls = 0;
    CGImageMetadataEnumerateTagsUsingBlock(metadata, NULL, NULL, ^bool(CFStringRef path, CGImageMetadataTagRef tag) { calls++; return false; });
    CHECK(calls == 1);
    // A copy is its own.
    CGMutableImageMetadataRef copy = CGImageMetadataCreateMutableCopy(metadata);
    CHECK(CGImageMetadataRemoveTagWithPath(copy, NULL, CFSTR("xmp:CreatorTool")) && !CGImageMetadataRemoveTagWithPath(copy, NULL, CFSTR("xmp:CreatorTool")));
    CHECK(!Tag(copy, @"xmp:CreatorTool") && Tag(metadata, @"xmp:CreatorTool"));
    CFRelease(copy);
    CFRelease(metadata);
}

static void TestMetadataOfImages(void) {
    CGMutableImageMetadataRef metadata = CGImageMetadataCreateMutable();
    // The value is kept as it is, whatever form a file would have for it.
    CHECK(CGImageMetadataSetValueMatchingImageProperty(metadata, kCGImagePropertyExifDictionary, kCGImagePropertyExifDateTimeOriginal, CFSTR("2020:01:02 03:04:05")));
    SAME(Text(metadata, @"photoshop:DateCreated"), @"2020:01:02 03:04:05");
    CHECK(CGImageMetadataSetValueMatchingImageProperty(metadata, kCGImagePropertyTIFFDictionary, kCGImagePropertyTIFFMake, CFSTR("Mk")));
    CHECK(CGImageMetadataSetValueMatchingImageProperty(metadata, kCGImagePropertyIPTCDictionary, kCGImagePropertyIPTCKeywords, (__bridge CFArrayRef)@[@"k1", @"k2"]));
    CHECK(!CGImageMetadataSetValueMatchingImageProperty(metadata, kCGImagePropertyTIFFDictionary, CFSTR("Nonsense"), CFSTR("x")));
    id tag = CFBridgingRelease(CGImageMetadataCopyTagMatchingImageProperty(metadata, kCGImagePropertyTIFFDictionary, kCGImagePropertyTIFFMake));
    SAME(CFBridgingRelease(CGImageMetadataTagCopyValue(TAG(tag))), @"Mk");
    for (NSString *type in @[PNG, JPEG, TIFF, GIF]) {
        NSMutableData *data = [NSMutableData data];
        CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, (__bridge CFStringRef)type, 1, NULL);
        CGImageDestinationAddImageAndMetadata(destination, IMAGE(CFBridgingRelease(Make(4, 3, Opaque))), metadata, NULL);
        CHECK(CGImageDestinationFinalize(destination));
        CFRelease(destination);
        NSDictionary *properties = Properties(data, 0);
        SAME(properties[KEY(kCGImagePropertyTIFFDictionary)][KEY(kCGImagePropertyTIFFMake)], @"Mk");
        SAME(properties[KEY(kCGImagePropertyIPTCDictionary)][KEY(kCGImagePropertyIPTCKeywords)], (@[@"k1", @"k2"]));
        SAME(properties[KEY(kCGImagePropertyExifDictionary)][KEY(kCGImagePropertyExifDateTimeOriginal)], @"2020:01:02 03:04:05");
        CGImageMetadataRef read = CGImageSourceCopyMetadataAtIndex(SOURCE(Source(data)), 0, NULL);
        SAME(Text(read, @"tiff:Make"), @"Mk");
        SAME(Text(read, @"dc:subject[1]"), @"k2");
        CFRelease(read);
    }
    CFRelease(metadata);
    // An image without any has what its other tags say.
    CGImageMetadataRef plain = CGImageSourceCopyMetadataAtIndex(SOURCE(Source(EncodeOne(4, 3, Opaque, PNG, nil))), 0, NULL);
    SAME(Text(plain, @"exif:PixelXDimension"), @"4");
    SAME(Text(plain, @"exif:ColorSpace"), @"1");
    CFRelease(plain);
}

static NSUInteger Find(NSData *data, const char *bytes, NSUInteger length) {
    return [data rangeOfData:[NSData dataWithBytes:bytes length:length] options:0 range:NSMakeRange(0, data.length)].location;
}

/// What is in the files, for other programs that read them.
static void TestFiles(void) {
    // An icon's parts are listed first, and named after their size and scale.
    NSDictionary *twice = @{KEY(kCGImagePropertyDPIWidth): @144, KEY(kCGImagePropertyDPIHeight): @144}, *wide = @{KEY(kCGImagePropertyDPIWidth): @144, KEY(kCGImagePropertyDPIHeight): @72};
    struct { size_t side; __unsafe_unretained NSDictionary *properties; const char *name; } icons[] = {
        {16, nil, "is32"}, {32, nil, "il32"}, {32, twice, "ic11"}, {32, wide, "il32"}, {48, nil, "ih32"}, {64, twice, "ic12"}, {128, nil, "ic07"}, {256, nil, "ic08"},
        {256, twice, "ic13"}, {256, wide, "ic08"}, {512, nil, "ic09"}, {512, twice, "ic14"}, {1024, twice, "ic10"}, {16, twice, NULL}, {64, nil, NULL}, {1024, nil, NULL},
    };
    for (size_t at = 0; at < sizeof icons / sizeof *icons; at++) {
        NSData *data = EncodeOne(icons[at].side, icons[at].side, Opaque, ICNS, icons[at].properties);
        if (!icons[at].name) { CHECK(!data); continue; }
        CHECK(data.length > 24 && !memcmp((const char *)data.bytes + 8, "TOC ", 4) && !memcmp((const char *)data.bytes + 16, icons[at].name, 4));
        CHECK(Find(data, icons[at].name, 4) == 16);
    }
    // A part that is a PNG file says what such a file says.
    id gray = Image(EncodeOne(256, 256, Gray, ICNS, nil), 0, nil);
    CHECK(gray && CGImageGetWidth(IMAGE(gray)) == 256);
    NSDictionary *part = Properties(EncodeOne(256, 256, Opaque, ICNS, @{KEY(kCGImagePropertyOrientation): @6}), 0);
    SAME(part[KEY(kCGImagePropertyOrientation)], @6);
    SAME(part[KEY(kCGImagePropertyPNGDictionary)][KEY(kCGImagePropertyPNGInterlaceType)], @0);
    SAME(part[@"kCGImagePropertyICNSIndexSelector"], @"ic08");
    SAME(Layout(Image(EncodeOne(256, 256, Opaque, ICNS, nil), 0, nil)), @"256x256 8 32 1024 5");
    SAME(Properties(EncodeOne(16, 16, Opaque, ICO, twice), 0)[KEY(kCGImagePropertyDPIWidth)], nil);

    // A GIF file says how often its images are shown again.
    NSArray *images = @[CFBridgingRelease(Make(4, 3, Opaque)), CFBridgingRelease(Make(4, 3, Gray))];
    for (NSNumber *count in @[@0, @1, @2, @4]) {
        NSData *data = Encode(images, GIF, nil, @{KEY(kCGImagePropertyGIFDictionary): @{KEY(kCGImagePropertyGIFLoopCount): count}});
        NSUInteger place = Find(data, "NETSCAPE2.0\3\1", 13);
        CHECK(count.intValue == 1 ? place == NSNotFound : place != NSNotFound && ((const UInt8 *)data.bytes)[place + 13] == MAX(0, count.intValue - 1));
        NSDictionary *common = CFBridgingRelease(CGImageSourceCopyProperties(SOURCE(Source(data)), NULL));
        SAME(common[KEY(kCGImagePropertyGIFDictionary)][KEY(kCGImagePropertyGIFLoopCount)], count);
    }
    // Its metadata is in blocks of up to 255 bytes, as everything else.
    NSDictionary *words = @{KEY(kCGImagePropertyIPTCDictionary): @{KEY(kCGImagePropertyIPTCKeywords): @[@"one", @"two"]}};
    NSData *gif = EncodeOne(4, 3, Opaque, GIF, words);
    CHECK(Find(gif, "XMP DataXMP\377<", 13) != NSNotFound);
    SAME(Properties(gif, 0)[KEY(kCGImagePropertyIPTCDictionary)][KEY(kCGImagePropertyIPTCKeywords)], @[@"one", @"two"]);

    // The delay of a PNG file's images went through a float.
    images = @[images[0], CFBridgingRelease(Make(4, 3, Clear))];
    NSData *png = Encode(images, PNG, @{KEY(kCGImagePropertyPNGDictionary): @{KEY(kCGImagePropertyAPNGDelayTime): @0.1}}, nil);
    SAME(Properties(png, 0)[KEY(kCGImagePropertyPNGDictionary)][KEY(kCGImagePropertyAPNGDelayTime)], @((double)0.1f));

    NSString *iptc = KEY(kCGImagePropertyIPTCDictionary), *exif = KEY(kCGImagePropertyExifDictionary), *original = KEY(kCGImagePropertyExifDateTimeOriginal);
    for (NSString *type in @[JPEG, TIFF]) {
        // What IPTC's older standard has a field for is in its record too.
        NSData *data = EncodeOne(4, 3, Opaque, type, @{iptc: @{KEY(kCGImagePropertyIPTCCity): @"Ulm"}});
        CHECK(Find(data, "\x1c\2\x5a\0\3Ulm", 8) != NSNotFound);
        // The dates of Exif are IPTC's in a file with a record, and its authors aren't.
        SAME(Properties(EncodeOne(4, 3, Opaque, type, @{exif: @{original: @"2020:01:02 03:04:05"}}), 0)[iptc], nil);
        SAME(Properties(EncodeOne(4, 3, Opaque, type, @{KEY(kCGImagePropertyTIFFDictionary): @{KEY(kCGImagePropertyTIFFArtist): @"A"}}), 0)[iptc], nil);
        data = EncodeOne(4, 3, Opaque, type, @{exif: @{original: @"2020:01:02 03:04:05"}, iptc: @{KEY(kCGImagePropertyIPTCDateCreated): @"19990101", KEY(kCGImagePropertyIPTCCity): @"C"}});
        SAME(Properties(data, 0)[iptc], @{@"City": @"C", @"DateCreated": @"20200102", @"TimeCreated": @"030405"});
        NSDictionary *contact = @{iptc: @{KEY(kCGImagePropertyIPTCCreatorContactInfo): @{KEY(kCGImagePropertyIPTCContactInfoEmails): @"a@example.com"}}};
        SAME(Properties(EncodeOne(4, 3, Opaque, type, contact), 0)[iptc], contact[iptc]);
    }
}

/// Last, as nothing else can be read afterwards.
static void TestAllowedTypes(void) {
    CHECK(CGImageSourceSetAllowableTypes((__bridge CFArrayRef)@[PNG]) == 0);
    CHECK(CGImageSourceSetAllowableTypes((__bridge CFArrayRef)@[JPEG]) == -50);
    CHECK(CGImageSourceGetCount(SOURCE(Source(EncodeOne(4, 3, Opaque, PNG, nil)))) == 1);
    id source = Source(EncodeOne(4, 3, Opaque, GIF, nil));
    CHECK(CGImageSourceGetCount(SOURCE(source)) == 0 && CGImageSourceGetStatus(SOURCE(source)) == kCGImageStatusInvalidData && !CGImageSourceGetType(SOURCE(source)));
}

int main(void) {
    @autoreleasepool {
        TestTypes();
        TestRoundTrips();
        TestColors();
        TestDamage();
        TestIncremental();
        TestDestinations();
        TestOptions();
        TestProperties();
        TestFromSource();
        TestThumbnails();
        TestAnimations();
        TestTags();
        TestMetadata();
        TestMetadataOfImages();
        TestFiles();
        TestAllowedTypes();
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures ? 1 : 0;
}
