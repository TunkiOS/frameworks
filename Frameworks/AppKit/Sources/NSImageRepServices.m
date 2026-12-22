#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <CoreImage/CoreImage.h>
#import <ImageIO/ImageIO.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static NSString *const PICTType = @"com.apple.pict";
static char LayoutDirectionKey;

@interface NSCustomImageRep (AppKitCopying)
@property (readonly) BOOL _appKitDrawsFlipped;
@end

// MARK: Type lists

/// The uniform types the image reader reads, less PICT, which has a class of its own.
static NSArray<NSString *> *BitmapTypes(void) {
    static NSArray *types;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableArray *list = [(__bridge_transfer NSArray *)CGImageSourceCopyTypeIdentifiers() mutableCopy] ?: [NSMutableArray array];
        [list removeObject:PICTType];
        types = [list copy];
    });
    return types;
}

/// The extensions, each in lower and upper case, then the quoted file type codes, of the uniform types.
static NSArray<NSString *> *FileTypesOfTypes(NSArray<NSString *> *identifiers) {
    NSMutableOrderedSet<NSString *> *extensions = [NSMutableOrderedSet orderedSet];
    NSMutableOrderedSet<NSString *> *codes = [NSMutableOrderedSet orderedSet];
    for (NSString *identifier in identifiers) {
        UTType *type = [UTType typeWithIdentifier:identifier];
        for (NSString *extension in type.tags[UTTagClassFilenameExtension]) {
            [extensions addObject:extension.lowercaseString];
            [extensions addObject:extension.uppercaseString];
        }
        for (NSString *code in type.tags[@"com.apple.ostype"]) [codes addObject:[NSString stringWithFormat:@"'%@'", code]];
    }
    return [extensions.array arrayByAddingObjectsFromArray:codes.array];
}

/// The registered classes, made with the system's three readers.
static NSMutableArray<Class> *Registry(void) {
    static NSMutableArray *registry;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        registry = [NSMutableArray arrayWithObjects:[NSBitmapImageRep class], [NSPICTImageRep class], [NSPDFImageRep class], nil];
    });
    return registry;
}

/// The classes a class method reads with: all registered ones when sent to NSImageRep itself, else only the receiver.
static NSArray<Class> *ReadingClasses(Class receiver) {
    if (receiver == [NSImageRep class]) return [NSImageRep registeredImageRepClasses];
    return @[receiver];
}

/// The representations a class reads from the data.
static NSArray<NSImageRep *> *RepsOfData(Class cls, NSData *data) {
    if ([cls respondsToSelector:@selector(imageRepsWithData:)]) return [(id)cls imageRepsWithData:data] ?: @[];
    if (![cls instancesRespondToSelector:@selector(initWithData:)]) return @[];
    NSImageRep *rep = [(id)[cls alloc] initWithData:data];
    return rep != nil ? @[rep] : @[];
}

