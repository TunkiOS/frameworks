#import "Internal.h"

/// A view of a page. There is no engine here: loads start and fail, and there is nothing to select, edit or search.
@implementation WebView {
    WebFrame *_mainFrame;
    WebBackForwardList *_list;
    double _progress;
    BOOL _editable, _smartInsertDeleteEnabled, _continuousSpellCheckingEnabled;
    NSInteger _documentTag;
    NSUndoManager *_undoManager;
    __unsafe_unretained id<WebEditingDelegate> _editingDelegate;
    DOMCSSStyleDeclaration *_typingStyle;
    BOOL _defersCallbacks;
    NSMutableArray<dispatch_block_t> *_deferredCallbacks;
    __weak id _formDelegate;
    float _pageSizeMultiplier;
}
@synthesize shouldCloseWithWindow = _shouldCloseWithWindow, UIDelegate = _UIDelegate, resourceLoadDelegate = _resourceLoadDelegate, downloadDelegate = _downloadDelegate,
            frameLoadDelegate = _frameLoadDelegate, policyDelegate = _policyDelegate, textSizeMultiplier = _textSizeMultiplier, applicationNameForUserAgent = _applicationNameForUserAgent,
            customUserAgent = _customUserAgent, customTextEncodingName = _customTextEncodingName, mediaStyle = _mediaStyle, preferences = _preferences, hostWindow = _hostWindow,
            groupName = _groupName, drawsBackground = _drawsBackground, shouldUpdateWhileOffscreen = _shouldUpdateWhileOffscreen;

// What views can show, for the whole program.

static NSArray<NSString *> *pageTypes;
+ (NSArray *)MIMETypesShownAsHTML { return pageTypes ?: WLPageTypes(); }
+ (void)setMIMETypesShownAsHTML:(NSArray *)types { pageTypes = [types copy]; }
/// The types that stand for schemes with views of their own.
static NSMutableSet<NSString *> *schemeTypes;
+ (BOOL)canShowMIMEType:(NSString *)type { return type && ([schemeTypes containsObject:type.lowercaseString] || WLIsShown(type, self.MIMETypesShownAsHTML)); }
+ (BOOL)canShowMIMETypeAsHTML:(NSString *)type { return type && WLIsPage(type, self.MIMETypesShownAsHTML); }
/// Nothing is shown with the classes, and no page asks for local files.
+ (void)registerViewClass:(Class)viewClass representationClass:(Class)representationClass forMIMEType:(NSString *)type {}
+ (void)registerURLSchemeAsLocal:(NSString *)scheme {}
// QUIRK: a scheme with a view class of its own has a type that can be shown. No header declares these. Observed on macOS 27.0.1; `testHidden` pins it.
+ (NSString *)_generatedMIMETypeForURLScheme:(NSString *)scheme { return [@"x-apple-web-kit/" stringByAppendingString:scheme.lowercaseString]; }
+ (void)_registerViewClass:(Class)viewClass representationClass:(Class)representationClass forURLScheme:(NSString *)scheme {
    if (!scheme) return;
    if (!schemeTypes) schemeTypes = [NSMutableSet new];
    [schemeTypes addObject:[self _generatedMIMETypeForURLScheme:scheme]];
}

+ (NSURL *)URLFromPasteboard:(NSPasteboard *)pasteboard { return [pasteboard readObjectsForClasses:@[NSURL.class] options:nil].firstObject; }
+ (NSString *)URLTitleFromPasteboard:(NSPasteboard *)pasteboard { return [pasteboard stringForType:@"public.url-name"]; }

- (void)setUpWithFrameName:(NSString *)name groupName:(NSString *)group {
    _list = [WebBackForwardList new];
    _preferences = WebPreferences.standardPreferences;
    _groupName = [group copy] ?: @"";
    _textSizeMultiplier = _pageSizeMultiplier = 1;
    _drawsBackground = _shouldUpdateWhileOffscreen = _smartInsertDeleteEnabled = YES;
    WebFrameView *view = [[WebFrameView alloc] initWithFrame:self.bounds];
    view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [self addSubview:view];
    _mainFrame = [[WebFrame alloc] initWithName:name webFrameView:view webView:self];
}
- (instancetype)initWithFrame:(NSRect)frame frameName:(NSString *)frameName groupName:(NSString *)groupName {
    if ((self = [super initWithFrame:frame])) [self setUpWithFrameName:frameName groupName:groupName];
    return self;
}
- (instancetype)initWithFrame:(NSRect)frame { return [self initWithFrame:frame frameName:nil groupName:nil]; }

