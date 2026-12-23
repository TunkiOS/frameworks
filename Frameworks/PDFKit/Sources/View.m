#import "Internal.h"

/// Keeps pages that are smaller than the view in its middle.
HIDDEN @interface PDFPagesClipView : NSClipView
@end
@implementation PDFPagesClipView
- (NSRect)constrainBoundsRect:(NSRect)proposed {
    NSRect result = [super constrainBoundsRect:proposed], all = self.documentView.frame;
    if (proposed.size.width > all.size.width) result.origin.x = NSMidX(all) - proposed.size.width / 2;
    if (proposed.size.height > all.size.height) result.origin.y = NSMidY(all) - proposed.size.height / 2;
    return result;
}
@end

/// Shows the pages. Its coordinates are points of the pages, whatever the scale is.
HIDDEN @interface PDFPagesView : NSView <NSTextFieldDelegate>
@property (nonatomic, weak) PDFView *owner;
@end

/// What a view keeps besides its properties.
HIDDEN @interface PDFViewPrivate : NSObject
@property (nonatomic) NSScrollView *scrollView;
@property (nonatomic) PDFPagesView *pagesView;
@property (nonatomic) PDFPage *currentPage;
@property (nonatomic) id layout, history;
/// The index of the page that the layout was made for.
@property (nonatomic) NSInteger layoutPage;
@property (nonatomic, copy) NSArray<PDFPage *> *visiblePages;
/// The view scrolls by itself, which doesn't change the current page.
@property (nonatomic) BOOL isMoving, hasOwnMaximum, willPostHistory;
@property (nonatomic) BOOL antialiases, enablesDataDetectors, allowsDragging;
@property (nonatomic) CGFloat greekingThreshold;
/// The views that a program puts over pages.
@property (nonatomic) NSMapTable<PDFPage *, NSView *> *overlays;
@end
@implementation PDFViewPrivate
@end

@interface PDFView ()
- (NSRect)frameOfPage:(PDFPage *)page;
- (void)clickAnnotation:(PDFAnnotation *)annotation onPage:(PDFPage *)page;
- (void)drawPagesInRect:(NSRect)rect context:(CGContextRef)context;
@end

@implementation PDFView
@synthesize document = _document, currentSelection = _currentSelection, displayMode = _displayMode, displayDirection = _displayDirection;

+ (BOOL)requiresConstraintBasedLayout { return NO; }
- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) [self setUp];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        // The view makes its own scroll view.
        for (NSView *view in [self.subviews copy]) if ([view isKindOfClass:NSScrollView.class]) [view removeFromSuperview];
        [self setUp];
    }
    return self;
}
- (void)setUp {
    _private = [PDFViewPrivate new];
    _private.antialiases = YES;
    _private.history = PDFHistoryCreate();
    _private.overlays = [NSMapTable strongToStrongObjectsMapTable];
    _private.visiblePages = @[];
    _private.layoutPage = -1;
    _displayMode = kPDFDisplaySinglePageContinuous;
    _displaysPageBreaks = YES;
    _pageBreakMargins = NSEdgeInsetsMake(4.75, 4, 4.75, 4);
    _displayBox = kPDFDisplayBoxCropBox;
    _backgroundColor = NSColor.underPageBackgroundColor;
    _interpolationQuality = kPDFInterpolationQualityHigh;
    _pageShadowsEnabled = YES;
    _scaleFactor = 1;
    _minScaleFactor = 0.1;
    _maxScaleFactor = 20;

    NSScrollView *scrollView = [[NSScrollView alloc] initWithFrame:self.bounds];
    scrollView.contentView = [[PDFPagesClipView alloc] initWithFrame:self.bounds];
    scrollView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scrollView.hasVerticalScroller = scrollView.hasHorizontalScroller = YES;
    scrollView.autohidesScrollers = YES;
    scrollView.borderType = NSNoBorder;
    scrollView.backgroundColor = _backgroundColor;
    scrollView.contentView.postsBoundsChangedNotifications = YES;
    [self addSubview:scrollView];
    _private.scrollView = scrollView;
    _private.pagesView = [[PDFPagesView alloc] initWithFrame:NSZeroRect];
    _private.pagesView.owner = self;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didScroll:) name:NSViewBoundsDidChangeNotification object:scrollView.contentView];
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; }

- (BOOL)acceptsFirstResponder { return YES; }
- (void)setFrameSize:(NSSize)size {
    // The current page stays, even if there is more to see of another one now.
    _private.isMoving = YES;
    [super setFrameSize:size];
    _private.isMoving = NO;
    if (_autoScales) [self fit];
    [self updateVisiblePages];
}
- (void)post:(NSNotificationName)name { [NSNotificationCenter.defaultCenter postNotificationName:name object:self]; }

#pragma mark Document

