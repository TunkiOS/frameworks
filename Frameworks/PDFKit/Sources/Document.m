#import "Internal.h"

NSNotificationName const PDFDocumentChangedContents = @"PDFDocumentChangedContents";

@implementation PDFDocument {
    NSURL *_documentURL;
    NSData *_data;
    CGPDFDocumentRef _documentRef;
    /// The pages. One of the file is its number until somebody asks for it.
    NSMutableArray *_pages;
    /// The pages by their dictionaries in the file.
    NSMapTable *_pagesByDictionary;
    NSDictionary *_attributes;
    PDFOutline *_outlineRoot;
    BOOL _hasReadOutline, _isEdited, _isFinding, _hadPassword;
    /// Counts searches, so that one that was cancelled stops.
    NSUInteger _search;
}

- (instancetype)init {
    if ((self = [super init])) _pages = [NSMutableArray new];
    return self;
}
- (instancetype)initWithData:(NSData *)data {
    if (!data || !(self = [super init])) return nil;
    _pages = [NSMutableArray new];
    return [self readData:data] ? self : nil;
}
- (instancetype)initWithURL:(NSURL *)url {
    if (!url || !(self = [super init])) return nil;
    _pages = [NSMutableArray new];
    _documentURL = [url copy];
    NSData *data = [NSData dataWithContentsOfURL:url options:NSDataReadingMappedIfSafe error:NULL];
    return data && [self readData:data] ? self : nil;
}
- (BOOL)readData:(NSData *)data {
    _data = [data copy];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)_data);
    _documentRef = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    if (!_documentRef) return NO;
    // A document that is locked has its pages already, without contents.
    size_t count = CGPDFDocumentGetNumberOfPages(_documentRef);
    for (size_t number = 1; number <= count; number++) [_pages addObject:@(number)];
    return YES;
}
- (void)dealloc { CGPDFDocumentRelease(_documentRef); }

/// An outline whose destinations are in the pages of another document, by their places.
static PDFOutline *CopyOutline(PDFOutline *item, PDFDocument *from, PDFDocument *to) {
    PDFOutline *copy = [PDFOutline new];
    copy.label = item.label;
    copy.isOpen = item.isOpen;
    PDFDestination *destination = item.destination;
    if (destination) {
        NSUInteger index = destination.page ? [from indexForPage:destination.page] : NSNotFound;
        PDFDestination *other = [[PDFDestination alloc] initWithPage:(id _Nonnull)[to pageAtIndex:index] atPoint:destination.point];
        other.zoom = destination.zoom;
        copy.destination = other;
    } else if (item.action) {
        copy.action = [item.action copy];
    }
    for (NSUInteger i = 0; i < item.numberOfChildren; i++) [copy insertChild:CopyOutline([item childAtIndex:i], from, to) atIndex:i];
    return copy;
}
- (id)copyWithZone:(NSZone *)zone {
    PDFDocument *copy = [[self.class allocWithZone:zone] init];
    copy->_documentURL = _documentURL;
    copy->_data = _data;
    copy->_documentRef = CGPDFDocumentRetain(_documentRef);
    copy->_delegate = _delegate;
    copy->_attributes = _attributes;
    copy->_isEdited = _isEdited;
    for (NSUInteger i = 0; i < _pages.count; i++) {
        PDFPage *page = [[self pageAtIndex:i] copy];
        // The annotations are read before the page belongs to the copy, so that both have the same ones.
        [page setDocument:copy];
        [copy->_pages addObject:page];
    }
    PDFOutline *outline = self.outlineRoot;
    if (outline) {
        copy->_outlineRoot = CopyOutline(outline, self, copy);
        [copy->_outlineRoot setDocument:copy];
    }
    copy->_hasReadOutline = YES;
    return copy;
}

- (void)noteChange {
    _isEdited = YES;
    [NSNotificationCenter.defaultCenter postNotificationName:PDFDocumentChangedContents object:self];
}

#pragma mark The file