// The names are those Apple's archives have on macOS 27.0; `testViews` pins what comes back.
static NSString *const FrameNameKey = @"FrameName", *const GroupNameKey = @"GroupName", *const PreferencesKey = @"Preferences", *const ListKey = @"UseBackForwardList", *const UndoKey = @"AllowsUndo";

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        // The frame's view is made anew.
        for (NSView *view in [self.subviews copy]) if ([view isKindOfClass:WebFrameView.class]) [view removeFromSuperview];
        [self setUpWithFrameName:[coder decodeObjectForKey:FrameNameKey] groupName:[coder decodeObjectForKey:GroupNameKey]];
        WebPreferences *preferences = [coder decodeObjectForKey:PreferencesKey];
        if ([preferences isKindOfClass:WebPreferences.class]) _preferences = preferences;
        if ([coder containsValueForKey:ListKey]) [self setMaintainsBackForwardList:[coder decodeBoolForKey:ListKey]];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:self.mainFrame.name forKey:FrameNameKey];
    [coder encodeObject:self.groupName forKey:GroupNameKey];
    [coder encodeObject:self.preferences forKey:PreferencesKey];
    [coder encodeBool:_list != nil forKey:ListKey];
    [coder encodeBool:YES forKey:UndoKey];
}

- (void)close {
    _frameLoadDelegate = nil;
    _policyDelegate = nil;
    _UIDelegate = nil;
    _resourceLoadDelegate = nil;
    _downloadDelegate = nil;
    _editingDelegate = nil;
    [_mainFrame stopLoading];
    _mainFrame = nil;
}
- (void)viewWillMoveToWindow:(NSWindow *)window {
    [super viewWillMoveToWindow:window];
    [NSNotificationCenter.defaultCenter removeObserver:self name:NSWindowWillCloseNotification object:nil];
    if (window) [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(windowWillClose:) name:NSWindowWillCloseNotification object:window];
}
- (void)windowWillClose:(NSNotification *)notification {
    if (self.shouldCloseWithWindow) [self close];
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; }

- (BOOL)isFlipped { return NO; }
- (BOOL)acceptsFirstResponder { return YES; }
- (void)drawRect:(NSRect)rect {
    if (!self.drawsBackground) return;
    [NSColor.whiteColor set];
    NSRectFill(rect);
}

// Loading

- (WebFrame *)mainFrame { return _mainFrame; }
- (WebFrame *)selectedFrame { return nil; }
- (double)estimatedProgress { return _progress; }
- (void)setProgress:(double)progress notification:(NSString *)name {
    _progress = progress;
    [NSNotificationCenter.defaultCenter postNotificationName:name object:self];
}
- (BOOL)isLoading { return _mainFrame.provisionalDataSource.loading; }
- (NSString *)mainFrameURL { return _mainFrame.provisionalDataSource.request.URL.absoluteString; }
- (void)setMainFrameURL:(NSString *)address {
    NSURL *url = address ? [NSURL URLWithString:address] : nil;
    if (url) [_mainFrame loadRequest:[NSURLRequest requestWithURL:url]];
}
- (DOMDocument *)mainFrameDocument { return nil; }
- (NSString *)mainFrameTitle { return @""; }
- (NSImage *)mainFrameIcon { return WLPageIcon(); }

- (void)takeStringURLFrom:(id)sender { self.mainFrameURL = [sender stringValue]; }
- (void)stopLoading:(id)sender { [_mainFrame stopLoading]; }
- (void)reload:(id)sender { [_mainFrame reload]; }
- (void)reloadFromOrigin:(id)sender { [_mainFrame reloadFromOrigin]; }

- (WebBackForwardList *)backForwardList { return _list; }
- (void)setMaintainsBackForwardList:(BOOL)flag {
    if (flag != (_list != nil)) _list = flag ? [WebBackForwardList new] : nil;
}
- (BOOL)canGoBack { return _list.backItem != nil; }
- (BOOL)canGoForward { return _list.forwardItem != nil; }
/// The list stays where it is until the page is there, which never happens.
- (BOOL)goToBackForwardItem:(WebHistoryItem *)item {
    NSURL *url = item.URLString ? [NSURL URLWithString:item.URLString] : nil;
    if (!url) return NO;
    [_mainFrame load:[NSURLRequest requestWithURL:url] type:WebNavigationTypeBackForward unreachableURL:nil];
    return YES;
}
- (BOOL)goBack { return [self goToBackForwardItem:_list.backItem]; }
- (BOOL)goForward { return [self goToBackForwardItem:_list.forwardItem]; }
- (void)goBack:(id)sender { [self goBack]; }
- (void)goForward:(id)sender { [self goForward]; }