- (void)setDocument:(PDFDocument *)document {
    if (document == _document) return;
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    for (NSNotificationName name in @[PDFDocumentChangedContents, PDFDocumentDidUnlockNotification]) {
        if (_document) [center removeObserver:self name:name object:_document];
        if (document) [center addObserver:self selector:@selector(documentDidChange:) name:name object:document];
    }
    _document = document;
    _currentSelection = nil;
    _highlightedSelections = nil;
    _private.history = PDFHistoryCreate();
    _private.currentPage = [document pageAtIndex:0];
    if (!document) _scaleFactor = 1;
    _private.scrollView.documentView = document ? _private.pagesView : nil;
    [self layoutDocumentView];
    // The space above the first page is seen at first.
    if (document) {
        _private.isMoving = YES;
        [self scrollTop:NSMakePoint(0, PDFLayoutGetSize(_private.layout).height)];
        _private.isMoving = NO;
        [self updateVisiblePages];
    }
    [self post:PDFViewDocumentChangedNotification];
    if (document) [self post:PDFViewPageChangedNotification];
}
- (void)documentDidChange:(NSNotification *)notification {
    PDFPage *current = _private.currentPage;
    if (!current || [_document indexForPage:current] == NSNotFound) {
        _private.currentPage = [_document pageAtIndex:0];
        if (current != _private.currentPage) [self post:PDFViewPageChangedNotification];
    }
    [self layoutDocumentView];
}
- (NSView *)documentView { return _private.scrollView.documentView; }

#pragma mark Layout

- (PDFLayoutOptions)options {
    PDFLayoutOptions options = {.mode = _displayMode, .isHorizontal = _displayDirection == kPDFDisplayDirectionHorizontal, .isBook = _displaysAsBook, .isRightToLeft = _displaysRTL};
    if (_displaysPageBreaks) {
        options.top = _pageBreakMargins.top;
        options.left = _pageBreakMargins.left;
        options.bottom = _pageBreakMargins.bottom;
        options.right = _pageBreakMargins.right;
    }
    return options;
}
- (NSInteger)currentIndex {
    NSUInteger index = _private.currentPage ? [_document indexForPage:_private.currentPage] : NSNotFound;
    return index == NSNotFound ? -1 : (NSInteger)index;
}
- (void)layoutDocumentView {
    NSMutableArray<NSValue *> *sizes = [NSMutableArray new];
    for (NSUInteger i = 0; i < _document.pageCount; i++) [sizes addObject:[NSValue valueWithSize:PDFTurnedSize([_document pageAtIndex:i], _displayBox)]];
    PDFLayoutOptions options = [self options];
    _private.layoutPage = [self currentIndex];
    _private.layout = PDFLayoutCreate(sizes, _private.layoutPage, &options);
    if (_autoScales) [self fit];
    [self resizePages];
}
/// Gives the pages the room that they need at the scale, and keeps the place that is seen.
- (void)resizePages {
    PDFPagesView *pagesView = _private.pagesView;
    NSSize size = PDFLayoutGetSize(_private.layout);
    NSRect seen = [pagesView visibleRect];
    NSPoint top = NSMakePoint(NSMinX(seen), NSMaxY(seen));
    NSSize old = pagesView.bounds.size;
    BOOL hadPlace = !NSIsEmptyRect(seen) && NSEqualSizes(old, size);
    _private.isMoving = YES;
    [pagesView setFrameSize:NSMakeSize(size.width * _scaleFactor, size.height * _scaleFactor)];
    if (size.width > 0 && size.height > 0) [pagesView setBoundsSize:size];
    if (hadPlace) [self scrollTop:top];
    // A page that was seen with others at a small scale is still seen at a large one.
    NSRect current = [self frameOfPage:_private.currentPage];
    if (!CGRectIsNull(current) && !NSIntersectsRect(current, pagesView.visibleRect)) [self scrollTop:NSMakePoint(NSMinX(current), NSMaxY(current))];
    _private.isMoving = NO;
    pagesView.needsDisplay = YES;
    [self updateVisiblePages];
}
/// Scrolls so that a point of the pages is in the upper left corner, or as near to it as it can be.
- (void)scrollTop:(NSPoint)point {
    if (!self.documentView) return;
    NSClipView *clip = _private.scrollView.contentView;
    NSPoint corner = [_private.pagesView convertPoint:point toView:clip];
    NSRect bounds = clip.bounds;
    BOOL isFlipped = clip.isFlipped;
    bounds.origin = NSMakePoint(corner.x, isFlipped ? corner.y : corner.y - bounds.size.height);
    [clip scrollToPoint:[clip constrainBoundsRect:bounds].origin];
    [_private.scrollView reflectScrolledClipView:clip];
}
- (NSRect)frameOfPage:(PDFPage *)page {
    NSUInteger index = page ? [_document indexForPage:page] : NSNotFound;
    return index == NSNotFound || !_private.layout ? NSRectFromCGRect(CGRectNull) : PDFLayoutGetFrame(_private.layout, (NSInteger)index);
}
- (NSSize)rowSizeForPage:(PDFPage *)page {
    NSUInteger index = [_document indexForPage:page];
    if (index == NSNotFound || !_private.layout) return NSZeroSize;
    CGSize size = PDFLayoutGetRowSize(_private.layout, (NSInteger)index);
    return NSMakeSize(size.width * _scaleFactor, size.height * _scaleFactor);
}

- (void)didScroll:(NSNotification *)notification {
    if (_private.isMoving) return;
    [self updateVisiblePages];
    NSInteger index = _private.layout ? PDFLayoutGetMainPage(_private.layout, _private.pagesView.visibleRect) : -1;
    if (index >= 0 && index != [self currentIndex]) {
        _private.currentPage = [_document pageAtIndex:(NSUInteger)index];
        [self post:PDFViewPageChangedNotification];
    }
}
- (void)updateVisiblePages {
    NSMutableArray<PDFPage *> *pages = [NSMutableArray new];
    if (_document && _private.layout) {
        [PDFLayoutCopyPages(_private.layout, _private.pagesView.visibleRect) enumerateIndexesUsingBlock:^(NSUInteger index, BOOL *stop) {
            PDFPage *page = [self->_document pageAtIndex:index];
            if (page) [pages addObject:page];
        }];
    }
    [self updateOverlays:pages];
    if ([pages isEqual:_private.visiblePages]) return;
    _private.visiblePages = pages;
    [self post:PDFViewVisiblePagesChangedNotification];
}
- (NSArray<PDFPage *> *)visiblePages { return _private.visiblePages; }