- (NSURL *)documentURL { return _documentURL; }
- (CGPDFDocumentRef)documentRef { return _documentRef; }
- (NSDictionary *)documentAttributes {
    if (!_attributes) {
        if (self.isLocked) return @{};
        _attributes = PDFReadAttributes(_documentRef);
    }
    return _attributes;
}
- (void)setDocumentAttributes:(NSDictionary *)attributes {
    _attributes = [attributes copy] ?: @{};
    [self noteChange];
}
- (NSInteger)majorVersion {
    int major = 0, minor = 0;
    if (_documentRef) CGPDFDocumentGetVersion(_documentRef, &major, &minor);
    return major;
}
- (NSInteger)minorVersion {
    int major = 0, minor = 0;
    if (_documentRef) CGPDFDocumentGetVersion(_documentRef, &major, &minor);
    return minor;
}
- (BOOL)isEncrypted { return _documentRef && CGPDFDocumentIsEncrypted(_documentRef); }
- (BOOL)isLocked { return _documentRef && !CGPDFDocumentIsUnlocked(_documentRef); }
- (BOOL)unlockWithPassword:(NSString *)password {
    if (!_documentRef || !password) return NO;
    BOOL wasLocked = self.isLocked;
    if (!CGPDFDocumentUnlockWithPassword(_documentRef, password.UTF8String)) return NO;
    _hadPassword = YES;
    if (!wasLocked) return YES;
    // What was read of the pages before had no contents.
    if (!_isEdited) for (NSUInteger i = 0; i < _pages.count; i++) _pages[i] = @(i + 1);
    [self post:PDFDocumentDidUnlockNotification to:@selector(documentDidUnlock:) info:nil];
    return YES;
}

/// Everything is allowed that the file doesn't forbid.
- (PDFAccessPermissions)accessPermissions { return self.isEncrypted ? (PDFAccessPermissions)CGPDFDocumentGetAccessPermissions(_documentRef) : 0xFF; }
- (BOOL)allows:(PDFAccessPermissions)permission { return (self.accessPermissions & permission) != 0; }
- (BOOL)allowsPrinting { return [self allows:PDFAllowsLowQualityPrinting]; }
- (BOOL)allowsCopying { return [self allows:PDFAllowsContentCopying]; }
- (BOOL)allowsDocumentChanges { return [self allows:PDFAllowsDocumentChanges]; }
- (BOOL)allowsDocumentAssembly { return [self allows:PDFAllowsDocumentAssembly]; }
- (BOOL)allowsContentAccessibility { return [self allows:PDFAllowsContentAccessibility]; }
- (BOOL)allowsCommenting { return [self allows:PDFAllowsCommenting]; }
- (BOOL)allowsFormFieldEntry { return [self allows:PDFAllowsFormFieldEntry]; }
/// Core Graphics doesn't say whose password it got. Who may do everything counts as the owner.
- (PDFDocumentPermissions)permissionsStatus {
    if (self.isLocked) return kPDFDocumentPermissionsNone;
    if (!self.isEncrypted) return kPDFDocumentPermissionsOwner;
    return _hadPassword && self.accessPermissions == 0xFF ? kPDFDocumentPermissionsOwner : kPDFDocumentPermissionsUser;
}

#pragma mark Pages

