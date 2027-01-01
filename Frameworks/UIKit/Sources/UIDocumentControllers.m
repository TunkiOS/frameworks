#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <dlfcn.h>

NSErrorDomain const UIDocumentBrowserErrorDomain = @"com.apple.DocumentManager";
UIDocumentCreationIntent const UIDocumentCreationIntentDefault = @"UIDocumentCreationIntentDefault";

// Loads a framework the class needs only at run time, by its install name, and gives one of its classes.
static Class UIKitLoadedClass(const char *framework, NSString *name) {
    Class found = NSClassFromString(name);
    if (found) return found;
    dlopen(framework, RTLD_LAZY | RTLD_GLOBAL);
    return NSClassFromString(name);
}

// MARK: Core Data documents

// The parts of Core Data's public interface a managed document uses, declared here because UIKit does not
// link Core Data.
@protocol UIKitCoreDataModel <NSObject>
+ (id)mergedModelFromBundles:(NSArray *)bundles;
@end

@protocol UIKitCoreDataCoordinator <NSObject>
- (instancetype)initWithManagedObjectModel:(id)model;
- (id)addPersistentStoreWithType:(NSString *)storeType configuration:(NSString *)configuration URL:(NSURL *)storeURL options:(NSDictionary *)options error:(NSError **)error;
- (NSArray *)persistentStores;
@end

@protocol UIKitCoreDataContext <NSObject>
- (instancetype)initWithConcurrencyType:(NSUInteger)type;
- (void)setPersistentStoreCoordinator:(id)coordinator;
- (id)persistentStoreCoordinator;
- (void)setParentContext:(id)parent;
- (id)parentContext;
- (BOOL)hasChanges;
- (BOOL)save:(NSError **)error;
- (void)performBlockAndWait:(void (^)(void))block;
@end

static const char *const UIKitCoreDataPath = "/System/Library/Frameworks/CoreData.framework/CoreData";

@implementation UIManagedDocument {
    id<UIKitCoreDataContext> _context;
    id<UIKitCoreDataContext> _parent;
    id<UIKitCoreDataCoordinator> _coordinator;
    id _model;
}

+ (NSString *)persistentStoreName { return @"persistentStore"; }

- (NSManagedObjectModel *)managedObjectModel {
    if (!_model) _model = [(Class<UIKitCoreDataModel>)UIKitLoadedClass(UIKitCoreDataPath, @"NSManagedObjectModel") mergedModelFromBundles:nil];
    return _model;
}

// QUIRK: the document's context is on the main queue, and its parent, on a private queue, holds the store
// coordinator; observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (NSManagedObjectContext *)managedObjectContext {
    if (!_context) {
        Class contextClass = UIKitLoadedClass(UIKitCoreDataPath, @"NSManagedObjectContext");
        Class coordinatorClass = UIKitLoadedClass(UIKitCoreDataPath, @"NSPersistentStoreCoordinator");
        _coordinator = [[coordinatorClass alloc] initWithManagedObjectModel:self.managedObjectModel];
        _parent = [[contextClass alloc] initWithConcurrencyType:1];
        [_parent setPersistentStoreCoordinator:_coordinator];
        _context = [[contextClass alloc] initWithConcurrencyType:2];
        [_context setParentContext:_parent];
    }
    return (NSManagedObjectContext *)_context;
}

- (NSString *)persistentStoreTypeForFileType:(NSString *)fileType { return @"SQLite"; }

- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError **)error {
    [self managedObjectContext];
    return [_coordinator addPersistentStoreWithType:[self persistentStoreTypeForFileType:fileType] configuration:configuration URL:storeURL options:storeOptions error:error] != nil;
}

- (BOOL)readAdditionalContentFromURL:(NSURL *)absoluteURL error:(NSError **)error { return YES; }

- (id)additionalContentForURL:(NSURL *)absoluteURL error:(NSError **)error { return NSNull.null; }

- (BOOL)writeAdditionalContent:(id)content toURL:(NSURL *)absoluteURL originalContentsURL:(NSURL *)absoluteOriginalContentsURL error:(NSError **)error { return YES; }