/// Puts the program's views over the pages that are seen.
- (void)updateOverlays:(NSArray<PDFPage *> *)pages {
    id<PDFPageOverlayViewProvider> provider = _pageOverlayViewProvider;
    NSMapTable<PDFPage *, NSView *> *overlays = _private.overlays;
    for (PDFPage *page in overlays.keyEnumerator.allObjects) {
        if (provider && [pages containsObject:page]) continue;
        NSView *view = [overlays objectForKey:page];
        if ([provider respondsToSelector:@selector(pdfView:willEndDisplayingOverlayView:forPage:)]) [provider pdfView:self willEndDisplayingOverlayView:view forPage:page];
        [view removeFromSuperview];
        [overlays removeObjectForKey:page];
    }
    if (!provider) return;
    for (PDFPage *page in pages) {
        NSView *view = [overlays objectForKey:page];
        if (!view) {
            view = [provider pdfView:self overlayViewForPage:page];
            if (!view) continue;
            [overlays setObject:view forKey:page];
            if ([provider respondsToSelector:@selector(pdfView:willDisplayOverlayView:forPage:)]) [provider pdfView:self willDisplayOverlayView:view forPage:page];
            [_private.pagesView addSubview:view];
        }
        view.frame = [self frameOfPage:page];
    }
}
- (void)setPageOverlayViewProvider:(id<PDFPageOverlayViewProvider>)provider {
    [self updateOverlays:@[]];
    _pageOverlayViewProvider = provider;
    [self updateOverlays:_private.visiblePages];
}

- (void)relayout { if (_document) [self layoutDocumentView]; }
- (void)setDisplayMode:(PDFDisplayMode)mode {
    if (mode < kPDFDisplaySinglePage || mode > kPDFDisplayTwoUpContinuous || mode == _displayMode) return;
    _displayMode = mode;
    [self relayout];
    if (_private.currentPage) [self showPage:_private.currentPage at:nil];
    [self post:PDFViewDisplayModeChangedNotification];
}
- (void)setDisplayDirection:(PDFDisplayDirection)direction { _displayDirection = direction; [self relayout]; }
- (void)setDisplaysPageBreaks:(BOOL)displays { _displaysPageBreaks = displays; [self relayout]; }
- (void)setPageBreakMargins:(NSEdgeInsets)margins { _pageBreakMargins = margins; [self relayout]; }
- (void)setDisplaysAsBook:(BOOL)isBook { _displaysAsBook = isBook; [self relayout]; }
- (void)setDisplaysRTL:(BOOL)isRightToLeft { _displaysRTL = isRightToLeft; [self relayout]; }
- (void)setDisplayBox:(PDFDisplayBox)box {
    if (box < kPDFDisplayBoxMediaBox || box > kPDFDisplayBoxArtBox || box == _displayBox) return;
    _displayBox = box;
    [self relayout];
    [self post:PDFViewDisplayBoxChangedNotification];
}

#pragma mark Navigation

/// Shows a page without remembering where the view was. `point` is where on the page to go, or nil for its top.
- (void)showPage:(PDFPage *)page at:(NSValue *)point {
    BOOL isNew = page != _private.currentPage;
    _private.currentPage = page;
    NSInteger index = [self currentIndex];
    if (CGRectIsNull([self frameOfPage:page])) {
        [self layoutDocumentView];
    }
    NSRect frame = [self frameOfPage:page];
    NSPoint top = NSMakePoint(NSMinX(frame) - ([self options].left), NSMaxY(frame));
    if (point) {
        CGPoint inPage = CGPointApplyAffineTransform(point.pointValue, [page transformForBox:_displayBox]);
        top = NSMakePoint(NSMinX(frame) + inPage.x, NSMinY(frame) + inPage.y);
    }
    _private.isMoving = YES;
    [self scrollTop:top];
    _private.isMoving = NO;
    [self updateVisiblePages];
    _private.pagesView.needsDisplay = YES;
    if (isNew && index >= 0) [self post:PDFViewPageChangedNotification];
}
/// History changes together with what else happens in a turn of the run loop.
- (void)postHistory {
    if (_private.willPostHistory) return;
    _private.willPostHistory = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        self->_private.willPostHistory = NO;
        [self post:PDFViewChangedHistoryNotification];
    });
}
- (void)goToPage:(PDFPage *)page at:(NSValue *)point {
    if (!page || [_document indexForPage:page] == NSNotFound) return;
    NSInteger current = [self currentIndex];
    if (page != _private.currentPage && current >= 0) {
        PDFHistoryLeave(_private.history, current);
        [self postHistory];
    }
    [self showPage:page at:point];
}
- (PDFPage *)currentPage { return _private.currentPage; }
- (void)goToPage:(PDFPage *)page { [self goToPage:page at:nil]; }
- (NSInteger)pageByStep:(NSInteger)step {
    PDFLayoutOptions options = [self options];
    return _private.currentPage ? PDFStepPage([self currentIndex], step, (NSInteger)_document.pageCount, &options) : -1;
}
- (BOOL)canGoToFirstPage { return [self currentIndex] > 0; }
- (BOOL)canGoToLastPage { return _document.pageCount && [self currentIndex] < (NSInteger)_document.pageCount - 1; }
- (BOOL)canGoToNextPage { return [self pageByStep:1] >= 0; }
- (BOOL)canGoToPreviousPage { return [self pageByStep:-1] >= 0; }
- (void)goToFirstPage:(id)sender { if (self.canGoToFirstPage) [self goToPage:(id _Nonnull)[_document pageAtIndex:0]]; }
- (void)goToLastPage:(id)sender { if (self.canGoToLastPage) [self goToPage:(id _Nonnull)[_document pageAtIndex:_document.pageCount - 1]]; }
- (void)goToNextPage:(id)sender { if (self.canGoToNextPage) [self goToPage:(id _Nonnull)[_document pageAtIndex:(NSUInteger)[self pageByStep:1]]]; }
- (void)goToPreviousPage:(id)sender { if (self.canGoToPreviousPage) [self goToPage:(id _Nonnull)[_document pageAtIndex:(NSUInteger)[self pageByStep:-1]]]; }
- (BOOL)canGoBack { return PDFHistoryCanGo(_private.history, YES); }
- (BOOL)canGoForward { return PDFHistoryCanGo(_private.history, NO); }
- (void)travelBack:(BOOL)back {
    if (!PDFHistoryCanGo(_private.history, back)) return;
    NSInteger index = PDFHistoryGo(_private.history, back, MAX([self currentIndex], 0));
    PDFPage *page = index >= 0 ? [_document pageAtIndex:(NSUInteger)index] : nil;
    if (page) [self showPage:page at:nil];
    [self postHistory];
}
- (void)goBack:(id)sender { [self travelBack:YES]; }
- (void)goForward:(id)sender { [self travelBack:NO]; }

