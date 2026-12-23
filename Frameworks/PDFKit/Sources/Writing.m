#import "Internal.h"

// New files, which Core Graphics writes. It has no way to write annotations, so that they become part of the page's contents,
// apart from links, which stay links.

/// Where the contents of a page go. A page that is turned is written upright.
static CGAffineTransform Placement(PDFPage *page) { return page.rotation ? [page transformForBox:kPDFDisplayBoxMediaBox] : CGAffineTransformIdentity; }

static CGPoint TopLeft(PDFDestination *destination) {
    CGPoint point = destination.point;
    CGRect box = [destination.page boundsForBox:kPDFDisplayBoxCropBox];
    if (point.x == kPDFDestinationUnspecifiedValue) point.x = CGRectGetMinX(box);
    if (point.y == kPDFDestinationUnspecifiedValue) point.y = CGRectGetMaxY(box);
    return CGPointApplyAffineTransform(point, Placement(destination.page));
}

/// An item as Core Graphics takes it. Each one needs a destination, or it is left out with its children, so that
/// one that goes nowhere has the place of its first child, or else the first page.
/// The root has only children: with a title, no outline is written.
static NSDictionary *OutlineItem(PDFOutline *item, NSArray<PDFPage *> *pages, BOOL isRoot) {
    NSMutableDictionary *result = [NSMutableDictionary new];
    NSMutableArray *children = [NSMutableArray new];
    for (NSUInteger i = 0; i < item.numberOfChildren; i++) [children addObject:OutlineItem([item childAtIndex:i], pages, NO)];
    if (children.count) result[(__bridge NSString *)kCGPDFOutlineChildren] = children;
    if (isRoot) return result;
    result[(__bridge NSString *)kCGPDFOutlineTitle] = item.label ?: @"";
    result[(__bridge NSString *)kCGPDFOutlineDestination] = children.firstObject[(__bridge NSString *)kCGPDFOutlineDestination] ?: @1;
    PDFDestination *destination = item.destination;
    NSUInteger index = destination.page ? [pages indexOfObjectIdenticalTo:destination.page] : NSNotFound;
    if (index != NSNotFound) {
        result[(__bridge NSString *)kCGPDFOutlineDestination] = @(index + 1);
        // The part of the page that is right of the point and below it.
        CGPoint point = TopLeft(destination);
        CGRect box = CGRectApplyAffineTransform([destination.page boundsForBox:kPDFDisplayBoxCropBox], Placement(destination.page));
        CGRect part = CGRectMake(point.x, CGRectGetMinY(box), CGRectGetMaxX(box) - point.x, point.y - CGRectGetMinY(box));
        BOOL isPart = part.size.width > 0 && part.size.height > 0 && !CGRectEqualToRect(part, box);
        if (isPart) result[(__bridge NSString *)kCGPDFOutlineDestinationRect] = CFBridgingRelease(CGRectCreateDictionaryRepresentation(part));
    } else if ([item.action isKindOfClass:PDFActionURL.class] && ((PDFActionURL *)item.action).URL) {
        result[(__bridge NSString *)kCGPDFOutlineDestination] = ((PDFActionURL *)item.action).URL;
    }
    return result;
}

static NSDictionary *Information(NSDictionary *attributes, NSDictionary *options) {
    NSMutableDictionary *result = [NSMutableDictionary new];
    NSDictionary *keys = @{
        PDFDocumentTitleAttribute: (__bridge id)kCGPDFContextTitle, PDFDocumentAuthorAttribute: (__bridge id)kCGPDFContextAuthor,
        PDFDocumentSubjectAttribute: (__bridge id)kCGPDFContextSubject, PDFDocumentCreatorAttribute: (__bridge id)kCGPDFContextCreator,
        PDFDocumentKeywordsAttribute: (__bridge id)kCGPDFContextKeywords,
    };
    [keys enumerateKeysAndObjectsUsingBlock:^(id key, id name, BOOL *stop) { result[name] = attributes[key]; }];
    result[(__bridge id)kCGPDFContextOwnerPassword] = options[PDFDocumentOwnerPasswordOption];
    result[(__bridge id)kCGPDFContextUserPassword] = options[PDFDocumentUserPasswordOption];
    result[(__bridge id)kCGPDFContextAccessPermissions] = options[PDFDocumentAccessPermissionsOption];
    return result;
}