- (NSURL *)storeURLIn:(NSURL *)package {
    return [[package URLByAppendingPathComponent:@"StoreContent" isDirectory:YES] URLByAppendingPathComponent:UIManagedDocument.persistentStoreName];
}

// Sets the store up in the package, once.
- (BOOL)attachStoreIn:(NSURL *)package error:(NSError **)error {
    [self managedObjectContext];
    if (_coordinator.persistentStores.count) return YES;
    NSURL *store = [self storeURLIn:package];
    if (![[NSFileManager defaultManager] createDirectoryAtURL:store.URLByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:error]) return NO;
    return [self configurePersistentStoreCoordinatorForURL:store ofType:self.fileType modelConfiguration:_modelConfiguration storeOptions:_persistentStoreOptions error:error];
}

- (BOOL)readFromURL:(NSURL *)url error:(NSError **)outError {
    if (![self attachStoreIn:url error:outError]) return NO;
    return [self readAdditionalContentFromURL:[url URLByAppendingPathComponent:@"AdditionalContent"] error:outError];
}

// QUIRK: the contents to save are a dictionary of the additional content, the file type and the parent
// context; observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (id)contentsForType:(NSString *)typeName error:(NSError **)outError {
    id additional = [self additionalContentForURL:self.fileURL error:outError] ?: NSNull.null;
    [self managedObjectContext];
    return @{@"additionalContent": additional, @"fileType": typeName ?: @"", @"parentContext": _parent};
}

- (BOOL)writeContents:(id)contents toURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation originalContentsURL:(NSURL *)originalContentsURL error:(NSError **)outError {
    if (![self attachStoreIn:url error:outError]) return NO;
    __block BOOL saved = YES;
    __block NSError *failure = nil;
    id<UIKitCoreDataContext> child = _context, parent = _parent;
    void (^save)(id<UIKitCoreDataContext>) = ^(id<UIKitCoreDataContext> context) {
        [context performBlockAndWait:^{
            NSError *error = nil;
            if (saved && context.hasChanges && ![context save:&error]) {
                saved = NO;
                failure = error;
            }
        }];
    };
    save(child);
    save(parent);
    if (!saved) {
        if (outError) *outError = failure;
        return NO;
    }
    id additional = [contents isKindOfClass:NSDictionary.class] ? contents[@"additionalContent"] : nil;
    if (additional && additional != NSNull.null) {
        return [self writeAdditionalContent:additional toURL:[url URLByAppendingPathComponent:@"AdditionalContent"] originalContentsURL:originalContentsURL error:outError];
    }
    return YES;
}

@end

// MARK: The document browser

@interface UIDocumentBrowserTransitionController ()
- (instancetype)initForDocument;
@end

@implementation UIDocumentBrowserViewController {
    NSArray<UTType *> *_types;
}

// QUIRK: a browser is shown as a form sheet, allows creating documents, shows thumbnails at a ratio of 0.75 and
// has no actions or extra buttons; nil types mean any content. Observed on Mac Catalyst 27.0, pinned by
// testDocumentControllers.
- (instancetype)initForOpeningContentTypes:(NSArray<UTType *> *)contentTypes {
    self = [super initWithNibName:nil bundle:nil];
    if (self) [self setUpWithTypes:contentTypes ?: @[UTTypeContent]];
    return self;
}

- (instancetype)initForOpeningFilesWithContentTypes:(NSArray<NSString *> *)allowedContentTypes {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        NSMutableArray<UTType *> *types = [NSMutableArray array];
        for (NSString *identifier in allowedContentTypes ?: @[UTTypeContent.identifier]) {
            UTType *type = [UTType typeWithIdentifier:identifier];
            if (type) [types addObject:type];
        }
        [self setUpWithTypes:types];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self setUpWithTypes:@[UTTypeContent]];
    return self;
}