/// What is in the upper left corner of the view, on the page that is nearest to it.
- (PDFDestination *)currentDestination {
    if (!_private.currentPage) return nil;
    NSPoint corner = NSMakePoint(0, self.bounds.size.height);
    PDFPage *page = [self pageForPoint:corner nearest:YES] ?: _private.currentPage;
    return [[PDFDestination alloc] initWithPage:(id _Nonnull)page atPoint:[self convertPoint:corner toPage:(id _Nonnull)page]];
}
- (void)goToDestination:(PDFDestination *)destination {
    PDFPage *page = destination.page;
    if (!page || [_document indexForPage:page] == NSNotFound) return;
    if (destination.zoom != kPDFDestinationUnspecifiedValue && destination.zoom > 0) self.scaleFactor = destination.zoom;
    NSPoint point = destination.point;
    BOOL hasX = point.x != kPDFDestinationUnspecifiedValue, hasY = point.y != kPDFDestinationUnspecifiedValue;
    CGRect box = [page boundsForBox:_displayBox];
    if (!hasX) point.x = CGRectGetMinX(box);
    if (!hasY) point.y = CGRectGetMaxY(box);
    [self goToPage:page at:hasX || hasY ? [NSValue valueWithPoint:point] : nil];
}
/// Scrolls only as far as it takes to see the rectangle.
- (void)goToRect:(NSRect)rect onPage:(PDFPage *)page {
    if (!page || [_document indexForPage:page] == NSNotFound) return;
    if (page != _private.currentPage) [self goToPage:page];
    NSRect frame = [self frameOfPage:page];
    CGRect place = CGRectOffset(CGRectApplyAffineTransform(rect, [page transformForBox:_displayBox]), NSMinX(frame), NSMinY(frame));
    _private.isMoving = YES;
    [_private.pagesView scrollRectToVisible:place];
    _private.isMoving = NO;
    [self updateVisiblePages];
}
- (void)goToSelection:(PDFSelection *)selection {
    PDFPage *page = selection.pages.firstObject;
    if (page) [self goToRect:[selection boundsForPage:page] onPage:page];
}

#pragma mark Scale

/// QUIRK: a scale can be up to 100 although the largest one reads as 20, until a program sets it. Observed on macOS 27.0, and
/// pinned by the public tests ("zooming").
- (CGFloat)largestScale { return _private.hasOwnMaximum ? _maxScaleFactor : 100; }
- (void)applyScale:(CGFloat)scale {
    scale = PDFLimitedScale(scale, _minScaleFactor, [self largestScale]);
    if (scale <= 0) return;
    id<PDFViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(PDFViewWillChangeScaleFactor:toScale:)]) {
        CGFloat other = [delegate PDFViewWillChangeScaleFactor:self toScale:scale];
        if (other > 0) scale = other;
    }
    if (scale == _scaleFactor) return;
    _scaleFactor = scale;
    if (_private.layout) [self resizePages];
    [self post:PDFViewScaleChangedNotification];
}
- (void)setScaleFactor:(CGFloat)scale {
    if (!(scale > 0)) return;
    _autoScales = NO;
    [self applyScale:scale];
}
- (void)setMinScaleFactor:(CGFloat)scale {
    _minScaleFactor = scale;
    if (_scaleFactor < scale) [self applyScale:scale];
}
- (void)setMaxScaleFactor:(CGFloat)scale {
    _maxScaleFactor = scale;
    _private.hasOwnMaximum = YES;
    if (_scaleFactor > scale) [self applyScale:scale];
}
- (void)setAutoScales:(BOOL)autoScales {
    _autoScales = autoScales;
    if (autoScales) [self fit];
}
- (CGFloat)scaleFactorForSizeToFit { return _document.pageCount ? PDFLayoutGetFittingScale(_private.layout, self.bounds.size) : 1; }
- (void)fit { if (_document.pageCount && !NSIsEmptyRect(self.bounds)) [self applyScale:self.scaleFactorForSizeToFit]; }
- (BOOL)canZoomIn { return _scaleFactor < [self largestScale]; }
- (BOOL)canZoomOut { return _scaleFactor > _minScaleFactor; }
- (void)zoomIn:(id)sender { if (self.canZoomIn) self.scaleFactor = _scaleFactor * PDFZoomStep(); }
- (void)zoomOut:(id)sender { if (self.canZoomOut) self.scaleFactor = _scaleFactor / PDFZoomStep(); }
- (void)magnifyWithEvent:(NSEvent *)event { self.scaleFactor = _scaleFactor * (1 + event.magnification); }

