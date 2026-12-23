#import "Internal.h"

/// Draws small pictures of the pages, in rows from the top.
HIDDEN @interface PDFThumbnailsView : NSView
@property (nonatomic, weak) PDFThumbnailView *owner;
@property (nonatomic) NSMapTable<PDFPage *, NSImage *> *images;
@end

@interface PDFThumbnailView ()
- (void)selectPage:(PDFPage *)page extending:(BOOL)extending;
- (NSRect)frameOfPageAtIndex:(NSUInteger)index;
@end

/// The space around a picture, and the height of the number below it.
static const CGFloat Space = 8, LabelHeight = 16;

@implementation PDFThumbnailView {
    NSScrollView *_scrollView;
    PDFThumbnailsView *_thumbnails;
    NSArray<PDFPage *> *_selectedPages;
}
- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) [self setUp];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        for (NSView *view in [self.subviews copy]) if ([view isKindOfClass:NSScrollView.class]) [view removeFromSuperview];
        [self setUp];
    }
    return self;
}
- (void)setUp {
    _thumbnailSize = NSMakeSize(80, 100);
    _maximumNumberOfColumns = 1;
    _backgroundColor = NSColor.clearColor;
    _scrollView = [[NSScrollView alloc] initWithFrame:self.bounds];
    _scrollView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    _scrollView.hasVerticalScroller = YES;
    _scrollView.autohidesScrollers = YES;
    _scrollView.borderType = NSNoBorder;
    _scrollView.drawsBackground = NO;
    _thumbnails = [[PDFThumbnailsView alloc] initWithFrame:NSZeroRect];
    _thumbnails.owner = self;
    _thumbnails.images = [NSMapTable weakToStrongObjectsMapTable];
    _scrollView.documentView = _thumbnails;
    [self addSubview:_scrollView];
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; }

- (void)setPDFView:(PDFView *)view {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center removeObserver:self];
    _PDFView = view;
    _selectedPages = view ? @[] : nil;
    if (view) {
        [center addObserver:self selector:@selector(documentChanged:) name:PDFViewDocumentChangedNotification object:view];
        [center addObserver:self selector:@selector(pageChanged:) name:PDFViewPageChangedNotification object:view];
    }
    [self observeDocument];
}
- (void)observeDocument {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    for (NSNotificationName name in @[PDFDocumentChangedContents, PDFDocumentDidUnlockNotification]) {
        [center removeObserver:self name:name object:nil];
        PDFDocument *document = _PDFView.document;
        if (document) [center addObserver:self selector:@selector(contentsChanged:) name:name object:document];
    }
    [_thumbnails.images removeAllObjects];
    [self arrange];
}
- (void)documentChanged:(NSNotification *)notification {
    _selectedPages = @[];
    [self observeDocument];
}
- (void)contentsChanged:(NSNotification *)notification {
    [_thumbnails.images removeAllObjects];
    [self arrange];
}
- (void)pageChanged:(NSNotification *)notification {
    PDFPage *page = _PDFView.currentPage;
    if (!page || [_selectedPages containsObject:page]) return;
    _selectedPages = @[page];
    [_thumbnails scrollRectToVisible:[self frameOfPageAtIndex:[page.document indexForPage:page]]];
    _thumbnails.needsDisplay = YES;
}
- (NSArray<PDFPage *> *)selectedPages { return _selectedPages; }
- (void)selectPage:(PDFPage *)page extending:(BOOL)extending {
    if (extending && _allowsMultipleSelection) {
        NSMutableArray *pages = [_selectedPages mutableCopy];
        [pages containsObject:page] ? [pages removeObject:page] : [pages addObject:page];
        _selectedPages = pages;
    } else {
        _selectedPages = @[page];
    }
    _thumbnails.needsDisplay = YES;
    [_PDFView goToPage:page];
}

