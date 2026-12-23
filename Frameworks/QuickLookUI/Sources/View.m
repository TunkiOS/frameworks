#import "Internal.h"

/// How much of a text is read.
enum { MaximumTextLength = 4 << 20 };

NSString *QLTitleOfItem(id<QLPreviewItem> item) {
    NSString *title = [item respondsToSelector:@selector(previewItemTitle)] ? item.previewItemTitle : nil;
    if (title.length) return title;
    NSString *path = item.previewItemURL.path;
    return path ? [NSFileManager.defaultManager displayNameAtPath:path] : @"";
}

HIDDEN @interface QLPreviewViewReserved : NSObject
@property (nonatomic) id<QLPreviewItem> item;
@property (nonatomic) id displayState;
@property (nonatomic) NSView *content;
@property (nonatomic) NSSize naturalSize;
@property (nonatomic) QLPreviewViewStyle style;
@property (nonatomic) BOOL staysWithoutWindow, autostarts, isClosed;
@end
@implementation QLPreviewViewReserved
@end

@implementation QLPreviewView
- (id)initWithFrame:(NSRect)frame { return [self initWithFrame:frame style:QLPreviewViewStyleNormal]; }
- (id)initWithFrame:(NSRect)frame style:(QLPreviewViewStyle)style {
    if ((self = [super initWithFrame:frame])) {
        _reserved = [QLPreviewViewReserved new];
        _reserved.style = style;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _reserved = [QLPreviewViewReserved new];
    return self;
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; }

- (id<QLPreviewItem>)previewItem { return _reserved.item; }
- (void)setPreviewItem:(id<QLPreviewItem>)item {
    if (_reserved.isClosed) return;
    _reserved.item = item;
    _reserved.displayState = [item respondsToSelector:@selector(previewItemDisplayState)] ? item.previewItemDisplayState : nil;
    [self load];
}
- (void)refreshPreviewItem { if (!_reserved.isClosed) [self load]; }
- (id)displayState { return _reserved.displayState; }
- (void)setDisplayState:(id)state { _reserved.displayState = state; }
- (BOOL)autostarts { return _reserved.autostarts; }
- (void)setAutostarts:(BOOL)autostarts { _reserved.autostarts = autostarts; }
- (BOOL)shouldCloseWithWindow { return !_reserved.staysWithoutWindow; }
- (void)setShouldCloseWithWindow:(BOOL)closes { _reserved.staysWithoutWindow = !closes; }
- (NSSize)naturalSize { return _reserved.naturalSize; }

/// A view that was closed shows nothing any more.
- (void)close {
    _reserved.item = nil;
    _reserved.displayState = nil;
    _reserved.isClosed = YES;
    [self load];
}
- (void)viewWillMoveToWindow:(NSWindow *)window {
    [super viewWillMoveToWindow:window];
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    if (self.window) [center removeObserver:self name:NSWindowWillCloseNotification object:self.window];
    if (window) [center addObserver:self selector:@selector(windowWillClose:) name:NSWindowWillCloseNotification object:window];
}
- (void)windowWillClose:(NSNotification *)notification { if (self.shouldCloseWithWindow) [self close]; }

- (void)load {
    [_reserved.content removeFromSuperview];
    _reserved.content = nil;
    _reserved.naturalSize = NSZeroSize;
    id<QLPreviewItem> item = _reserved.item;
    if (!item) return;
    NSURL *url = item.previewItemURL;
    UTType *type = nil;
    if (url.isFileURL) [url getResourceValue:&type forKey:NSURLContentTypeKey error:NULL];
    NSView *content = nil;
    QLPreviewKind kind = QLPreviewKindForType(^BOOL(NSString *name) { return [type conformsToType:(id _Nonnull)[UTType typeWithIdentifier:name]]; });
    switch (kind) {
    case QLPreviewKindImage: content = [self imageViewForURL:url]; break;
    case QLPreviewKindPDF: content = [self documentViewForURL:url]; break;
    case QLPreviewKindRichText: content = [self textViewForText:[[NSAttributedString alloc] initWithURL:url options:@{NSDocumentTypeDocumentOption: NSRTFTextDocumentType} documentAttributes:nil error:NULL]]; break;
    case QLPreviewKindText: content = [self textViewForText:[self textOfURL:url]]; break;
    default: break;
    }
    // A file that can't be read is shown like one of an unknown kind.
    content = content ?: [self iconViewForItem:item];
    content.frame = self.bounds;
    content.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [self addSubview:content];
    _reserved.content = content;
}

- (NSView *)imageViewForURL:(NSURL *)url {
    NSImage *image = [[NSImage alloc] initWithContentsOfURL:url];
    if (!image.isValid) return nil;
    _reserved.naturalSize = image.size;
    NSImageView *view = [NSImageView imageViewWithImage:image];
    view.imageScaling = NSImageScaleProportionallyDown;
    view.animates = YES;
    return view;
}
- (NSView *)documentViewForURL:(NSURL *)url {
    PDFDocument *document = [[PDFDocument alloc] initWithURL:url];
    if (!document) return nil;
    PDFView *view = [[PDFView alloc] initWithFrame:self.bounds];
    view.document = document;
    view.autoScales = YES;
    if (_reserved.style == QLPreviewViewStyleCompact) view.displayMode = kPDFDisplaySinglePage;
    PDFPage *page = [document pageAtIndex:0];
    NSSize size = [page boundsForBox:kPDFDisplayBoxCropBox].size;
    _reserved.naturalSize = page.rotation % 180 ? NSMakeSize(size.height, size.width) : size;
    return view;
}
- (NSAttributedString *)textOfURL:(NSURL *)url {
    NSFileHandle *file = [NSFileHandle fileHandleForReadingFromURL:url error:NULL];
    NSData *data = [file readDataUpToLength:MaximumTextLength error:NULL];
    [file closeAndReturnError:NULL];
    if (!file) return nil;
    NSString *text = nil;
    if (data.length) [NSString stringEncodingForData:data encodingOptions:nil convertedString:&text usedLossyConversion:NULL];
    return [[NSAttributedString alloc] initWithString:text ?: @"" attributes:@{
        NSFontAttributeName: [NSFont monospacedSystemFontOfSize:NSFont.systemFontSize weight:NSFontWeightRegular], NSForegroundColorAttributeName: NSColor.textColor,
    }];
}
- (NSView *)textViewForText:(NSAttributedString *)text {
    if (!text) return nil;
    NSScrollView *scrollView = [NSTextView scrollableTextView];
    NSTextView *view = scrollView.documentView;
    [view.textStorage setAttributedString:text];
    view.editable = NO;
    view.textContainerInset = NSMakeSize(8, 8);
    return scrollView;
}
/// The icon with the name below it and, for a file, its size.
- (NSView *)iconViewForItem:(id<QLPreviewItem>)item {
    NSString *path = item.previewItemURL.path, *text = QLTitleOfItem(item);
    NSNumber *size = nil;
    [item.previewItemURL getResourceValue:&size forKey:NSURLFileSizeKey error:NULL];
    if (size) text = [text stringByAppendingFormat:@"\n%@", [NSByteCountFormatter stringFromByteCount:size.longLongValue countStyle:NSByteCountFormatterCountStyleFile]];
    NSImage *icon = path ? [NSWorkspace.sharedWorkspace iconForFile:path] : [NSImage imageNamed:NSImageNameMultipleDocuments];
    icon.size = NSMakeSize(128, 128);
    NSTextField *label = [NSTextField wrappingLabelWithString:text];
    label.alignment = NSTextAlignmentCenter;
    NSStackView *stack = [NSStackView stackViewWithViews:@[[NSImageView imageViewWithImage:icon], label]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    NSView *view = [[NSView alloc] initWithFrame:self.bounds];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.centerXAnchor constraintEqualToAnchor:view.centerXAnchor], [stack.centerYAnchor constraintEqualToAnchor:view.centerYAnchor],
        [stack.widthAnchor constraintLessThanOrEqualToAnchor:view.widthAnchor],
    ]];
    return view;
}
@end