/// The file URLs on the pasteboard.
static NSArray<NSURL *> *FileURLs(NSPasteboard *pasteboard) {
    NSArray *urls = [pasteboard readObjectsForClasses:@[[NSURL class]] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    return urls ?: @[];
}

// MARK: The PICT reader

/// Reads a big-endian 16 bit number.
static int16_t PICTWord(const uint8_t *bytes, NSUInteger offset) {
    return (int16_t)((bytes[offset] << 8) | bytes[offset + 1]);
}

/// Whether a picture starts at the offset: its size, its frame, then a version opcode.
static BOOL PICTStartsAt(NSData *data, NSUInteger offset) {
    if (data.length < offset + 12) return NO;
    const uint8_t *bytes = data.bytes;
    uint16_t version = (uint16_t)PICTWord(bytes, offset + 10);
    if (version == 0x1101) return YES;
    return version == 0x0011 && data.length >= offset + 14 && (uint16_t)PICTWord(bytes, offset + 12) == 0x02FF;
}

@implementation NSPICTImageRep {
    NSData *_picture;
    NSRect _frame;
}

+ (nullable instancetype)imageRepWithData:(NSData *)pictData {
    return [[self alloc] initWithData:pictData];
}

// QUIRK: data that starts with the picture rather than the 512 byte file
// header is read, but gives a picture of no size: only the frame's corner
// is kept (macOS 27.0.1, NSPICTImageRep with and without the header).
// Pinned by ImageServicesTests.
- (nullable instancetype)initWithData:(NSData *)pictData {
    BOOL headed = PICTStartsAt(pictData, 512);
    if (!headed && !PICTStartsAt(pictData, 0)) return nil;
    if ((self = [super init])) {
        NSUInteger start = headed ? 512 : 0;
        _picture = [pictData subdataWithRange:NSMakeRange(start, pictData.length - start)];
        const uint8_t *bytes = _picture.bytes;
        CGFloat top = PICTWord(bytes, 2), left = PICTWord(bytes, 4), bottom = PICTWord(bytes, 6), right = PICTWord(bytes, 8);
        NSSize size = headed ? NSMakeSize(MAX(right - left, 0), MAX(bottom - top, 0)) : NSZeroSize;
        _frame = NSMakeRect(left, top, size.width, size.height);
        self.size = size;
        self.pixelsWide = (NSInteger)size.width;
        self.pixelsHigh = (NSInteger)size.height;
    }
    return self;
}

- (NSData *)PICTRepresentation {
    return _picture;
}

- (NSRect)boundingBox {
    return _frame;
}

/// The picture drawn by the image reader, which wants the file header back.
- (nullable CGImageRef)CGImageForProposedRect:(nullable NSRect *)proposedDestRect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSString *, id> *)hints {
    NSMutableData *file = [NSMutableData dataWithLength:512];
    [file appendData:_picture];
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)file, NULL);
    if (source == NULL) return NULL;
    CGImageRef image = CGImageSourceGetCount(source) > 0 ? CGImageSourceCreateImageAtIndex(source, 0, NULL) : NULL;
    CFRelease(source);
    return (__bridge CGImageRef)CFBridgingRelease(image);
}

- (BOOL)draw {
    CGImageRef image = [self CGImageForProposedRect:NULL context:nil hints:nil];
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    if (image == NULL || context == NULL) return NO;
    CGContextDrawImage(context, CGRectMake(0, 0, self.size.width, self.size.height), image);
    return YES;
}

- (id)copyWithZone:(nullable NSZone *)zone {
    NSMutableData *file = [NSMutableData dataWithLength:512];
    [file appendData:_picture];
    return [[[self class] allocWithZone:zone] initWithData:file] ?: [super copyWithZone:zone];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_picture forKey:@"NSPICTData"];
    [coder encodePoint:_frame.origin forKey:@"NSPICTOrigin"];
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSData *picture = [coder decodeObjectOfClass:[NSData class] forKey:@"NSPICTData"];
    if (picture == nil) return nil;
    NSMutableData *file = [NSMutableData dataWithLength:512];
    [file appendData:picture];
    return [self initWithData:file];
}

@end

// MARK: Representations

@implementation NSImageRep (NSImageRepServices)

/// Reads what encodeWithCoder: writes.
- (void)_appKitDecodeBase:(NSCoder *)coder {
    if ([coder containsValueForKey:@"NSSize"]) self.size = [coder decodeSizeForKey:@"NSSize"];
    self.pixelsWide = [coder decodeIntegerForKey:@"NSPixelsWide"];
    self.pixelsHigh = [coder decodeIntegerForKey:@"NSPixelsHigh"];
    self.bitsPerSample = [coder decodeIntegerForKey:@"NSBitsPerSample"];
    self.alpha = [coder decodeBoolForKey:@"NSHasAlpha"];
    self.opaque = [coder decodeBoolForKey:@"NSIsOpaque"];
    NSString *space = [coder decodeObjectOfClass:[NSString class] forKey:@"NSColorSpaceName"];
    if (space != nil) self.colorSpaceName = space;
    if ([coder containsValueForKey:@"NSInternalLayoutDirection"]) self.layoutDirection = [coder decodeIntegerForKey:@"NSInternalLayoutDirection"] - 1;
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) [self _appKitDecodeBase:coder];
    return self;
}