/// As many as fit, up to the limit. A limit of 0 is none.
- (NSUInteger)columns {
    NSUInteger fitting = (NSUInteger)MAX(1, floor(_scrollView.contentSize.width / (_thumbnailSize.width + 2 * Space)));
    return _maximumNumberOfColumns ? MIN(fitting, _maximumNumberOfColumns) : fitting;
}
- (NSSize)cellSize { return NSMakeSize(_scrollView.contentSize.width / [self columns], _thumbnailSize.height + LabelHeight + 2 * Space); }
- (NSRect)frameOfPageAtIndex:(NSUInteger)index {
    NSSize cell = [self cellSize];
    return NSMakeRect(index % [self columns] * cell.width, index / [self columns] * cell.height, cell.width, cell.height);
}
- (void)arrange {
    NSUInteger rows = (_PDFView.document.pageCount + [self columns] - 1) / [self columns];
    [_thumbnails setFrameSize:NSMakeSize(_scrollView.contentSize.width, MAX(rows * [self cellSize].height, _scrollView.contentSize.height))];
    _thumbnails.needsDisplay = YES;
}
- (void)setFrameSize:(NSSize)size {
    [super setFrameSize:size];
    [self arrange];
}
- (void)drawRect:(NSRect)rect {
    [_backgroundColor set];
    NSRectFillUsingOperation(rect, NSCompositingOperationSourceOver);
}
- (void)setBackgroundColor:(NSColor *)color { _backgroundColor = [color copy]; self.needsDisplay = YES; }
- (void)setThumbnailSize:(NSSize)size {
    _thumbnailSize = size;
    [_thumbnails.images removeAllObjects];
    [self arrange];
}
- (void)setMaximumNumberOfColumns:(NSUInteger)columns { _maximumNumberOfColumns = columns; [self arrange]; }
- (void)setLabelFont:(NSFont *)font { _labelFont = [font copy]; _thumbnails.needsDisplay = YES; }
@end

@implementation PDFThumbnailsView
- (BOOL)isFlipped { return YES; }
- (void)drawRect:(NSRect)rect {
    PDFThumbnailView *owner = _owner;
    PDFDocument *document = owner.PDFView.document;
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.alignment = NSTextAlignmentCenter;
    NSDictionary *attributes = @{NSFontAttributeName: owner.labelFont ?: [NSFont systemFontOfSize:NSFont.smallSystemFontSize], NSParagraphStyleAttributeName: style, NSForegroundColorAttributeName: NSColor.labelColor};
    for (NSUInteger i = 0; i < document.pageCount; i++) {
        NSRect cell = [owner frameOfPageAtIndex:i];
        if (!NSIntersectsRect(cell, rect)) continue;
        PDFPage *page = [document pageAtIndex:i];
        NSImage *image = [_images objectForKey:page];
        if (!image) {
            image = [page thumbnailOfSize:owner.thumbnailSize forBox:owner.PDFView.displayBox];
            [_images setObject:image forKey:page];
        }
        NSSize size = image.size;
        NSRect picture = NSMakeRect(NSMidX(cell) - size.width / 2, NSMinY(cell) + Space + (owner.thumbnailSize.height - size.height) / 2, size.width, size.height);
        if ([owner.selectedPages containsObject:page]) {
            [NSColor.selectedContentBackgroundColor setFill];
            [[NSBezierPath bezierPathWithRoundedRect:NSInsetRect(picture, -4, -4) xRadius:4 yRadius:4] fill];
        }
        [image drawInRect:picture fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1 respectFlipped:YES hints:nil];
        [[NSString stringWithFormat:@"%lu", i + 1] drawInRect:NSMakeRect(NSMinX(cell), NSMaxY(cell) - Space - LabelHeight + 4, cell.size.width, LabelHeight) withAttributes:attributes];
    }
}
- (void)mouseDown:(NSEvent *)event {
    PDFThumbnailView *owner = _owner;
    PDFDocument *document = owner.PDFView.document;
    NSPoint point = [self convertPoint:event.locationInWindow fromView:nil];
    for (NSUInteger i = 0; i < document.pageCount; i++)
        if (NSPointInRect(point, [owner frameOfPageAtIndex:i])) return [owner selectPage:(id _Nonnull)[document pageAtIndex:i] extending:(event.modifierFlags & NSEventModifierFlagCommand) != 0];
}
@end