#pragma mark Places

- (PDFPage *)pageForPoint:(NSPoint)point nearest:(BOOL)nearest {
    if (!_document.pageCount) return nil;
    NSInteger index = PDFLayoutGetPage(_private.layout, [self convertPoint:point toView:_private.pagesView], nearest);
    return index < 0 ? nil : [_document pageAtIndex:(NSUInteger)index];
}
/// The transform from a page to the view that shows the pages.
- (CGAffineTransform)transformFromPage:(PDFPage *)page {
    NSRect frame = [self frameOfPage:page];
    CGAffineTransform transform = [page transformForBox:_displayBox];
    return CGRectIsNull(frame) ? transform : CGAffineTransformConcat(transform, CGAffineTransformMakeTranslation(NSMinX(frame), NSMinY(frame)));
}
- (NSPoint)convertPoint:(NSPoint)point toPage:(PDFPage *)page { return CGPointApplyAffineTransform([self convertPoint:point toView:_private.pagesView], CGAffineTransformInvert([self transformFromPage:page])); }
- (NSRect)convertRect:(NSRect)rect toPage:(PDFPage *)page { return CGRectApplyAffineTransform([self convertRect:rect toView:_private.pagesView], CGAffineTransformInvert([self transformFromPage:page])); }
- (NSPoint)convertPoint:(NSPoint)point fromPage:(PDFPage *)page { return [self convertPoint:CGPointApplyAffineTransform(point, [self transformFromPage:page]) fromView:_private.pagesView]; }
- (NSRect)convertRect:(NSRect)rect fromPage:(PDFPage *)page { return [self convertRect:CGRectApplyAffineTransform(rect, [self transformFromPage:page]) fromView:_private.pagesView]; }

- (PDFAreaOfInterest)areaOfInterestForMouse:(NSEvent *)event { return [self areaOfInterestForPoint:[self convertPoint:event.locationInWindow fromView:nil]]; }
- (PDFAreaOfInterest)areaOfInterestForPoint:(NSPoint)point {
    PDFPage *page = [self pageForPoint:point nearest:NO];
    if (!page) return kPDFNoArea;
    PDFAreaOfInterest area = kPDFPageArea;
    PDFAnnotation *annotation = [page annotationAtPoint:[self convertPoint:point toPage:page]];
    if (!annotation) return area;
    area |= kPDFAnnotationArea;
    NSString *type = annotation.type;
    if ([type isEqual:@"Link"]) area |= kPDFLinkArea;
    if ([type isEqual:@"Text"]) area |= kPDFIconArea;
    if ([type isEqual:@"Popup"]) area |= kPDFPopupArea;
    if ([type isEqual:@"Widget"]) area |= [annotation.widgetFieldType isEqual:PDFAnnotationWidgetSubtypeText] ? kPDFTextFieldArea : kPDFControlArea;
    return area;
}
- (void)setCursorForAreaOfInterest:(PDFAreaOfInterest)area {
    if (area & (kPDFLinkArea | kPDFControlArea | kPDFIconArea)) [NSCursor.pointingHandCursor set];
    else if (area & (kPDFTextArea | kPDFTextFieldArea)) [NSCursor.IBeamCursor set];
    else [NSCursor.arrowCursor set];
}

#pragma mark Actions

