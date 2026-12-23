#import "Internal.h"

CGSize PDFTurnedSize(PDFPage *page, PDFDisplayBox box) {
    CGSize size = [page boundsForBox:box].size;
    return page.rotation % 180 ? CGSizeMake(size.height, size.width) : size;
}

@implementation PDFPage {
    __weak PDFDocument *_document;
    CGPDFPageRef _pageRef;
    /// The file that the page is in, which a page doesn't keep by itself.
    CGPDFDocumentRef _file;
    NSImage *_image;
    BOOL _enlargesImage;
    NSInteger _imageRotation;
    /// The boxes that a program chose, by number, and the one of a page that isn't from a file.
    NSMutableDictionary<NSNumber *, NSValue *> *_boxes;
    NSRect _ownBox;
    NSNumber *_ownRotation;
    NSMutableArray<PDFAnnotation *> *_annotations;
}

- (void)setUp {
    _boxes = [NSMutableDictionary new];
    _displaysAnnotations = YES;
    // US Letter.
    _ownBox = NSMakeRect(0, 0, 612, 792);
}
- (instancetype)init {
    if ((self = [super init])) [self setUp];
    return self;
}
- (instancetype)initWithPageRef:(CGPDFPageRef)page document:(PDFDocument *)document {
    if ((self = [self init])) {
        _pageRef = CGPDFPageRetain(page);
        _file = CGPDFDocumentRetain(CGPDFPageGetDocument(page));
        _document = document;
    }
    return self;
}
- (instancetype)initWithImage:(NSImage *)image { return [self initWithImage:image options:@{}]; }
/// A page that is as large as the picture, unless the options say otherwise.
- (instancetype)initWithImage:(NSImage *)image options:(NSDictionary<PDFPageImageInitializationOption, id> *)options {
    if (!image || !(self = [super init])) return nil;
    [self setUp];
    _image = image;
    NSValue *box = options[PDFPageImageInitializationOptionMediaBox];
    _ownBox = box ? box.rectValue : (NSRect){NSZeroPoint, image.size};
    // QUIRK: the rotation turns the picture, not the page. Observed on macOS 27.0, and pinned by the public tests ("pages of
    // pictures").
    _imageRotation = PDFNormalizedRotation([options[PDFPageImageInitializationOptionRotation] integerValue]);
    if (!box && _imageRotation % 180) _ownBox.size = NSMakeSize(_ownBox.size.height, _ownBox.size.width);
    _enlargesImage = [options[PDFPageImageInitializationOptionUpscaleIfSmaller] boolValue];
    return self;
}
- (void)dealloc {
    CGPDFPageRelease(_pageRef);
    CGPDFDocumentRelease(_file);
}
/// The copy belongs to the same document, but isn't one of its pages.
- (id)copyWithZone:(NSZone *)zone {
    PDFPage *copy = [[self.class allocWithZone:zone] init];
    copy->_document = _document;
    copy->_pageRef = CGPDFPageRetain(_pageRef);
    copy->_file = CGPDFDocumentRetain(_file);
    copy->_image = _image;
    copy->_enlargesImage = _enlargesImage;
    copy->_imageRotation = _imageRotation;
    [copy->_boxes setDictionary:_boxes];
    copy->_ownBox = _ownBox;
    copy->_ownRotation = _ownRotation;
    copy->_displaysAnnotations = _displaysAnnotations;
    if (_annotations) {
        copy->_annotations = [NSMutableArray new];
        for (PDFAnnotation *annotation in _annotations) {
            PDFAnnotation *other = [annotation copy];
            other.page = copy;
            [copy->_annotations addObject:other];
        }
    }
    return copy;
}
- (NSString *)description {
    PDFDocument *document = _document;
    NSUInteger index = document ? [document indexForPage:self] : NSNotFound;
    return index == NSNotFound ? [NSString stringWithFormat:@"<PDFPage: %p>", self] : [NSString stringWithFormat:@"<PDFPage: %p> page index %lu", self, index];
}

- (PDFDocument *)document { return _document; }
- (void)setDocument:(PDFDocument *)document { _document = document; }
- (void)noteChange { [_document noteChange]; }
- (CGPDFPageRef)pageRef { return _pageRef; }
/// The number of the page in its file.
- (NSString *)label { return _pageRef ? [NSString stringWithFormat:@"%zu", CGPDFPageGetPageNumber(_pageRef)] : nil; }