// QUIRK: the numbers that are zero and the flags that are off are left out,
// the sample size is always written, and the layout direction is written
// one more than its value (macOS 27.0.1, keyed archives of a plain and of a
// PDF representation). Pinned by ImageServicesTests.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeSize:self.size forKey:@"NSSize"];
    if (self.pixelsWide != 0) [coder encodeInteger:self.pixelsWide forKey:@"NSPixelsWide"];
    if (self.pixelsHigh != 0) [coder encodeInteger:self.pixelsHigh forKey:@"NSPixelsHigh"];
    [coder encodeInteger:self.bitsPerSample forKey:@"NSBitsPerSample"];
    if (self.hasAlpha) [coder encodeBool:YES forKey:@"NSHasAlpha"];
    if (self.isOpaque) [coder encodeBool:YES forKey:@"NSIsOpaque"];
    [coder encodeObject:self.colorSpaceName forKey:@"NSColorSpaceName"];
    [coder encodeInteger:self.layoutDirection + 1 forKey:@"NSInternalLayoutDirection"];
}

- (id)copyWithZone:(nullable NSZone *)zone {
    NSImageRep *copy = [[[self class] allocWithZone:zone] init];
    copy.size = self.size;
    copy.pixelsWide = self.pixelsWide;
    copy.pixelsHigh = self.pixelsHigh;
    copy.bitsPerSample = self.bitsPerSample;
    copy.alpha = self.hasAlpha;
    copy.opaque = self.isOpaque;
    copy.colorSpaceName = self.colorSpaceName;
    copy.layoutDirection = self.layoutDirection;
    return copy;
}

- (NSImageLayoutDirection)layoutDirection {
    NSNumber *direction = objc_getAssociatedObject(self, &LayoutDirectionKey);
    return direction != nil ? (NSImageLayoutDirection)direction.integerValue : NSImageLayoutDirectionUnspecified;
}