- (void)setUpWithTypes:(NSArray<UTType *> *)types {
    _types = [types copy];
    _allowsDocumentCreation = YES;
    _defaultDocumentAspectRatio = 0.75;
    _customActions = @[];
    _additionalLeadingNavigationBarButtonItems = @[];
    _additionalTrailingNavigationBarButtonItems = @[];
    self.modalPresentationStyle = UIModalPresentationFormSheet;
}

// QUIRK: a browser made with no types, by init or for a nib, is as one given nil, and it can be the first responder. Observed on Mac Catalyst 27.0, pinned by runSystemControllerDefaultTests.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) [self setUpWithTypes:@[UTTypeContent]];
    return self;
}

- (BOOL)canBecomeFirstResponder { return YES; }

- (NSArray<NSString *> *)allowedContentTypes { return [_types valueForKey:@"identifier"]; }
- (NSArray<NSString *> *)recentDocumentsContentTypes { return [_types valueForKey:@"identifier"]; }
- (NSArray<UTType *> *)contentTypesForRecentDocuments { return _types; }

// QUIRK: revealing calls back on the main queue with no URL and no error; observed on Mac Catalyst 27.0,
// pinned by testDocumentControllers.
- (void)revealDocumentAtURL:(NSURL *)url importIfNeeded:(BOOL)importIfNeeded completion:(void (^)(NSURL *, NSError *))completion {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, nil); });
}

- (void)importDocumentAtURL:(NSURL *)documentURL nextToDocumentAtURL:(NSURL *)neighbourURL mode:(UIDocumentBrowserImportMode)importMode completionHandler:(void (^)(NSURL *, NSError *))completion {
    NSURL *destination = [neighbourURL.URLByDeletingLastPathComponent URLByAppendingPathComponent:documentURL.lastPathComponent];
    NSError *error = nil;
    BOOL done = NO;
    NSFileManager *files = [NSFileManager defaultManager];
    if (importMode == UIDocumentBrowserImportModeNone) {
        error = [NSError errorWithDomain:UIDocumentBrowserErrorDomain code:UIDocumentBrowserErrorGeneric userInfo:nil];
    } else if (importMode == UIDocumentBrowserImportModeMove) {
        done = [files moveItemAtURL:documentURL toURL:destination error:&error];
    } else {
        done = [files copyItemAtURL:documentURL toURL:destination error:&error];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        if (done) {
            if ([self.delegate respondsToSelector:@selector(documentBrowser:didImportDocumentAtURL:toDestinationURL:)]) {
                [self.delegate documentBrowser:self didImportDocumentAtURL:documentURL toDestinationURL:destination];
            }
        } else if ([self.delegate respondsToSelector:@selector(documentBrowser:failedToImportDocumentAtURL:error:)]) {
            [self.delegate documentBrowser:self failedToImportDocumentAtURL:documentURL error:error];
        }
        if (completion) completion(done ? destination : nil, done ? nil : error);
    });
}

// QUIRK: renaming moves the file to the proposed name with its extension kept, and gives the new URL on the
// main queue; observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (void)renameDocumentAtURL:(NSURL *)documentURL proposedName:(NSString *)proposedName completionHandler:(void (^)(NSURL *, NSError *))completionHandler {
    NSString *extension = documentURL.pathExtension;
    NSURL *renamed = [documentURL.URLByDeletingLastPathComponent URLByAppendingPathComponent:proposedName];
    if (extension.length && ![proposedName.pathExtension isEqualToString:extension]) renamed = [renamed URLByAppendingPathExtension:extension];
    NSError *error = nil;
    BOOL done = [renamed isEqual:documentURL] || [[NSFileManager defaultManager] moveItemAtURL:documentURL toURL:renamed error:&error];
    dispatch_async(dispatch_get_main_queue(), ^{
        if (completionHandler) completionHandler(done ? renamed : nil, done ? nil : error);
    });
}

- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentAtURL:(NSURL *)documentURL {
    return [[UIDocumentBrowserTransitionController alloc] initForDocument];
}

- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentURL:(NSURL *)documentURL {
    return [self transitionControllerForDocumentAtURL:documentURL];
}