// How pages would look

- (BOOL)canMakeTextLarger { return WLLargerText(self.textSizeMultiplier) != 0; }
- (BOOL)canMakeTextSmaller { return WLSmallerText(self.textSizeMultiplier) != 0; }
- (BOOL)canMakeTextStandardSize { return self.textSizeMultiplier != 1; }
- (void)makeTextLarger:(id)sender {
    if (self.canMakeTextLarger) self.textSizeMultiplier = WLLargerText(self.textSizeMultiplier);
}
- (void)makeTextSmaller:(id)sender {
    if (self.canMakeTextSmaller) self.textSizeMultiplier = WLSmallerText(self.textSizeMultiplier);
}
- (void)makeTextStandardSize:(id)sender { self.textSizeMultiplier = 1; }

/// QUIRK: it doesn't say the real version. Observed on macOS 27.0; `testViews` pins it.
- (NSString *)userAgentForURL:(NSURL *)url {
    return self.customUserAgent ?: [WebView _standardUserAgentWithApplicationName:self.applicationNameForUserAgent];
}
/// The same without a view; the name is added as it is.
+ (NSString *)_standardUserAgentWithApplicationName:(NSString *)name {
    NSString *common = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)";
    return name.length ? [NSString stringWithFormat:@"%@ %@", common, name] : common;
}
// Settings that no header declares.

/// While callbacks are deferred, loads wait to tell of their end.
- (BOOL)defersCallbacks { return _defersCallbacks; }
- (void)setDefersCallbacks:(BOOL)defers {
    _defersCallbacks = defers;
    while (!_defersCallbacks && _deferredCallbacks.count) {
        dispatch_block_t callback = _deferredCallbacks.firstObject;
        [_deferredCallbacks removeObjectAtIndex:0];
        callback();
    }
}
- (void)whenCallbacksAreAllowed:(dispatch_block_t)callback {
    if (!_defersCallbacks) return callback();
    if (!_deferredCallbacks) _deferredCallbacks = [NSMutableArray new];
    [_deferredCallbacks addObject:callback];
}
/// Nothing comes from a cache in memory, so nobody hears of it.
- (void)setMemoryCacheDelegateCallsEnabled:(BOOL)isEnabled {}
/// Who would hear of the forms in a page.
- (id)_formDelegate { return _formDelegate; }
- (void)_setFormDelegate:(id)delegate { _formDelegate = delegate; }
/// How large the whole page is shown; apart from the size of its text.
- (float)pageSizeMultiplier { return _pageSizeMultiplier; }
- (void)setPageSizeMultiplier:(float)multiplier { _pageSizeMultiplier = multiplier; }

- (NSString *)preferencesIdentifier { return self.preferences.identifier; }
- (void)setPreferencesIdentifier:(NSString *)identifier { self.preferences = [WebPreferences preferencesWithIdentifier:identifier]; }
- (void)setPreferences:(WebPreferences *)preferences { _preferences = preferences ?: WebPreferences.standardPreferences; }

// Scripts

- (NSString *)stringByEvaluatingJavaScriptFromString:(NSString *)script { return @""; }
- (WebScriptObject *)windowScriptObject { return _mainFrame.windowObject; }

// What is selected, and where things are: nothing, as there is no page.

- (BOOL)supportsTextEncoding { return YES; }
- (BOOL)searchFor:(NSString *)string direction:(BOOL)forward caseSensitive:(BOOL)isCaseSensitive wrap:(BOOL)wraps { return NO; }
- (NSDictionary *)elementAtPoint:(NSPoint)point { return nil; }
- (NSArray *)pasteboardTypesForSelection { return @[]; }
- (NSArray *)pasteboardTypesForElement:(NSDictionary *)element { return @[]; }
- (void)writeSelectionWithPasteboardTypes:(NSArray *)types toPasteboard:(NSPasteboard *)pasteboard {}
- (void)writeElement:(NSDictionary *)element withPasteboardTypes:(NSArray *)types toPasteboard:(NSPasteboard *)pasteboard {}
- (void)moveDragCaretToPoint:(NSPoint)point {}
- (void)removeDragCaret {}
- (DOMCSSStyleDeclaration *)computedStyleForElement:(DOMElement *)element pseudoElement:(NSString *)pseudoElement { return nil; }
- (DOMRange *)editableDOMRangeForPoint:(NSPoint)point { return nil; }
- (void)setSelectedDOMRange:(DOMRange *)range affinity:(NSSelectionAffinity)affinity {}
- (DOMRange *)selectedDOMRange { return nil; }
- (NSSelectionAffinity)selectionAffinity { return NSSelectionAffinityDownstream; }
- (BOOL)maintainsInactiveSelection { return NO; }
- (DOMCSSStyleDeclaration *)styleDeclarationWithText:(NSString *)text { return nil; }