- (void)performAction:(PDFAction *)action {
    id<PDFViewDelegate> delegate = _delegate;
    if ([action isKindOfClass:PDFActionGoTo.class]) {
        [self goToDestination:((PDFActionGoTo *)action).destination];
    } else if ([action isKindOfClass:PDFActionURL.class]) {
        NSURL *url = ((PDFActionURL *)action).URL;
        if (!url) return;
        if ([delegate respondsToSelector:@selector(PDFViewWillClickOnLink:withURL:)]) [delegate PDFViewWillClickOnLink:self withURL:url];
        else [NSWorkspace.sharedWorkspace openURL:url];
    } else if ([action isKindOfClass:PDFActionRemoteGoTo.class]) {
        if ([delegate respondsToSelector:@selector(PDFViewOpenPDF:forRemoteGoToAction:)]) [delegate PDFViewOpenPDF:self forRemoteGoToAction:(PDFActionRemoteGoTo *)action];
    } else if ([action isKindOfClass:PDFActionResetForm.class]) {
        [self resetForm:(PDFActionResetForm *)action];
    } else if ([action isKindOfClass:PDFActionNamed.class]) {
        [self performNamed:((PDFActionNamed *)action).name];
    }
}
- (void)performNamed:(PDFActionNamedName)name {
    id<PDFViewDelegate> delegate = _delegate;
    switch (name) {
    case kPDFActionNamedNextPage: return [self goToNextPage:nil];
    case kPDFActionNamedPreviousPage: return [self goToPreviousPage:nil];
    case kPDFActionNamedFirstPage: return [self goToFirstPage:nil];
    case kPDFActionNamedLastPage: return [self goToLastPage:nil];
    case kPDFActionNamedGoBack: return [self goBack:nil];
    case kPDFActionNamedGoForward: return [self goForward:nil];
    case kPDFActionNamedZoomIn: return [self zoomIn:nil];
    case kPDFActionNamedZoomOut: return [self zoomOut:nil];
    case kPDFActionNamedGoToPage: if ([delegate respondsToSelector:@selector(PDFViewPerformGoToPage:)]) [delegate PDFViewPerformGoToPage:self]; return;
    case kPDFActionNamedFind: if ([delegate respondsToSelector:@selector(PDFViewPerformFind:)]) [delegate PDFViewPerformFind:self]; return;
    case kPDFActionNamedPrint: if ([delegate respondsToSelector:@selector(PDFViewPerformPrint:)]) [delegate PDFViewPerformPrint:self]; return;
    default: return;
    }
}
/// Gives form fields the values that they begin with.
- (void)resetForm:(PDFActionResetForm *)action {
    for (NSUInteger i = 0; i < _document.pageCount; i++) {
        for (PDFAnnotation *field in [_document pageAtIndex:i].annotations) {
            if (![field.type isEqual:@"Widget"]) continue;
            if (action.fields && [action.fields containsObject:field.fieldName ?: @""] != action.fieldsIncludedAreCleared) continue;
            BOOL isButton = [field.widgetFieldType isEqual:PDFAnnotationWidgetSubtypeButton];
            field.widgetStringValue = field.widgetDefaultStringValue ?: (isButton ? @"Off" : @"");
        }
    }
}
- (void)clickAnnotation:(PDFAnnotation *)annotation onPage:(PDFPage *)page {
    NSDictionary *info = @{@"PDFAnnotationHit": annotation};
    [NSNotificationCenter.defaultCenter postNotificationName:PDFViewAnnotationWillHitNotification object:self userInfo:info];
    [NSNotificationCenter.defaultCenter postNotificationName:PDFViewAnnotationHitNotification object:self userInfo:info];
    BOOL isButton = [annotation.widgetFieldType isEqual:PDFAnnotationWidgetSubtypeButton];
    PDFWidgetControlType control = isButton ? annotation.widgetControlType : kPDFWidgetUnknownControl;
    if (!annotation.isReadOnly && (control == kPDFWidgetCheckBoxControl || control == kPDFWidgetRadioButtonControl)) {
        BOOL isOn = annotation.buttonWidgetState == kPDFWidgetOnState;
        if (control == kPDFWidgetCheckBoxControl || !isOn || annotation.allowsToggleToOff) annotation.buttonWidgetState = isOn ? kPDFWidgetOffState : kPDFWidgetOnState;
        // Only one of the radio buttons with a name is on.
        if (control == kPDFWidgetRadioButtonControl && !isOn) {
            for (PDFAnnotation *other in page.annotations)
                if (other != annotation && other.widgetControlType == control && [other.fieldName isEqual:annotation.fieldName]) other.buttonWidgetState = kPDFWidgetOffState;
        }
    }
    if (annotation.action) [self performAction:annotation.action];
}
- (void)annotationsChangedOnPage:(PDFPage *)page { [_private.pagesView setNeedsDisplayInRect:[self frameOfPage:page]]; }

#pragma mark Selection

- (void)setCurrentSelection:(PDFSelection *)selection {
    if (selection == _currentSelection) return;
    _currentSelection = selection;
    _private.pagesView.needsDisplay = YES;
    [self post:PDFViewSelectionChangedNotification];
}
- (void)setCurrentSelection:(PDFSelection *)selection animate:(BOOL)animate { self.currentSelection = selection; }
- (void)clearSelection { self.currentSelection = nil; }
- (void)selectAll:(id)sender { self.currentSelection = _document.selectionForEntireDocument; }
- (void)scrollSelectionToVisible:(id)sender { if (_currentSelection) [self goToSelection:_currentSelection]; }
- (void)setHighlightedSelections:(NSArray<PDFSelection *> *)selections {
    _highlightedSelections = [selections copy];
    _private.pagesView.needsDisplay = YES;
}
- (void)copy:(id)sender {
    if (_document && !_document.allowsCopying) return [self post:PDFViewCopyPermissionNotification];
    NSString *text = _currentSelection.string;
    if (!text.length) return;
    [NSPasteboard.generalPasteboard clearContents];
    [NSPasteboard.generalPasteboard setString:text forType:NSPasteboardTypeString];
}

#pragma mark Drawing

- (void)setBackgroundColor:(NSColor *)color {
    _backgroundColor = color;
    _private.scrollView.backgroundColor = color;
    _private.scrollView.drawsBackground = color != nil;
}
- (void)enablePageShadows:(BOOL)enabled { _pageShadowsEnabled = enabled; _private.pagesView.needsDisplay = YES; }
- (void)setInterpolationQuality:(PDFInterpolationQuality)quality { _interpolationQuality = quality; _private.pagesView.needsDisplay = YES; }