@end

@implementation UIDocumentBrowserTransitionController

- (instancetype)initForDocument { return [super init]; }

// QUIRK: the opening animation lasts half a second; observed on Mac Catalyst 27.0, pinned by
// testDocumentControllers.
- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)transitionContext { return 0.5; }

// Nothing animates here: the destination's view is put in place and the transition ends.
- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext {
    UIView *to = [transitionContext viewForKey:UITransitionContextToViewKey];
    UIViewController *toController = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    if (to) {
        to.frame = toController ? [transitionContext finalFrameForViewController:toController] : transitionContext.containerView.bounds;
        [transitionContext.containerView addSubview:to];
    }
    [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
}

@end

// The conformances the SDK's header leaves out.
@interface UIDocumentBrowserAction () <NSCopying, NSSecureCoding>
@end

@implementation UIDocumentBrowserAction {
    void (^_handler)(NSArray<NSURL *> *);
}

+ (BOOL)supportsSecureCoding { return YES; }

// QUIRK: an action applies to every item ("public.item") and to several at once until told otherwise; observed
// on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (instancetype)initWithIdentifier:(NSString *)identifier localizedTitle:(NSString *)localizedTitle availability:(UIDocumentBrowserActionAvailability)availability handler:(void (^)(NSArray<NSURL *> *))handler {
    self = [super init];
    if (self) {
        _identifier = [identifier copy];
        _localizedTitle = [localizedTitle copy];
        _availability = availability;
        _handler = [handler copy];
        _supportedContentTypes = @[UTTypeItem.identifier];
        _supportsMultipleItems = YES;
    }
    return self;
}

// QUIRK: an action can be copied and archived, though the SDK does not declare it; the copy and the action read back
// are new objects of the same values. What the action does is not archived. Observed on Mac Catalyst 27.0, pinned by
// runValueArchivingTests.
- (id)copyWithZone:(NSZone *)zone {
    UIDocumentBrowserAction *copy = [[self.class allocWithZone:zone] init];
    copy->_identifier = [_identifier copy];
    copy->_localizedTitle = [_localizedTitle copy];
    copy->_availability = _availability;
    copy->_handler = _handler;
    copy.image = _image;
    copy.supportedContentTypes = _supportedContentTypes;
    copy.supportsMultipleItems = _supportsMultipleItems;
    return copy;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    if (_identifier) [coder encodeObject:_identifier forKey:@"identifier"];
    if (_localizedTitle) [coder encodeObject:_localizedTitle forKey:@"localizedTitle"];
    if (_image) [coder encodeObject:_image forKey:@"image"];
    if (_supportedContentTypes) [coder encodeObject:_supportedContentTypes forKey:@"supportedContentTypes"];
    [coder encodeInteger:_availability forKey:@"availability"];
    [coder encodeBool:_supportsMultipleItems forKey:@"supportsMultipleItems"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _identifier = [[coder decodeObjectOfClass:NSString.class forKey:@"identifier"] copy];
        _localizedTitle = [[coder decodeObjectOfClass:NSString.class forKey:@"localizedTitle"] copy];
        _image = [coder decodeObjectOfClass:UIImage.class forKey:@"image"];
        _supportedContentTypes = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, NSString.class, nil]
                                                       forKey:@"supportedContentTypes"];
        _availability = [coder decodeIntegerForKey:@"availability"];
        _supportsMultipleItems = [coder decodeBoolForKey:@"supportsMultipleItems"];
    }
    return self;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p> \"%@\"", self.class, self, _localizedTitle];
}

@end

// MARK: Document pickers

@implementation UIDocumentPickerViewController {
    NSArray *_items;
}

// QUIRK: opening in place is mode Open and as a copy Import; exporting moves (MoveToService) and as a copy
// exports (ExportToService); a picker is shown over the full screen. Observed on Mac Catalyst 27.0, pinned by
// testDocumentControllers.
- (instancetype)initWithItems:(NSArray *)items mode:(UIDocumentPickerMode)mode {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _items = [items copy];
        _documentPickerMode = mode;
        self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    }
    return self;
}