// Editing

- (BOOL)isEditable { return _editable; }
- (void)setEditable:(BOOL)isEditable { _editable = isEditable; }
- (DOMCSSStyleDeclaration *)typingStyle { return _typingStyle; }
- (void)setTypingStyle:(DOMCSSStyleDeclaration *)style { _typingStyle = style; }
- (BOOL)smartInsertDeleteEnabled { return _smartInsertDeleteEnabled; }
- (void)setSmartInsertDeleteEnabled:(BOOL)isEnabled { _smartInsertDeleteEnabled = isEnabled; }
- (BOOL)isContinuousSpellCheckingEnabled { return _continuousSpellCheckingEnabled; }
- (void)setContinuousSpellCheckingEnabled:(BOOL)isEnabled { _continuousSpellCheckingEnabled = isEnabled; }
- (void)toggleContinuousSpellChecking:(id)sender { _continuousSpellCheckingEnabled = !_continuousSpellCheckingEnabled; }
- (void)toggleSmartInsertDelete:(id)sender { _smartInsertDeleteEnabled = !_smartInsertDeleteEnabled; }
- (id<WebEditingDelegate>)editingDelegate { return _editingDelegate; }
- (void)setEditingDelegate:(id<WebEditingDelegate>)delegate { _editingDelegate = delegate; }
- (NSInteger)spellCheckerDocumentTag {
    if (!_documentTag) _documentTag = [NSSpellChecker uniqueSpellDocumentTag];
    return _documentTag;
}
- (NSUndoManager *)undoManager {
    if ([_editingDelegate respondsToSelector:@selector(undoManagerForWebView:)]) return [_editingDelegate undoManagerForWebView:self];
    return super.undoManager;
}

- (void)replaceSelectionWithNode:(DOMNode *)node {}
- (void)replaceSelectionWithText:(NSString *)text {}
- (void)replaceSelectionWithMarkupString:(NSString *)markup {}
- (void)replaceSelectionWithArchive:(WebArchive *)archive {}
- (void)deleteSelection {}
- (void)applyStyle:(DOMCSSStyleDeclaration *)style {}

/// The actions change the selection, or do something with it.
#define ACTION(name) - (void)name:(id)sender {}
ACTION(copy) ACTION(cut) ACTION(paste) ACTION(copyFont) ACTION(pasteFont) ACTION(delete) ACTION(pasteAsPlainText) ACTION(pasteAsRichText)
ACTION(changeFont) ACTION(changeAttributes) ACTION(changeDocumentBackgroundColor) ACTION(changeColor)
ACTION(alignCenter) ACTION(alignJustified) ACTION(alignLeft) ACTION(alignRight)
ACTION(checkSpelling) ACTION(showGuessPanel) ACTION(performFindPanelAction) ACTION(startSpeaking) ACTION(stopSpeaking)
ACTION(moveToBeginningOfSentence) ACTION(moveToBeginningOfSentenceAndModifySelection) ACTION(moveToEndOfSentence) ACTION(moveToEndOfSentenceAndModifySelection)
ACTION(selectSentence) ACTION(overWrite)

- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item {
    SEL action = item.action;
    if (action == @selector(goBack:)) return self.canGoBack;
    if (action == @selector(goForward:)) return self.canGoForward;
    if (action == @selector(makeTextLarger:)) return self.canMakeTextLarger;
    if (action == @selector(makeTextSmaller:)) return self.canMakeTextSmaller;
    if (action == @selector(makeTextStandardSize:)) return self.canMakeTextStandardSize;
    if (action == @selector(stopLoading:)) return self.loading;
    static NSSet *always;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ always = [NSSet setWithArray:@[@"reload:", @"reloadFromOrigin:", @"takeStringURLFrom:", @"toggleContinuousSpellChecking:", @"toggleSmartInsertDelete:"]]; });
    return action && [always containsObject:NSStringFromSelector(action)];
}

@end