- (void)setLayoutDirection:(NSImageLayoutDirection)layoutDirection {
    objc_setAssociatedObject(self, &LayoutDirectionKey, @(layoutDirection), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

// MARK: Registry

// QUIRK: a newly registered class goes first, ahead of the built-in ones; one
// already registered stays where it is and nothing is announced. Taking a
// class away is announced even when it was not registered, with the class as
// the notification's object (macOS 27.0.1). Pinned by ImageServicesTests.
+ (void)registerImageRepClass:(Class)imageRepClass {
    @synchronized (Registry()) {
        if ([Registry() containsObject:imageRepClass]) return;
        [Registry() insertObject:imageRepClass atIndex:0];
    }
    [NSNotificationCenter.defaultCenter postNotificationName:NSImageRepRegistryDidChangeNotification object:imageRepClass];
}

+ (void)unregisterImageRepClass:(Class)imageRepClass {
    @synchronized (Registry()) {
        [Registry() removeObject:imageRepClass];
    }
    [NSNotificationCenter.defaultCenter postNotificationName:NSImageRepRegistryDidChangeNotification object:imageRepClass];
}

+ (NSArray<Class> *)registeredImageRepClasses {
    @synchronized (Registry()) {
        return [Registry() copy];
    }
}

+ (nullable Class)imageRepClassForFileType:(NSString *)type {
    for (Class cls in [self registeredImageRepClasses]) {
        if ([[cls imageUnfilteredFileTypes] containsObject:type]) return cls;
    }
    return nil;
}

+ (nullable Class)imageRepClassForPasteboardType:(NSPasteboardType)type {
    for (Class cls in [self registeredImageRepClasses]) {
        if ([[cls imageUnfilteredPasteboardTypes] containsObject:type]) return cls;
    }
    return nil;
}

+ (nullable Class)imageRepClassForType:(NSString *)type {
    for (Class cls in [self registeredImageRepClasses]) {
        if ([[cls imageUnfilteredTypes] containsObject:type]) return cls;
    }
    return nil;
}

+ (nullable Class)imageRepClassForData:(NSData *)data {
    for (Class cls in [self registeredImageRepClasses]) {
        if ([cls canInitWithData:data]) return cls;
    }
    return nil;
}

// MARK: Types

/// The type the image reader finds in the data, or nil.
static NSString *_Nullable ReaderType(NSData *data) {
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
    if (source == NULL) return nil;
    NSString *type = CGImageSourceGetCount(source) > 0 ? [(__bridge NSString *)CGImageSourceGetType(source) copy] : nil;
    CFRelease(source);
    return type;
}

// QUIRK: NSImageRep itself reads no data; each reader class answers for
// its own format (macOS 27.0.1, PNG and PDF data). Pinned by ImageServicesTests.
+ (BOOL)canInitWithData:(NSData *)data {
    if ([self isSubclassOfClass:[NSBitmapImageRep class]]) {
        NSString *type = ReaderType(data);
        return type != nil && [BitmapTypes() containsObject:type];
    }
    if ([self isSubclassOfClass:[NSPICTImageRep class]]) return PICTStartsAt(data, 512) || PICTStartsAt(data, 0);
    if ([self isSubclassOfClass:[NSPDFImageRep class]]) {
        static const char signature[] = "%PDF";
        return data.length >= 4 && memcmp(data.bytes, signature, 4) == 0;
    }
    return NO;
}

+ (NSArray<NSString *> *)imageUnfilteredTypes {
    if ([self isSubclassOfClass:[NSBitmapImageRep class]]) return BitmapTypes();
    if ([self isSubclassOfClass:[NSPICTImageRep class]]) return @[PICTType];
    if ([self isSubclassOfClass:[NSPDFImageRep class]]) return @[@"com.adobe.pdf"];
    if ([self isSubclassOfClass:[NSEPSImageRep class]]) return @[@"com.adobe.encapsulated-postscript"];
    return @[];
}

+ (NSArray<NSString *> *)imageTypes {
    return [self imageUnfilteredTypes];
}

// QUIRK: PostScript is read from more extensions than its uniform type
// lists: eps, epi, epsf, epsi and ps, each in both cases, then 'EPSF'
// (macOS 27.0.1, NSEPSImageRep). Pinned by ImageServicesTests.
+ (NSArray<NSString *> *)imageUnfilteredFileTypes {
    if ([self isSubclassOfClass:[NSEPSImageRep class]]) {
        return @[@"eps", @"EPS", @"epi", @"EPI", @"epsf", @"EPSF", @"epsi", @"EPSI", @"ps", @"PS", @"'EPSF'"];
    }
    return FileTypesOfTypes([self imageUnfilteredTypes]);
}

// QUIRK: the filtered file types are the unfiltered ones in the other order
// (macOS 27.0.1, each reader class). Pinned by ImageServicesTests.
+ (NSArray<NSString *> *)imageFileTypes {
    return [self imageUnfilteredFileTypes].reverseObjectEnumerator.allObjects;
}

+ (NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes {
    if ([self isSubclassOfClass:[NSBitmapImageRep class]]) return @[NSTIFFPboardType, @"Apple PNG pasteboard type"];
    if ([self isSubclassOfClass:[NSPICTImageRep class]]) return @[NSPICTPboardType];
    if ([self isSubclassOfClass:[NSPDFImageRep class]]) return @[NSPDFPboardType];
    if ([self isSubclassOfClass:[NSEPSImageRep class]]) return @[NSPostScriptPboardType];
    return @[];
}

+ (NSArray<NSPasteboardType> *)imagePasteboardTypes {
    NSMutableArray<NSPasteboardType> *types = [NSMutableArray array];
    for (NSString *fileType in [self imageUnfilteredFileTypes]) [types addObject:[@"NSTypedFilenamesPboardType:" stringByAppendingString:fileType]];
    [types addObjectsFromArray:[self imageUnfilteredPasteboardTypes]];
    return types;
}

// MARK: Reading

/// The data of the first type on the pasteboard that one of the classes reads, and that class.
static NSData *_Nullable PasteboardImageData(NSPasteboard *pasteboard, NSArray<Class> *classes, Class _Nullable *_Nullable reader) {
    NSArray<NSPasteboardType> *available = pasteboard.types ?: @[];
    for (Class cls in classes) {
        NSArray *types = [[cls imageUnfilteredTypes] arrayByAddingObjectsFromArray:[cls imageUnfilteredPasteboardTypes]];
        for (NSPasteboardType type in types) {
            if (![available containsObject:type]) continue;
            NSData *data = [pasteboard dataForType:type];
            if (data == nil) continue;
            if (reader != NULL) *reader = cls;
            return data;
        }
    }
    return nil;
}

/// The class of the classes that reads the file, by its extension, else by its contents.
static Class _Nullable FileReader(NSArray<Class> *classes, NSString *path, NSData *data) {
    NSString *extension = path.pathExtension;
    for (Class cls in classes) {
        if (extension.length > 0 && [[cls imageUnfilteredFileTypes] containsObject:extension] && [cls canInitWithData:data]) return cls;
    }
    for (Class cls in classes) {
        if ([cls canInitWithData:data]) return cls;
    }
    return nil;
}

+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard {
    NSArray<Class> *classes = ReadingClasses(self);
    if (PasteboardImageData(pasteboard, classes, NULL) != nil) return YES;
    for (NSURL *url in FileURLs(pasteboard)) {
        for (Class cls in classes) {
            if ([[cls imageUnfilteredFileTypes] containsObject:url.pathExtension]) return YES;
        }
    }
    return NO;
}

+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfFile:(NSString *)filename {
    NSData *data = [NSData dataWithContentsOfFile:filename];
    if (data == nil) return nil;
    Class reader = FileReader(ReadingClasses(self), filename, data);
    NSArray *reps = reader != nil ? RepsOfData(reader, data) : nil;
    return reps.count > 0 ? reps : nil;
}

+ (nullable NSImageRep *)imageRepWithContentsOfFile:(NSString *)filename {
    return [self imageRepsWithContentsOfFile:filename].firstObject;
}

+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfURL:(NSURL *)url {
    if (url.isFileURL) return [self imageRepsWithContentsOfFile:url.path];
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (data == nil) return nil;
    Class reader = FileReader(ReadingClasses(self), url.path ?: @"", data);
    NSArray *reps = reader != nil ? RepsOfData(reader, data) : nil;
    return reps.count > 0 ? reps : nil;
}

+ (nullable NSImageRep *)imageRepWithContentsOfURL:(NSURL *)url {
    return [self imageRepsWithContentsOfURL:url].firstObject;
}

+ (nullable NSArray<NSImageRep *> *)imageRepsWithPasteboard:(NSPasteboard *)pasteboard {
    Class reader = nil;
    NSData *data = PasteboardImageData(pasteboard, ReadingClasses(self), &reader);
    if (data != nil) {
        NSArray *reps = RepsOfData(reader, data);
        if (reps.count > 0) return reps;
    }
    for (NSURL *url in FileURLs(pasteboard)) {
        NSArray *reps = [self imageRepsWithContentsOfURL:url];
        if (reps.count > 0) return reps;
    }
    return nil;
}

+ (nullable NSImageRep *)imageRepWithPasteboard:(NSPasteboard *)pasteboard {
    return [self imageRepsWithPasteboard:pasteboard].firstObject;
}

@end

// MARK: Archiving and copying the readers

@implementation NSBitmapImageRep (NSBitmapImageRepServicesCoding)

/// Reads "NSTIFFRepresentation", taking the size from the file's resolution.
- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSData *tiff = [coder decodeObjectOfClass:[NSData class] forKey:@"NSTIFFRepresentation"];
    if (tiff == nil || (self = [self initWithData:tiff]) == nil) return nil;
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)tiff, NULL);
    if (source != NULL) {
        NSDictionary *properties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
        CFRelease(source);
        NSNumber *dpiWide = properties[(__bridge NSString *)kCGImagePropertyDPIWidth], *dpiHigh = properties[(__bridge NSString *)kCGImagePropertyDPIHeight];
        if (dpiWide.doubleValue > 0 && dpiHigh.doubleValue > 0) {
            self.size = NSMakeSize(self.pixelsWide * 72.0 / dpiWide.doubleValue, self.pixelsHigh * 72.0 / dpiHigh.doubleValue);
        }
    }
    if ([coder containsValueForKey:@"NSInternalLayoutDirection"]) self.layoutDirection = [coder decodeIntegerForKey:@"NSInternalLayoutDirection"] - 1;
    return self;
}