// QUIRK: a picker is made for the types or files it is to show, so making one with nothing, or from a nib,
// raises NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runClassCreationTests.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    [NSException raise:NSInvalidArgumentException format:@"%@ needs the content types to open or the files to export: make it with one of the initializers that take them.", self.class];
    return nil;
}

- (instancetype)init { return [self initWithNibName:nil bundle:nil]; }

- (instancetype)initWithDocumentTypes:(NSArray<NSString *> *)allowedUTIs inMode:(UIDocumentPickerMode)mode {
    return [self initWithItems:allowedUTIs mode:mode];
}

- (instancetype)initForOpeningContentTypes:(NSArray<UTType *> *)contentTypes asCopy:(BOOL)asCopy {
    return [self initWithItems:contentTypes mode:asCopy ? UIDocumentPickerModeImport : UIDocumentPickerModeOpen];
}

- (instancetype)initForOpeningContentTypes:(NSArray<UTType *> *)contentTypes {
    return [self initForOpeningContentTypes:contentTypes asCopy:NO];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) _items = @[];
    return self;
}

- (instancetype)initWithURL:(NSURL *)url inMode:(UIDocumentPickerMode)mode {
    return [self initWithItems:@[url] mode:mode];
}

- (instancetype)initWithURLs:(NSArray<NSURL *> *)urls inMode:(UIDocumentPickerMode)mode {
    return [self initWithItems:urls mode:mode];
}

// QUIRK: exporting a file that does not exist raises NSInternalInconsistencyException naming the file's error;
// observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (instancetype)initForExportingURLs:(NSArray<NSURL *> *)urls asCopy:(BOOL)asCopy {
    for (NSURL *url in urls) {
        NSError *error = nil;
        if (![url checkResourceIsReachableAndReturnError:&error]) {
            [NSException raise:NSInternalInconsistencyException format:@"-[UIDocumentPickerViewController initForExportingURLs:asCopy:] must be called with a URL pointing to an existing file: %@", error];
        }
    }
    return [self initWithItems:urls mode:asCopy ? UIDocumentPickerModeExportToService : UIDocumentPickerModeMoveToService];
}

- (instancetype)initForExportingURLs:(NSArray<NSURL *> *)urls {
    return [self initForExportingURLs:urls asCopy:NO];
}

@end

@implementation UIDocumentPickerExtensionViewController

- (void)dismissGrantingAccessToURL:(NSURL *)url {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)prepareForPresentationInMode:(UIDocumentPickerMode)mode {}

@end

@implementation UIDocumentMenuViewController {
    NSMutableArray<NSDictionary *> *_options;
}

// QUIRK: a menu is made for document types or a file, so making one with nothing, or from a nib,
// raises NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runClassCreationTests.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    [NSException raise:NSInvalidArgumentException format:@"%@ needs document types or a file: make it with initWithDocumentTypes:inMode: or initWithURL:inMode:.", self.class];
    return nil;
}

- (instancetype)init { return [self initWithNibName:nil bundle:nil]; }

- (instancetype)initWithDocumentTypes:(NSArray<NSString *> *)allowedUTIs inMode:(UIDocumentPickerMode)mode {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _options = [NSMutableArray array];
    return self;
}

- (instancetype)initWithURL:(NSURL *)url inMode:(UIDocumentPickerMode)mode {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _options = [NSMutableArray array];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) _options = [NSMutableArray array];
    return self;
}

- (void)addOptionWithTitle:(NSString *)title image:(UIImage *)image order:(UIDocumentMenuOrder)order handler:(void (^)(void))handler {
    NSMutableDictionary *option = [NSMutableDictionary dictionaryWithObject:[title copy] forKey:@"title"];
    if (image) option[@"image"] = image;
    if (handler) option[@"handler"] = [handler copy];
    if (order == UIDocumentMenuOrderFirst) [_options insertObject:option atIndex:0]; else [_options addObject:option];
}