- (void)drawPagesInRect:(NSRect)rect context:(CGContextRef)context {
    if (!_private.layout) return;
    CGInterpolationQuality qualities[] = {kCGInterpolationNone, kCGInterpolationLow, kCGInterpolationHigh};
    CGContextSetInterpolationQuality(context, qualities[_interpolationQuality >= 0 && _interpolationQuality <= 2 ? _interpolationQuality : 2]);
    CGContextSetShouldAntialias(context, _private.antialiases);
    [PDFLayoutCopyPages(_private.layout, rect) enumerateIndexesUsingBlock:^(NSUInteger index, BOOL *stop) {
        PDFPage *page = [self->_document pageAtIndex:index];
        CGRect frame = [self frameOfPage:page];
        CGContextSaveGState(context);
        if (self->_pageShadowsEnabled && self->_displaysPageBreaks) CGContextSetShadow(context, CGSizeMake(0, -1), 3);
        CGContextSetRGBFillColor(context, 1, 1, 1, 1);
        CGContextFillRect(context, frame);
        CGContextRestoreGState(context);
        CGContextSaveGState(context);
        CGContextTranslateCTM(context, frame.origin.x, frame.origin.y);
        [self drawPage:page toContext:context];
        CGContextRestoreGState(context);
        CGContextSaveGState(context);
        CGContextTranslateCTM(context, frame.origin.x, frame.origin.y);
        [self drawPagePost:page toContext:context];
        CGContextRestoreGState(context);
    }];
}
/// Draws a page in a context whose origin is the corner of the page.
- (void)drawPage:(PDFPage *)page toContext:(CGContextRef)context { [page drawWithBox:_displayBox toContext:context]; }
/// Draws what is over a page: the selections.
- (void)drawPagePost:(PDFPage *)page toContext:(CGContextRef)context {
    for (PDFSelection *selection in _highlightedSelections) [selection drawForPage:page withBox:_displayBox active:YES];
    [_currentSelection drawForPage:page withBox:_displayBox active:YES];
}
- (void)drawPage:(PDFPage *)page { [self drawPage:page toContext:NSGraphicsContext.currentContext.CGContext]; }
- (void)drawPagePost:(PDFPage *)page { [self drawPagePost:page toContext:NSGraphicsContext.currentContext.CGContext]; }

#pragma mark Printing

- (void)printWithInfo:(NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate { [self printWithInfo:printInfo autoRotate:doRotate pageScaling:kPDFPrintPageScaleNone]; }
- (void)printWithInfo:(NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate pageScaling:(PDFPrintScalingMode)scale {
    if (_document && !_document.allowsPrinting) return [self post:PDFViewPrintPermissionNotification];
    NSPrintOperation *operation = [_document printOperationForPrintInfo:printInfo scalingMode:scale autoRotate:doRotate];
    id<PDFViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(PDFViewPrintJobTitle:)]) operation.jobTitle = [delegate PDFViewPrintJobTitle:self];
    else if (_document.documentURL) operation.jobTitle = _document.documentURL.lastPathComponent;
    if (self.window) [operation runOperationModalForWindow:self.window delegate:nil didRunSelector:NULL contextInfo:NULL];
    else [operation runOperation];
}

#pragma mark Events

/// The keys that a scroll view doesn't handle turn pages.
- (void)keyDown:(NSEvent *)event {
    NSString *keys = event.charactersIgnoringModifiers;
    BOOL isShifted = (event.modifierFlags & NSEventModifierFlagShift) != 0;
    switch (keys.length ? [keys characterAtIndex:0] : 0) {
    case ' ': return [self turnBy:isShifted ? -1 : 1];
    case NSPageDownFunctionKey: return [self turnBy:1];
    case NSPageUpFunctionKey: return [self turnBy:-1];
    case NSHomeFunctionKey: return [self goToFirstPage:nil];
    case NSEndFunctionKey: return [self goToLastPage:nil];
    case NSRightArrowFunctionKey: return _displaysRTL ? [self goToPreviousPage:nil] : [self goToNextPage:nil];
    case NSLeftArrowFunctionKey: return _displaysRTL ? [self goToNextPage:nil] : [self goToPreviousPage:nil];
    case NSDownArrowFunctionKey: return [self scrollLines:-1];
    case NSUpArrowFunctionKey: return [self scrollLines:1];
    default: [super keyDown:event];
    }
}
- (void)scrollLines:(CGFloat)direction {
    NSRect seen = _private.pagesView.visibleRect;
    [self scrollTop:NSMakePoint(NSMinX(seen), NSMaxY(seen) + direction * 20 / _scaleFactor)];
}
/// Scrolls by what is seen, and goes to another page at the end of one that is shown alone.
- (void)turnBy:(NSInteger)direction {
    NSRect seen = _private.pagesView.visibleRect, all = _private.pagesView.bounds;
    BOOL isAtEnd = direction > 0 ? NSMinY(seen) <= NSMinY(all) + 0.5 : NSMaxY(seen) >= NSMaxY(all) - 0.5;
    if (isAtEnd) return direction > 0 ? [self goToNextPage:nil] : [self goToPreviousPage:nil];
    [self scrollTop:NSMakePoint(NSMinX(seen), NSMaxY(seen) - direction * seen.size.height * 0.9)];
}