@end

@implementation NSPDFImageRep (NSImageRepServicesCoding)

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:self.PDFRepresentation forKey:@"NSPDFData"];
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSData *data = [coder decodeObjectOfClass:[NSData class] forKey:@"NSPDFData"];
    if (data == nil || (self = [self initWithData:data]) == nil) return nil;
    if ([coder containsValueForKey:@"NSSize"]) self.size = [coder decodeSizeForKey:@"NSSize"];
    if ([coder containsValueForKey:@"NSInternalLayoutDirection"]) self.layoutDirection = [coder decodeIntegerForKey:@"NSInternalLayoutDirection"] - 1;
    return self;
}

- (id)copyWithZone:(nullable NSZone *)zone {
    NSPDFImageRep *copy = [[[self class] allocWithZone:zone] initWithData:self.PDFRepresentation];
    copy.currentPage = self.currentPage;
    copy.size = self.size;
    copy.layoutDirection = self.layoutDirection;
    return copy;
}

@end

/// A bitmap of what the representation draws, for archiving those that cannot be archived themselves.
static NSBitmapImageRep *_Nullable DrawnBitmap(NSImageRep *rep) {
    CGImageRef image = [rep CGImageForProposedRect:NULL context:nil hints:nil];
    NSBitmapImageRep *bitmap = nil;
    if (image != NULL) {
        bitmap = [[NSBitmapImageRep alloc] initWithCGImage:image];
    } else {
        NSInteger wide = (NSInteger)ceil(rep.size.width), high = (NSInteger)ceil(rep.size.height);
        if (wide <= 0 || high <= 0) return nil;
        bitmap = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:wide pixelsHigh:high bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
        NSGraphicsContext *context = [NSGraphicsContext graphicsContextWithBitmapImageRep:bitmap];
        if (context == nil) return nil;
        [NSGraphicsContext saveGraphicsState];
        NSGraphicsContext.currentContext = context;
        [rep drawInRect:NSMakeRect(0, 0, rep.size.width, rep.size.height)];
        [NSGraphicsContext restoreGraphicsState];
    }
    bitmap.size = rep.size;
    return bitmap;
}