- (NSUInteger)pageCount { return _pages.count; }
- (Class)pageClass {
    id<PDFDocumentDelegate> delegate = _delegate;
    return [delegate respondsToSelector:@selector(classForPage)] ? delegate.classForPage : PDFPage.class;
}
- (PDFPage *)pageAtIndex:(NSUInteger)index {
    @synchronized(self) {
        if (index >= _pages.count) return nil;
        id page = _pages[index];
        if (![page isKindOfClass:NSNumber.class]) return page;
        page = [[self.pageClass alloc] initWithPageRef:CGPDFDocumentGetPage(_documentRef, [page unsignedIntegerValue]) document:self];
        if (page) _pages[index] = page;
        return page;
    }
}
- (NSUInteger)indexForPage:(PDFPage *)page { return page ? [_pages indexOfObjectIdenticalTo:page] : NSNotFound; }
- (void)insertPage:(PDFPage *)page atIndex:(NSUInteger)index {
    if (!page) return;
    if (index > _pages.count) [NSException raise:NSRangeException format:@"A document with %lu pages can't get one at %lu.", _pages.count, index];
    // The annotations of a page are read while it belongs to its own document.
    (void)page.annotations;
    [_pages insertObject:page atIndex:index];
    [page setDocument:self];
    [self noteChange];
}
- (void)removePageAtIndex:(NSUInteger)index {
    PDFPage *page = [self pageAtIndex:index];
    if (!page) return;
    (void)page.annotations;
    [_pages removeObjectAtIndex:index];
    if (page.document == self) [page setDocument:nil];
    [self noteChange];
}
- (void)exchangePageAtIndex:(NSUInteger)first withPageAtIndex:(NSUInteger)second {
    if (first >= _pages.count || second >= _pages.count) return;
    [_pages exchangeObjectAtIndex:first withObjectAtIndex:second];
    [self noteChange];
}
- (PDFPage *)pageForDictionary:(CGPDFDictionaryRef)dictionary {
    if (!_pagesByDictionary) {
        _pagesByDictionary = [[NSMapTable alloc] initWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality valueOptions:NSPointerFunctionsWeakMemory capacity:_pages.count];
        for (NSUInteger i = 0; i < _pages.count; i++) {
            PDFPage *page = [self pageAtIndex:i];
            if (page.pageRef) [_pagesByDictionary setObject:page forKey:(__bridge id)(void *)CGPDFPageGetDictionary(page.pageRef)];
        }
    }
    return [_pagesByDictionary objectForKey:(__bridge id)(void *)dictionary];
}
- (Class)classForAnnotationClass:(Class)annotationClass type:(NSString *)type {
    id<PDFDocumentDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(classForAnnotationType:)]) return [delegate classForAnnotationType:type] ?: annotationClass;
    if ([delegate respondsToSelector:@selector(classForAnnotationClass:)]) return [delegate classForAnnotationClass:annotationClass] ?: annotationClass;
    return annotationClass;
}

- (PDFOutline *)outlineRoot {
    if (!_hasReadOutline && !self.isLocked) {
        _hasReadOutline = YES;
        _outlineRoot = PDFReadOutline(_documentRef, self);
        [_outlineRoot setDocument:self];
    }
    return _outlineRoot;
}
- (void)setOutlineRoot:(PDFOutline *)outline {
    _hasReadOutline = YES;
    if (_outlineRoot != outline) [_outlineRoot setDocument:nil];
    _outlineRoot = outline;
    [outline setDocument:self];
    [self noteChange];
}
- (PDFOutline *)outlineItemForSelection:(PDFSelection *)selection { return nil; }

#pragma mark Writing

- (NSData *)dataRepresentation { return [self dataRepresentationWithOptions:@{}]; }
/// The bytes of the file if nothing has changed, and otherwise a new file.
- (NSData *)dataRepresentationWithOptions:(NSDictionary *)options {
    if (self.isLocked) return _data;
    if (_data && !_isEdited && !options.count) return _data;
    if (!_pages.count) return nil;
    NSMutableArray<PDFPage *> *pages = [NSMutableArray new];
    for (NSUInteger i = 0; i < _pages.count; i++) {
        PDFPage *page = [self pageAtIndex:i];
        if (page) [pages addObject:page];
    }
    void (^post)(NSNotificationName, NSUInteger) = ^(NSNotificationName name, NSUInteger index) {
        [NSNotificationCenter.defaultCenter postNotificationName:name object:self userInfo:@{PDFDocumentPageIndexKey: @(index)}];
    };
    return PDFWritePages(pages, self.documentAttributes, self.outlineRoot, options, ^(NSUInteger i) { post(PDFDocumentDidBeginPageWriteNotification, i); }, ^(NSUInteger i) { post(PDFDocumentDidEndPageWriteNotification, i); });
}
- (BOOL)writeToFile:(NSString *)path { return [self writeToFile:path withOptions:nil]; }
- (BOOL)writeToFile:(NSString *)path withOptions:(NSDictionary<PDFDocumentWriteOption, id> *)options { return path && [self writeToURL:[NSURL fileURLWithPath:path] withOptions:options]; }
- (BOOL)writeToURL:(NSURL *)url { return [self writeToURL:url withOptions:nil]; }
- (BOOL)writeToURL:(NSURL *)url withOptions:(NSDictionary<PDFDocumentWriteOption, id> *)options {
    [NSNotificationCenter.defaultCenter postNotificationName:PDFDocumentDidBeginWriteNotification object:self];
    BOOL isWritten = [[self dataRepresentationWithOptions:options ?: @{}] writeToURL:url atomically:YES];
    [NSNotificationCenter.defaultCenter postNotificationName:PDFDocumentDidEndWriteNotification object:self];
    return isWritten;
}
- (NSPrintOperation *)printOperationForPrintInfo:(NSPrintInfo *)printInfo scalingMode:(PDFPrintScalingMode)scaleMode autoRotate:(BOOL)doRotate {
    if (!_pages.count || !self.allowsPrinting) return nil;
    NSPrintInfo *info = [printInfo ?: NSPrintInfo.sharedPrintInfo copy];
    NSView *view = PDFPrintingView(self, info, scaleMode, doRotate);
    // The view fills the paper by itself.
    info.leftMargin = info.rightMargin = info.topMargin = info.bottomMargin = 0;
    info.horizontallyCentered = info.verticallyCentered = NO;
    return [NSPrintOperation printOperationWithView:view printInfo:info];
}