#pragma mark Geometry

static void CheckBox(PDFDisplayBox box) {
    if (box < kPDFDisplayBoxMediaBox || box > kPDFDisplayBoxArtBox) [NSException raise:NSRangeException format:@"%ld isn't one of a page's boxes.", box];
}
- (NSRect)boundsForBox:(PDFDisplayBox)box {
    CheckBox(box);
    NSValue *own = _boxes[@(box)];
    if (own) return own.rectValue;
    if (!_pageRef) return _ownBox;
    CGPDFBox boxes[] = {kCGPDFMediaBox, kCGPDFCropBox, kCGPDFBleedBox, kCGPDFTrimBox, kCGPDFArtBox};
    return NSRectFromCGRect(CGPDFPageGetBoxRect(_pageRef, boxes[box]));
}
- (void)setBounds:(NSRect)bounds forBox:(PDFDisplayBox)box {
    CheckBox(box);
    _boxes[@(box)] = [NSValue valueWithRect:bounds];
    [self noteChange];
}
- (NSInteger)rotation { return PDFNormalizedRotation(_ownRotation ? _ownRotation.integerValue : _pageRef ? CGPDFPageGetRotationAngle(_pageRef) : 0); }
/// Pages turn only by right angles. Others change nothing.
- (void)setRotation:(NSInteger)rotation {
    if (rotation % 90) return;
    _ownRotation = @(PDFNormalizedRotation(rotation));
    [self noteChange];
}
- (CGAffineTransform)transformForBox:(PDFDisplayBox)box { return PDFBoxTransform([self boundsForBox:box], self.rotation); }
- (void)transformContext:(CGContextRef)context forBox:(PDFDisplayBox)box { CGContextConcatCTM(context, [self transformForBox:box]); }
- (void)transformContextForBox:(PDFDisplayBox)box { [self transformContext:NSGraphicsContext.currentContext.CGContext forBox:box]; }

#pragma mark Annotations

- (NSMutableArray<PDFAnnotation *> *)ownAnnotations {
    @synchronized(self) {
        if (!_annotations) {
            _annotations = [NSMutableArray new];
            PDFDocument *document = _document;
            if (document) [_annotations addObjectsFromArray:PDFReadAnnotations(_pageRef, document)];
            for (PDFAnnotation *annotation in _annotations) annotation.page = self;
        }
        return _annotations;
    }
}
- (NSArray<PDFAnnotation *> *)annotations { return [[self ownAnnotations] copy]; }
- (void)setDisplaysAnnotations:(BOOL)displays {
    _displaysAnnotations = displays;
    [NSNotificationCenter.defaultCenter postNotificationName:PDFDocumentChangedContents object:_document];
}
- (void)addAnnotation:(PDFAnnotation *)annotation {
    if ([[self ownAnnotations] indexOfObjectIdenticalTo:annotation] != NSNotFound) return;
    [_annotations addObject:annotation];
    annotation.page = self;
    // QUIRK: a note gets a popup, which is up and to the right of it. Observed on macOS 27.0, and pinned by the public tests
    // ("notes").
    if ([annotation.type isEqual:@"Text"] && !annotation.popup) {
        NSRect bounds = NSMakeRect(NSMaxX(annotation.bounds) + 4, NSMaxY(annotation.bounds) + 4, 72, 36);
        annotation.popup = [[PDFAnnotation alloc] initWithBounds:bounds forType:PDFAnnotationSubtypePopup withProperties:nil];
        annotation.popup.color = annotation.color;
    }
    if (annotation.popup) [self addAnnotation:(id _Nonnull)annotation.popup];
    [self noteChange];
}
- (void)removeAnnotation:(PDFAnnotation *)annotation {
    if ([[self ownAnnotations] indexOfObjectIdenticalTo:annotation] == NSNotFound) return;
    annotation.page = nil;
    [_annotations removeObjectIdenticalTo:annotation];
    if (annotation.popup) [self removeAnnotation:(id _Nonnull)annotation.popup];
    [self noteChange];
}
/// The last one is on top. Popups that aren't open aren't there.
- (PDFAnnotation *)annotationAtPoint:(NSPoint)point {
    for (PDFAnnotation *annotation in [self ownAnnotations].reverseObjectEnumerator)
        if (annotation.shouldDisplay && (annotation.isOpen || ![annotation.type isEqual:@"Popup"]) && NSPointInRect(point, annotation.bounds)) return annotation;
    return nil;
}