@end

// MARK: Previews and Open In

@implementation UIDocumentInteractionController {
    NSArray<UIGestureRecognizer *> *_recognizers;
}

@synthesize URL = _URL;
@synthesize name = _name;

+ (UIDocumentInteractionController *)interactionControllerWithURL:(NSURL *)url {
    UIDocumentInteractionController *controller = [self new];
    controller.URL = url;
    return controller;
}

- (NSURL *)URL { @synchronized (self) { return _URL; } }

// QUIRK: setting the file sets the name from its last path component and leaves the type identifier as it was;
// observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (void)setURL:(NSURL *)URL {
    @synchronized (self) {
        _URL = URL;
        _name = [URL.lastPathComponent copy];
    }
}

- (NSString *)name { @synchronized (self) { return _name; } }
- (void)setName:(NSString *)name { @synchronized (self) { _name = [name copy]; } }

- (NSArray<UIImage *> *)icons { return @[]; }

// QUIRK: the recognizers are a tap that previews and a long press of half a second that shows the options;
// observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (NSArray<UIGestureRecognizer *> *)gestureRecognizers {
    if (!_recognizers) {
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(previewFromRecognizer:)];
        UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(optionsFromRecognizer:)];
        press.minimumPressDuration = 0.5;
        _recognizers = @[tap, press];
    }
    return _recognizers;
}

- (void)previewFromRecognizer:(UIGestureRecognizer *)recognizer { [self presentPreviewAnimated:YES]; }

- (void)optionsFromRecognizer:(UIGestureRecognizer *)recognizer {
    if (recognizer.state != UIGestureRecognizerStateBegan || !recognizer.view) return;
    [self presentOptionsMenuFromRect:recognizer.view.bounds inView:recognizer.view animated:YES];
}

// QUIRK: previewing answers no, and the options and open-in menus answer yes; observed on Mac Catalyst 27.0,
// pinned by testDocumentControllers.
- (BOOL)presentPreviewAnimated:(BOOL)animated { return NO; }

- (BOOL)presentOptionsMenuFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated {
    if ([_delegate respondsToSelector:@selector(documentInteractionControllerWillPresentOptionsMenu:)]) {
        [_delegate documentInteractionControllerWillPresentOptionsMenu:self];
    }
    return YES;
}

- (BOOL)presentOptionsMenuFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated {
    return [self presentOptionsMenuFromRect:CGRectZero inView:item.customView animated:animated];
}

- (BOOL)presentOpenInMenuFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated {
    if ([_delegate respondsToSelector:@selector(documentInteractionControllerWillPresentOpenInMenu:)]) {
        [_delegate documentInteractionControllerWillPresentOpenInMenu:self];
    }
    return YES;
}

- (BOOL)presentOpenInMenuFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated {
    return [self presentOpenInMenuFromRect:CGRectZero inView:item.customView animated:animated];
}

- (void)dismissPreviewAnimated:(BOOL)animated {}

- (void)dismissMenuAnimated:(BOOL)animated {}

@end

// MARK: Document view controllers

@implementation UIDocumentViewController {
    UIBarButtonItemGroup *_undoRedo;
}

- (instancetype)initWithDocument:(UIDocument *)document {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _document = document;
        _launchOptions = [UIDocumentViewControllerLaunchOptions new];
    }
    return self;
}

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) _launchOptions = [UIDocumentViewControllerLaunchOptions new];
    return self;
}

- (void)navigationItemDidUpdate {}

- (void)documentDidOpen {}

// QUIRK: opening calls back on the main queue, with no when there is no document or it fails to open; observed
// on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (void)openDocumentWithCompletionHandler:(void (^)(BOOL))completionHandler {
    UIDocument *document = _document;
    if (!document) {
        dispatch_async(dispatch_get_main_queue(), ^{ if (completionHandler) completionHandler(NO); });
        return;
    }
    if (!(document.documentState & UIDocumentStateClosed)) {
        dispatch_async(dispatch_get_main_queue(), ^{ if (completionHandler) completionHandler(YES); });
        return;
    }
    [document openWithCompletionHandler:^(BOOL success) {
        if (success) [self documentDidOpen];
        if (completionHandler) completionHandler(success);
    }];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (_document && (_document.documentState & UIDocumentStateClosed)) [self openDocumentWithCompletionHandler:nil];
}

