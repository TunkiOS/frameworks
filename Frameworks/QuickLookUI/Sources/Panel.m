#import "Internal.h"

/// What a panel keeps.
HIDDEN @interface QLPreviewPanelReserved : NSObject
@property (nonatomic) QLPreviewView *view;
@property (nonatomic, weak) id<QLPreviewPanelDataSource> dataSource;
@property (nonatomic, weak) id delegate;
@property (nonatomic) id controller, selection;
@property (nonatomic) id<QLPreviewItem> item;
@property (nonatomic, copy) NSString *forcedContentType;
@end
@implementation QLPreviewPanelReserved
@end

static QLPreviewPanel *sharedPanel;

@implementation QLPreviewPanel
+ (QLPreviewPanel *)sharedPreviewPanel {
    if (!sharedPanel) sharedPanel = [self newPreviewPanel];
    return sharedPanel;
}
// QUIRK: a program can have panels besides the shared one, and the app controls the shared one once there is one. No header
// declares these. Observed on macOS 27.0.1; the tests pin it.
+ (QLPreviewPanel *)newPreviewPanel {
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskUtilityWindow;
    return [[self alloc] initWithContentRect:NSMakeRect(0, 0, 800, 500) styleMask:style backing:NSBackingStoreBuffered defer:YES];
}
+ (BOOL)sharedPreviewPanelIsControlledByApplication { return sharedPanel != nil; }
+ (BOOL)sharedPreviewPanelExists { return sharedPanel != nil; }

- (instancetype)initWithContentRect:(NSRect)rect styleMask:(NSWindowStyleMask)style backing:(NSBackingStoreType)backing defer:(BOOL)flag {
    if ((self = [super initWithContentRect:rect styleMask:style backing:backing defer:flag])) {
        _reserved = [QLPreviewPanelReserved new];
        _reserved.selection = QLSelectionCreate();
        _reserved.view = [[QLPreviewView alloc] initWithFrame:NSMakeRect(0, 0, rect.size.width, rect.size.height)];
        // The panel is shown again after it was closed.
        _reserved.view.shouldCloseWithWindow = NO;
        self.contentView = _reserved.view;
        self.releasedWhenClosed = NO;
        self.hidesOnDeactivate = NO;
    }
    return self;
}
- (BOOL)canBecomeKeyWindow { return YES; }

#pragma mark Control

/// Who may control the panel, in this order: the responders of the key window, or of the main one, from the first one on, then
/// the window with its delegate and its controller, then the app with its delegate.
- (NSArray *)candidates {
    NSMutableArray *result = [NSMutableArray new];
    NSWindow *window = NSApp.keyWindow;
    if (!window || window == self) window = NSApp.mainWindow;
    if (window && window != self) {
        for (NSResponder *responder = window.firstResponder; responder && ![result containsObject:responder]; responder = responder.nextResponder) [result addObject:responder];
        for (id object in @[window, window.delegate ?: NSNull.null, window.windowController ?: NSNull.null]) [result addObject:object];
    }
    if (NSApp) [result addObject:NSApp];
    if (NSApp.delegate) [result addObject:(id _Nonnull)NSApp.delegate];
    return result;
}
- (id)currentController { return _reserved.controller; }
- (void)updateController {
    id controller = nil;
    for (id candidate in [self candidates]) {
        if (![candidate respondsToSelector:@selector(acceptsPreviewPanelControl:)] || ![candidate acceptsPreviewPanelControl:self]) continue;
        controller = candidate;
        break;
    }
    if (controller == _reserved.controller) return;
    [self endControl];
    _reserved.controller = controller;
    if ([controller respondsToSelector:@selector(beginPreviewPanelControl:)]) [controller beginPreviewPanelControl:self];
    [self reloadData];
}
- (void)endControl {
    id controller = _reserved.controller;
    if (!controller) return;
    _reserved.controller = nil;
    if ([controller respondsToSelector:@selector(endPreviewPanelControl:)]) [controller endPreviewPanelControl:self];
    _reserved.dataSource = nil;
    _reserved.delegate = nil;
}

#pragma mark Items