NSData *PDFWritePages(NSArray<PDFPage *> *pages, NSDictionary *attributes, PDFOutline *outline, NSDictionary *options, void (^willWrite)(NSUInteger), void (^didWrite)(NSUInteger)) {
    NSMutableData *data = [NSMutableData new];
    CGDataConsumerRef consumer = CGDataConsumerCreateWithCFData((__bridge CFMutableDataRef)data);
    CGContextRef context = CGPDFContextCreate(consumer, NULL, (__bridge CFDictionaryRef)Information(attributes, options));
    CGDataConsumerRelease(consumer);
    if (!context) return nil;

    // The places that links go to have names, which the pages that they are in tell.
    NSMutableDictionary<NSNumber *, NSMutableArray *> *places = [NSMutableDictionary new];
    NSMapTable<PDFAnnotation *, NSString *> *names = [NSMapTable strongToStrongObjectsMapTable];
    for (PDFPage *page in pages) {
        for (PDFAnnotation *link in page.annotations) {
            PDFDestination *destination = [link.type isEqual:@"Link"] ? link.destination : nil;
            NSUInteger index = destination.page ? [pages indexOfObjectIdenticalTo:destination.page] : NSNotFound;
            if (index == NSNotFound) continue;
            NSString *name = [NSString stringWithFormat:@"place%lu", names.count];
            [names setObject:name forKey:link];
            if (!places[@(index)]) places[@(index)] = [NSMutableArray new];
            [places[@(index)] addObject:@[name, [NSValue valueWithPoint:TopLeft(destination)]]];
        }
    }

    [pages enumerateObjectsUsingBlock:^(PDFPage *page, NSUInteger index, BOOL *stop) {
        if (willWrite) willWrite(index);
        CGAffineTransform placement = Placement(page);
        NSMutableDictionary *boxes = [NSMutableDictionary new];
        NSArray *keys = @[(__bridge id)kCGPDFContextMediaBox, (__bridge id)kCGPDFContextCropBox, (__bridge id)kCGPDFContextBleedBox, (__bridge id)kCGPDFContextTrimBox, (__bridge id)kCGPDFContextArtBox];
        for (NSUInteger box = 0; box < keys.count; box++) {
            CGRect rect = CGRectApplyAffineTransform([page boundsForBox:(PDFDisplayBox)box], placement);
            boxes[keys[box]] = [NSData dataWithBytes:&rect length:sizeof rect];
        }
        CGPDFContextBeginPage(context, (__bridge CFDictionaryRef)boxes);
        for (NSArray *place in places[@(index)]) CGPDFContextAddDestinationAtPoint(context, (__bridge CFStringRef)place[0], [place[1] pointValue]);
        CGContextSaveGState(context);
        CGContextConcatCTM(context, placement);
        [page drawContentInContext:context];
        CGContextRestoreGState(context);
        // An annotation draws itself where the media box has its corner at 0.
        CGPoint corner = page.rotation ? CGPointZero : [page boundsForBox:kPDFDisplayBoxMediaBox].origin;
        for (PDFAnnotation *annotation in page.annotations) {
            CGRect rect = CGRectApplyAffineTransform(annotation.bounds, placement);
            NSString *name = [names objectForKey:annotation];
            if (name) CGPDFContextSetDestinationForRect(context, (__bridge CFStringRef)name, rect);
            else if (annotation.URL) CGPDFContextSetURLForRect(context, (__bridge CFURLRef)annotation.URL, rect);
            if (!annotation.shouldDisplay) continue;
            CGContextSaveGState(context);
            CGContextTranslateCTM(context, corner.x, corner.y);
            [annotation drawWithBox:kPDFDisplayBoxMediaBox inContext:context];
            CGContextRestoreGState(context);
        }
        CGPDFContextEndPage(context);
        if (didWrite) didWrite(index);
    }];
    if (outline.numberOfChildren) CGPDFContextSetOutline(context, (__bridge CFDictionaryRef)OutlineItem(outline, pages, YES));
    CGPDFContextClose(context);
    CGContextRelease(context);
    return data;
}

#pragma mark Printing

/// The pages below each other, each on a paper of its own.
HIDDEN @interface PDFPaperView : NSView
@end
@implementation PDFPaperView {
    PDFDocument *_document;
    NSSize _paper;
    NSRect _area;
    PDFPrintScalingMode _scaling;
    BOOL _rotates;
}
- (instancetype)initWithDocument:(PDFDocument *)document info:(NSPrintInfo *)info scaling:(PDFPrintScalingMode)scaling rotates:(BOOL)rotates {
    NSSize paper = info.paperSize;
    if ((self = [super initWithFrame:NSMakeRect(0, 0, paper.width, paper.height * document.pageCount)])) {
        _document = document;
        _paper = paper;
        _area = info.imageablePageBounds;
        if (NSIsEmptyRect(_area)) _area = (NSRect){NSZeroPoint, paper};
        _scaling = scaling;
        _rotates = rotates;
    }
    return self;
}
- (BOOL)knowsPageRange:(NSRangePointer)range {
    *range = NSMakeRange(1, _document.pageCount);
    return YES;
}
- (NSRect)rectForPage:(NSInteger)number { return NSMakeRect(0, self.bounds.size.height - _paper.height * number, _paper.width, _paper.height); }
- (void)drawRect:(NSRect)dirty {
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    for (NSInteger number = 1; number <= (NSInteger)_document.pageCount; number++) {
        NSRect paper = [self rectForPage:number];
        if (!NSIntersectsRect(paper, dirty)) continue;
        PDFPage *page = [_document pageAtIndex:(NSUInteger)number - 1];
        CGSize size = PDFTurnedSize(page, kPDFDisplayBoxCropBox);
        if (size.width <= 0 || size.height <= 0) continue;
        // A page that lies down is turned on a paper that stands, and the other way around.
        BOOL turns = _rotates && (size.width > size.height) != (_area.size.width > _area.size.height) && size.width != size.height;
        CGSize shown = turns ? CGSizeMake(size.height, size.width) : size;
        CGFloat scale = _scaling == kPDFPrintPageScaleNone ? 1 : MIN(_area.size.width / shown.width, _area.size.height / shown.height);
        if (_scaling == kPDFPrintPageScaleDownToFit) scale = MIN(scale, 1);
        CGContextSaveGState(context);
        CGContextTranslateCTM(context, NSMinX(paper) + NSMidX(_area), NSMinY(paper) + NSMidY(_area));
        if (turns) CGContextRotateCTM(context, M_PI_2);
        CGContextScaleCTM(context, scale, scale);
        CGContextTranslateCTM(context, -size.width / 2, -size.height / 2);
        [page drawWithBox:kPDFDisplayBoxCropBox toContext:context];
        CGContextRestoreGState(context);
    }
}
@end

NSView *PDFPrintingView(PDFDocument *document, NSPrintInfo *info, PDFPrintScalingMode scaling, BOOL rotates) {
    return [[PDFPaperView alloc] initWithDocument:document info:info scaling:scaling rotates:rotates];
}