#pragma mark Text

/// Posts a notification, which the delegate gets as well.
- (void)post:(NSNotificationName)name to:(SEL)selector info:(NSDictionary *)info {
    NSNotification *notification = [NSNotification notificationWithName:name object:self userInfo:info];
    [NSNotificationCenter.defaultCenter postNotification:notification];
    id delegate = _delegate;
    if ([delegate respondsToSelector:selector]) ((void (*)(id, SEL, NSNotification *))[delegate methodForSelector:selector])(delegate, selector, notification);
}

// No text is read from pages, so that nothing is found and nothing is selected.
- (NSString *)string { return _pages.count ? nil : @""; }
- (NSArray<PDFSelection *> *)findString:(NSString *)string withOptions:(NSStringCompareOptions)options { return @[]; }
- (PDFSelection *)findString:(NSString *)string fromSelection:(PDFSelection *)selection withOptions:(NSStringCompareOptions)options { return nil; }
- (void)beginFindString:(NSString *)string withOptions:(NSStringCompareOptions)options { [self beginFindStrings:string ? @[string] : @[] withOptions:options]; }
- (void)beginFindStrings:(NSArray<NSString *> *)strings withOptions:(NSStringCompareOptions)options {
    if (_isFinding) [self cancelFindString];
    _isFinding = YES;
    NSUInteger search = ++_search;
    [self post:PDFDocumentDidBeginFindNotification to:@selector(documentDidBeginDocumentFind:) info:nil];
    dispatch_async(dispatch_get_main_queue(), ^{
        for (NSUInteger i = 0; i < self->_pages.count && search == self->_search; i++) {
            [self post:PDFDocumentDidBeginPageFindNotification to:@selector(documentDidBeginPageFind:) info:@{PDFDocumentPageIndexKey: @(i)}];
            [self post:PDFDocumentDidEndPageFindNotification to:@selector(documentDidEndPageFind:) info:@{PDFDocumentPageIndexKey: @(i)}];
        }
        if (search == self->_search) [self endFind];
    });
}
- (void)endFind {
    _isFinding = NO;
    _search++;
    [self post:PDFDocumentDidEndFindNotification to:@selector(documentDidEndDocumentFind:) info:nil];
}
- (BOOL)isFinding { return _isFinding; }
- (void)cancelFindString { if (_isFinding) [self endFind]; }
- (PDFSelection *)selectionForEntireDocument { return nil; }
- (PDFSelection *)selectionFromPage:(PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(PDFPage *)endPage atPoint:(NSPoint)endPoint { return nil; }
- (PDFSelection *)selectionFromPage:(PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(PDFPage *)endPage atPoint:(NSPoint)endPoint withGranularity:(PDFSelectionGranularity)granularity { return nil; }
- (PDFSelection *)selectionFromPage:(PDFPage *)startPage atCharacterIndex:(NSUInteger)startCharacter toPage:(PDFPage *)endPage atCharacterIndex:(NSUInteger)endCharacter { return nil; }
@end