// QUIRK: the group's identifier is "com.apple.undoredo" and it holds an undo and a redo button with the
// arrow.uturn.backward and arrow.uturn.forward symbols; observed on Mac Catalyst 27.0, pinned by
// testDocumentControllers.
- (UIBarButtonItemGroup *)undoRedoItemGroup {
    if (!_undoRedo) {
        UIBarButtonItem *undo = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"arrow.uturn.backward"] style:UIBarButtonItemStylePlain target:self action:@selector(undoDocumentChange:)];
        UIBarButtonItem *redo = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"arrow.uturn.forward"] style:UIBarButtonItemStylePlain target:self action:@selector(redoDocumentChange:)];
        _undoRedo = [UIBarButtonItemGroup optionalGroupWithCustomizationIdentifier:@"com.apple.undoredo" inDefaultCustomization:YES representativeItem:nil items:@[undo, redo]];
    }
    return _undoRedo;
}

- (void)undoDocumentChange:(id)sender { [_document.undoManager undo]; }

- (void)redoDocumentChange:(id)sender { [_document.undoManager redo]; }

@end

@implementation UIDocumentViewControllerLaunchOptions

// QUIRK: the launch screen's browser allows no types and creates no documents until set up, and its title is
// empty; observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
- (instancetype)init {
    self = [super init];
    if (self) {
        _browserViewController = [[UIDocumentBrowserViewController alloc] initForOpeningContentTypes:@[]];
        _browserViewController.allowsDocumentCreation = NO;
        _background = [UIBackgroundConfiguration clearConfiguration];
    }
    return self;
}

// QUIRK: the action is titled "Create Document" and named "com.apple.documents.action.create.document." and the
// purpose; observed on Mac Catalyst 27.0, pinned by testDocumentControllers.
+ (UIAction *)createDocumentActionWithIntent:(UIDocumentCreationIntent)intent {
    NSString *identifier = [@"com.apple.documents.action.create.document." stringByAppendingString:intent ?: UIDocumentCreationIntentDefault];
    return [UIAction actionWithTitle:@"Create Document" image:nil identifier:identifier handler:^(__kindof UIAction *action) {}];
}

@end

static const char *const UIKitLinkPresentationPath = "/System/Library/Frameworks/LinkPresentation.framework/LinkPresentation";

@implementation UIDocumentProperties {
    // The file whose metadata is made when it is first asked for.
    NSURL *_pendingURL;
}

@synthesize metadata = _metadata;

// Link Presentation is loaded only when the metadata is first read, because loading it brings the system's
// own UIKit into the process.
- (instancetype)initWithURL:(NSURL *)url {
    self = [super init];
    if (self) _pendingURL = [url copy];
    return self;
}

- (NSURL *)_compatPendingURL { return _pendingURL; }

// QUIRK: properties made from a file have metadata whose original URL is the file; observed on Mac Catalyst
// 27.0, pinned by testDocumentControllers.
- (LPLinkMetadata *)metadata {
    if (!_metadata && _pendingURL) {
        id metadata = [UIKitLoadedClass(UIKitLinkPresentationPath, @"LPLinkMetadata") new];
        [metadata setValue:_pendingURL forKey:@"originalURL"];
        [metadata setValue:_pendingURL forKey:@"URL"];
        _metadata = metadata;
        _pendingURL = nil;
    }
    return _metadata;
}

- (instancetype)initWithMetadata:(LPLinkMetadata *)metadata {
    self = [super init];
    if (self) _metadata = [(id)metadata copy];
    return self;
}

- (void)setMetadata:(LPLinkMetadata *)metadata {
    _pendingURL = nil;
    _metadata = [(id)metadata copy];
}

@end