#pragma mark Drawing

- (void)drawContentInContext:(CGContextRef)context {
    if (_pageRef) CGContextDrawPDFPage(context, _pageRef);
    if (!_image) return;
    NSRect box = [self boundsForBox:kPDFDisplayBoxMediaBox];
    NSSize size = _image.size;
    if (size.width <= 0 || size.height <= 0) return;
    BOOL lies = _imageRotation % 180 != 0;
    CGFloat scale = MIN(box.size.width / (lies ? size.height : size.width), box.size.height / (lies ? size.width : size.height));
    if (!_enlargesImage) scale = MIN(scale, 1);
    size = NSMakeSize(size.width * scale, size.height * scale);
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:context flipped:NO];
    CGContextSaveGState(context);
    CGContextTranslateCTM(context, NSMidX(box), NSMidY(box));
    CGContextRotateCTM(context, -_imageRotation * M_PI / 180);
    [_image drawInRect:NSMakeRect(-size.width / 2, -size.height / 2, size.width, size.height)];
    CGContextRestoreGState(context);
    [NSGraphicsContext restoreGraphicsState];
}
/// Draws the box, turned as the page is, with its corner at 0.
- (void)drawWithBox:(PDFDisplayBox)box toContext:(CGContextRef)context {
    if (!context) return;
    CGContextSaveGState(context);
    CGContextClipToRect(context, (CGRect){CGPointZero, PDFTurnedSize(self, box)});
    CGContextSaveGState(context);
    [self transformContext:context forBox:box];
    [self drawContentInContext:context];
    CGContextRestoreGState(context);
    BOOL isPrinting = NSPrintOperation.currentOperation != nil;
    for (PDFAnnotation *annotation in _displaysAnnotations ? self.annotations : @[])
        if (isPrinting ? annotation.shouldPrint : annotation.shouldDisplay) [annotation drawWithBox:box inContext:context];
    CGContextRestoreGState(context);
}
- (void)drawWithBox:(PDFDisplayBox)box { [self drawWithBox:box toContext:NSGraphicsContext.currentContext.CGContext]; }

/// A picture that is as large as fits into a size, with two pixels for each point.
- (NSImage *)thumbnailOfSize:(NSSize)size forBox:(PDFDisplayBox)box {
    CGSize page = PDFTurnedSize(self, box);
    CGFloat scale = page.width > 0 && page.height > 0 ? MIN(size.width / page.width, size.height / page.height) : 0;
    NSSize result = NSMakeSize(floor(page.width * scale), floor(page.height * scale));
    if (!(result.width >= 1 && result.height >= 1)) return [[NSImage alloc] initWithSize:NSZeroSize];
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(NULL, (size_t)result.width * 2, (size_t)result.height * 2, 8, 0, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    if (!context) return [[NSImage alloc] initWithSize:NSZeroSize];
    CGContextSetRGBFillColor(context, 1, 1, 1, 1);
    CGContextFillRect(context, CGRectMake(0, 0, result.width * 2, result.height * 2));
    CGContextScaleCTM(context, scale * 2, scale * 2);
    [self drawWithBox:box toContext:context];
    CGImageRef image = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    NSImage *thumbnail = [[NSImage alloc] initWithCGImage:image size:result];
    CGImageRelease(image);
    return thumbnail;
}
- (NSData *)dataRepresentation { return PDFWritePages(@[self], nil, nil, nil, nil, nil); }

#pragma mark Text

// No text is read from pages.
- (NSUInteger)numberOfCharacters { return 0; }
- (NSString *)string { return nil; }
- (NSAttributedString *)attributedString { return nil; }
- (NSRect)characterBoundsAtIndex:(NSInteger)index { return NSZeroRect; }
- (NSInteger)characterIndexAtPoint:(NSPoint)point { return -1; }
- (PDFSelection *)selectionForRect:(NSRect)rect { return nil; }
- (PDFSelection *)selectionForWordAtPoint:(NSPoint)point { return nil; }
- (PDFSelection *)selectionForLineAtPoint:(NSPoint)point { return nil; }
- (PDFSelection *)selectionFromPoint:(NSPoint)startPoint toPoint:(NSPoint)endPoint { return nil; }
- (PDFSelection *)selectionForRange:(NSRange)range { return nil; }
@end