- (id<QLPreviewPanelDataSource>)dataSource { return _reserved.dataSource; }
- (void)setDataSource:(id<QLPreviewPanelDataSource>)dataSource {
    _reserved.dataSource = dataSource;
    if (self.isVisible) [self reloadData];
}
- (id)delegate { return _reserved.delegate; }
- (void)setDelegate:(id)delegate {
    _reserved.delegate = delegate;
    [super setDelegate:delegate];
}
- (NSInteger)count { return [_reserved.dataSource numberOfPreviewItemsInPreviewPanel:self]; }
- (void)reloadData {
    QLSelectionReload(_reserved.selection, [self count]);
    [self loadItem];
}
/// Asks for the items again and shows the current one as it was shown before.
- (void)reloadDataPreservingDisplayState:(BOOL)isPreserved {
    id state = isPreserved ? self.displayState : nil;
    [self reloadData];
    if (state) self.displayState = state;
}
/// The type items would be taken for, whatever theirs is. It is only kept.
- (NSString *)forcedContentTypeUTI { return _reserved.forcedContentType; }
- (void)setForcedContentTypeUTI:(NSString *)type { _reserved.forcedContentType = type; }
- (NSInteger)currentPreviewItemIndex { return QLSelectionGetIndex(_reserved.selection); }
- (void)setCurrentPreviewItemIndex:(NSInteger)index {
    QLSelectionSetIndex(_reserved.selection, index, [self count]);
    [self loadItem];
}
- (id<QLPreviewItem>)currentPreviewItem { return _reserved.item; }
- (void)refreshCurrentPreviewItem { [_reserved.view refreshPreviewItem]; }
- (void)loadItem {
    id<QLPreviewItem> item = QLSelectionHasItem(_reserved.selection) ? [_reserved.dataSource previewPanel:self previewItemAtIndex:self.currentPreviewItemIndex] : nil;
    _reserved.item = item;
    _reserved.view.previewItem = item;
    self.title = item ? QLTitleOfItem(item) : @"";
}
- (id)displayState { return _reserved.view.displayState; }
- (void)setDisplayState:(id)state { _reserved.view.displayState = state; }

#pragma mark Showing

/// Where the item is on the screen, or an empty rectangle.
- (NSRect)sourceFrame {
    id delegate = _reserved.delegate;
    if (!_reserved.item || ![delegate respondsToSelector:@selector(previewPanel:sourceFrameOnScreenForPreviewItem:)]) return NSZeroRect;
    return [delegate previewPanel:self sourceFrameOnScreenForPreviewItem:_reserved.item];
}
/// Shows the panel in the middle of the screen, as large as the item. It grows out of the place that the delegate says.
- (void)showUsing:(void (^)(void))show {
    if (self.isVisible) return show();
    [self updateController];
    self.level = NSFloatingWindowLevel;
    NSRect screen = (self.screen ?: NSScreen.mainScreen).visibleFrame;
    NSSize size = QLFittedSize([_reserved.view naturalSize], screen.size);
    NSRect frame = [self frameRectForContentRect:NSMakeRect(0, 0, size.width, size.height)], source = [self sourceFrame];
    frame.origin = NSMakePoint(NSMidX(screen) - frame.size.width / 2, NSMidY(screen) - frame.size.height / 2);
    [self setFrame:NSIsEmptyRect(source) ? frame : source display:NO];
    show();
    if (!NSIsEmptyRect(source)) [self setFrame:frame display:YES animate:YES];
}
- (void)makeKeyAndOrderFront:(id)sender { [self showUsing:^{ [super makeKeyAndOrderFront:sender]; }]; }
- (void)orderFront:(id)sender { [self showUsing:^{ [super orderFront:sender]; }]; }
- (void)close {
    if (self.isInFullScreenMode) [self exitFullScreenModeWithOptions:nil];
    [super close];
    [self forget];
}
/// Another name of `close`, that no header declares.
- (void)closePanel { [self close]; }
- (void)orderOut:(id)sender {
    [super orderOut:sender];
    [self forget];
}
- (void)forget {
    [self endControl];
    _reserved.item = nil;
    _reserved.view.previewItem = nil;
}

- (BOOL)isInFullScreenMode { return _reserved.view.isInFullScreenMode; }
- (BOOL)enterFullScreenMode:(NSScreen *)screen withOptions:(NSDictionary *)options {
    NSScreen *target = screen ?: self.screen ?: NSScreen.mainScreen;
    if (self.isInFullScreenMode || !target) return NO;
    return [_reserved.view enterFullScreenMode:target withOptions:options];
}
- (void)exitFullScreenModeWithOptions:(NSDictionary *)options { if (self.isInFullScreenMode) [_reserved.view exitFullScreenModeWithOptions:options]; }

#pragma mark Events

/// The delegate gets the keys that the panel has no use for.
- (void)keyDown:(NSEvent *)event {
    NSString *keys = event.charactersIgnoringModifiers;
    NSInteger next = -1;
    switch (keys.length ? [keys characterAtIndex:0] : 0) {
    case ' ':
    case 0x1B:
        if (self.isInFullScreenMode) [self exitFullScreenModeWithOptions:nil];
        else [self close];
        return;
    case NSLeftArrowFunctionKey: next = QLSelectionStep(_reserved.selection, -1); break;
    case NSRightArrowFunctionKey: next = QLSelectionStep(_reserved.selection, 1); break;
    default: break;
    }
    if (next >= 0) {
        self.currentPreviewItemIndex = next;
        return;
    }
    id delegate = _reserved.delegate;
    if ([delegate respondsToSelector:@selector(previewPanel:handleEvent:)] && [delegate previewPanel:self handleEvent:event]) return;
    [super keyDown:event];
}
@end