- (void)setAcceptsDraggedFiles:(BOOL)accepts {
    _acceptsDraggedFiles = accepts;
    accepts ? [self registerForDraggedTypes:@[NSPasteboardTypeFileURL]] : [self unregisterDraggedTypes];
}
- (NSURL *)draggedFile:(id<NSDraggingInfo>)info {
    NSURL *url = [info.draggingPasteboard readObjectsForClasses:@[NSURL.class] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}].firstObject;
    return _acceptsDraggedFiles && [url.pathExtension.lowercaseString isEqual:@"pdf"] ? url : nil;
}
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)info { return [self draggedFile:info] ? NSDragOperationCopy : NSDragOperationNone; }
- (BOOL)performDragOperation:(id<NSDraggingInfo>)info {
    NSURL *url = [self draggedFile:info];
    PDFDocument *document = url ? [[PDFDocument alloc] initWithURL:url] : nil;
    if (document) self.document = document;
    return document != nil;
}

#pragma mark Older ones

- (void)takePasswordFrom:(id)sender { [_document unlockWithPassword:[sender stringValue]]; }
- (void)takeBackgroundColorFrom:(id)sender { self.backgroundColor = [sender color]; }
- (BOOL)shouldAntiAlias { return _private.antialiases; }
- (void)setShouldAntiAlias:(BOOL)antialiases { _private.antialiases = antialiases; _private.pagesView.needsDisplay = YES; }
- (CGFloat)greekingThreshold { return _private.greekingThreshold; }
- (void)setGreekingThreshold:(CGFloat)threshold { _private.greekingThreshold = threshold; }
- (BOOL)allowsDragging { return _private.allowsDragging; }
- (void)setAllowsDragging:(BOOL)allows { _private.allowsDragging = allows; }
- (BOOL)enableDataDetectors { return _private.enablesDataDetectors; }
- (void)setEnableDataDetectors:(BOOL)enabled { _private.enablesDataDetectors = enabled; }
@end

@implementation PDFPagesView {
    /// The field that is edited, with the control that edits it.
    PDFAnnotation *_field;
    NSTextField *_editor;
}
- (void)drawRect:(NSRect)rect { [_owner drawPagesInRect:rect context:NSGraphicsContext.currentContext.CGContext]; }
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return NO; }

- (void)mouseDown:(NSEvent *)event {
    PDFView *owner = _owner;
    [self endEditing];
    [owner.window makeFirstResponder:owner];
    NSPoint point = [owner convertPoint:event.locationInWindow fromView:nil];
    PDFPage *page = [owner pageForPoint:point nearest:NO];
    PDFAnnotation *annotation = [page annotationAtPoint:[owner convertPoint:point toPage:page]];
    if (!annotation) return;
    [owner clickAnnotation:annotation onPage:page];
    if (annotation.isReadOnly) return;
    if (annotation.isActivatableTextField) [self edit:annotation onPage:page];
    else if ([annotation.widgetFieldType isEqual:PDFAnnotationWidgetSubtypeChoice]) [self choose:annotation event:event];
}
- (void)mouseMoved:(NSEvent *)event {
    PDFView *owner = _owner;
    [owner setCursorForAreaOfInterest:[owner areaOfInterestForMouse:event]];
}
- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    for (NSTrackingArea *area in [self.trackingAreas copy]) if (area.owner == self) [self removeTrackingArea:area];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect options:NSTrackingMouseMoved | NSTrackingActiveInKeyWindow | NSTrackingInVisibleRect owner:self userInfo:nil]];
}

- (void)edit:(PDFAnnotation *)annotation onPage:(PDFPage *)page {
    PDFView *owner = _owner;
    NSRect frame = [self convertRect:[owner convertRect:annotation.bounds fromPage:page] fromView:owner];
    _field = annotation;
    _editor = annotation.isPasswordField ? [[NSSecureTextField alloc] initWithFrame:frame] : [[NSTextField alloc] initWithFrame:frame];
    _editor.stringValue = annotation.widgetStringValue ?: @"";
    _editor.font = annotation.font;
    _editor.alignment = annotation.alignment;
    _editor.bordered = NO;
    _editor.cell.wraps = annotation.isMultiline;
    _editor.cell.scrollable = !annotation.isMultiline;
    _editor.delegate = self;
    [self addSubview:_editor];
    [self.window makeFirstResponder:_editor];
}
- (void)controlTextDidChange:(NSNotification *)notification {
    NSInteger limit = _field.maximumLength;
    if (limit > 0 && (NSInteger)_editor.stringValue.length > limit) _editor.stringValue = [_editor.stringValue substringToIndex:(NSUInteger)limit];
}
- (void)controlTextDidEndEditing:(NSNotification *)notification { [self endEditing]; }
- (void)endEditing {
    if (!_field) return;
    PDFAnnotation *field = _field;
    NSTextField *editor = _editor;
    _field = nil;
    _editor = nil;
    field.widgetStringValue = editor.stringValue;
    [editor removeFromSuperview];
}
- (void)choose:(PDFAnnotation *)annotation event:(NSEvent *)event {
    NSMenu *menu = [NSMenu new];
    [annotation.choices enumerateObjectsUsingBlock:^(NSString *choice, NSUInteger index, BOOL *stop) {
        NSMenuItem *item = [menu addItemWithTitle:choice action:@selector(take:) keyEquivalent:@""];
        NSString *value = index < annotation.values.count ? annotation.values[index] : choice;
        item.target = self;
        item.representedObject = @[annotation, value];
        item.state = [annotation.widgetStringValue isEqual:value] ? NSControlStateValueOn : NSControlStateValueOff;
    }];
    if (menu.numberOfItems) [NSMenu popUpContextMenu:menu withEvent:event forView:self];
}
- (void)take:(NSMenuItem *)item { ((PDFAnnotation *)item.representedObject[0]).widgetStringValue = item.representedObject[1]; }
@end