// QUIRK: drawing-handler and Core Image representations are archived as
// bitmaps of what they draw (macOS 27.0.1, keyed archives of each).
// Pinned by ImageServicesTests.
@implementation NSCustomImageRep (NSImageRepServicesCoding)

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    return nil;
}

- (nullable id)replacementObjectForKeyedArchiver:(NSKeyedArchiver *)archiver {
    return DrawnBitmap(self) ?: self;
}

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCustomImageRep *copy;
    if (self.drawingHandler != nil) {
        copy = [[[self class] allocWithZone:zone] initWithSize:self.size flipped:self._appKitDrawsFlipped drawingHandler:self.drawingHandler];
    } else {
        copy = [[[self class] allocWithZone:zone] initWithDrawSelector:self.drawSelector delegate:self.delegate];
        copy.size = self.size;
    }
    copy.layoutDirection = self.layoutDirection;
    return copy;
}

@end

@implementation NSCIImageRep (NSImageRepServicesCoding)

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    return nil;
}

- (nullable id)replacementObjectForKeyedArchiver:(NSKeyedArchiver *)archiver {
    return DrawnBitmap(self) ?: self;
}

- (id)copyWithZone:(nullable NSZone *)zone {
    NSCIImageRep *copy = [[[self class] allocWithZone:zone] initWithCIImage:self.CIImage];
    copy.size = self.size;
    copy.layoutDirection = self.layoutDirection;
    return copy;
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
