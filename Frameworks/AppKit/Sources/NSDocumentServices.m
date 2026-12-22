#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

/// Sends a document callback of the form document:didSomething:contextInfo:.
static void SendDocumentCallback(id _Nullable delegate, SEL _Nullable selector, id document, BOOL flag, void *_Nullable contextInfo) {
    if (delegate == nil || selector == NULL || ![delegate respondsToSelector:selector]) return;
    void (*send)(id, SEL, id, BOOL, void *) = (void (*)(id, SEL, id, BOOL, void *))[delegate methodForSelector:selector];
    send(delegate, selector, document, flag, contextInfo);
}

/// Sends an error presentation callback of the form didPresentErrorWithRecovery:contextInfo:.
static void SendRecoveryCallback(id _Nullable delegate, SEL _Nullable selector, BOOL recovered, void *_Nullable contextInfo) {
    if (delegate == nil || selector == NULL || ![delegate respondsToSelector:selector]) return;
    void (*send)(id, SEL, BOOL, void *) = (void (*)(id, SEL, BOOL, void *))[delegate methodForSelector:selector];
    send(delegate, selector, recovered, contextInfo);
}

// MARK: Activities and file access

/// One document's queue of activities and of file accesses: each runs when
/// the one before it has called its completion handler.
@interface AppKitDocumentSerializer : NSObject
@property (nonatomic) BOOL activityRunning;
@property (nonatomic) BOOL fileAccessRunning;
@property (nonatomic, readonly) NSMutableArray *activities;
@property (nonatomic, readonly) NSMutableArray *fileAccesses;
@property (nonatomic, readonly) NSOperationQueue *presenterQueue;
@property (nonatomic, nullable) NSUserActivity *userActivity;
@property (nonatomic) BOOL userActivityMade;
@property (nonatomic, copy, nullable) NSArray *previewItems;
@end

@implementation AppKitDocumentSerializer
- (instancetype)init {
    if ((self = [super init])) {
        _activities = [NSMutableArray array];
        _fileAccesses = [NSMutableArray array];
        _presenterQueue = [[NSOperationQueue alloc] init];
        _presenterQueue.maxConcurrentOperationCount = 1;
        _presenterQueue.name = @"NSDocument File Presenting";
    }
    return self;
}
@end

static char SerializerKey;

static AppKitDocumentSerializer *Serializer(NSDocument *document) {
    @synchronized (document) {
        AppKitDocumentSerializer *serializer = objc_getAssociatedObject(document, &SerializerKey);
        if (serializer == nil) {
            serializer = [AppKitDocumentSerializer new];
            objc_setAssociatedObject(document, &SerializerKey, serializer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        return serializer;
    }
}

/// Starts the next waiting activity, on a later turn of the main run loop.
static void StartNextActivity(AppKitDocumentSerializer *serializer) {
    if (serializer.activityRunning || serializer.activities.count == 0) return;
    void (^next)(void (^)(void)) = serializer.activities.firstObject;
    [serializer.activities removeObjectAtIndex:0];
    serializer.activityRunning = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        next(^{
            serializer.activityRunning = NO;
            StartNextActivity(serializer);
        });
    });
}

/// Runs the next waiting file access now.
static void StartNextFileAccess(AppKitDocumentSerializer *serializer) {
    if (serializer.fileAccessRunning || serializer.fileAccesses.count == 0) return;
    void (^next)(void (^)(void)) = serializer.fileAccesses.firstObject;
    [serializer.fileAccesses removeObjectAtIndex:0];
    serializer.fileAccessRunning = YES;
    next(^{
        serializer.fileAccessRunning = NO;
        StartNextFileAccess(serializer);
    });
}

/// Spins the main run loop until the condition holds.
static void WaitUntil(BOOL (^condition)(void)) {
    while (!condition()) {
        [[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
    }
}

@implementation NSDocument (NSDocumentServices)

// QUIRK: an activity that does not wait starts on a later turn of the main
// run loop, even when none is running; continuing an activity and starting
// file access run their blocks at once (macOS 27.0.1). Pinned by
// DocumentServicesTests.
- (void)performActivityWithSynchronousWaiting:(BOOL)waitSynchronously usingBlock:(void (^)(void (^activityCompletionHandler)(void)))block {
    AppKitDocumentSerializer *serializer = Serializer(self);
    if (waitSynchronously) {
        WaitUntil(^BOOL { return !serializer.activityRunning && serializer.activities.count == 0; });
        serializer.activityRunning = YES;
        block(^{
            serializer.activityRunning = NO;
            StartNextActivity(serializer);
        });
        return;
    }
    [serializer.activities addObject:[block copy]];
    StartNextActivity(serializer);
}

- (void)continueActivityUsingBlock:(void (NS_NOESCAPE ^)(void))block {
    block();
}

- (void)continueAsynchronousWorkOnMainThreadUsingBlock:(void (^)(void))block {
    dispatch_async(dispatch_get_main_queue(), block);
}

- (void)performSynchronousFileAccessUsingBlock:(void (NS_NOESCAPE ^)(void))block {
    AppKitDocumentSerializer *serializer = Serializer(self);
    WaitUntil(^BOOL { return !serializer.fileAccessRunning; });
    serializer.fileAccessRunning = YES;
    block();
    serializer.fileAccessRunning = NO;
    StartNextFileAccess(serializer);
}

- (void)performAsynchronousFileAccessUsingBlock:(void (^)(void (^fileAccessCompletionHandler)(void)))block {
    AppKitDocumentSerializer *serializer = Serializer(self);
    [serializer.fileAccesses addObject:[block copy]];
    StartNextFileAccess(serializer);
}

- (void)unblockUserInteraction {
}

- (BOOL)autosavingIsImplicitlyCancellable {
    return NO;
}

// QUIRK: yes even for a class with no writable types (macOS 27.0.1).
// Pinned by DocumentServicesTests.
- (BOOL)savePanelShowsFileFormatsControl {
    return YES;
}

// MARK: Versions

- (void)browseDocumentVersions:(nullable id)sender {
}

- (BOOL)isBrowsingVersions {
    return NO;
}

- (void)stopBrowsingVersionsWithCompletionHandler:(void (^ _Nullable)(void))completionHandler {
    if (completionHandler != nil) completionHandler();
}

// MARK: Duplicating

- (void)duplicateDocument:(nullable id)sender {
    [self duplicateDocumentWithDelegate:nil didDuplicateSelector:NULL contextInfo:NULL];
}

- (void)duplicateDocumentWithDelegate:(nullable id)delegate didDuplicateSelector:(nullable SEL)didDuplicateSelector contextInfo:(nullable void *)contextInfo {
    NSError *error = nil;
    NSDocument *duplicate = [self duplicateAndReturnError:&error];
    if (duplicate == nil && error != nil) [self presentError:error];
    SendDocumentCallback(delegate, didDuplicateSelector, self, duplicate != nil, contextInfo);
}

- (nullable __kindof NSDocument *)duplicateAndReturnError:(NSError **)outError {
    NSString *type = self.fileType ?: self.autosavingFileType;
    if (type == nil) {
        if (outError) *outError = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileWriteUnknownError userInfo:nil];
        return nil;
    }
    NSURL *folder = [[NSFileManager defaultManager] URLForDirectory:NSItemReplacementDirectory inDomain:NSUserDomainMask
                                                  appropriateForURL:[NSURL fileURLWithPath:NSTemporaryDirectory()] create:YES error:outError];
    if (folder == nil) return nil;
    NSString *extension = [self fileNameExtensionForType:type saveOperation:NSSaveToOperation];
    NSString *name = self.displayName ?: @"Untitled";
    if (extension.length > 0 && ![name.pathExtension isEqualToString:extension]) name = [name stringByAppendingPathExtension:extension];
    NSURL *copyURL = [folder URLByAppendingPathComponent:name];
    if (![self writeSafelyToURL:copyURL ofType:type forSaveOperation:NSSaveToOperation error:outError]) return nil;
    NSDocument *duplicate = [[NSDocumentController sharedDocumentController] duplicateDocumentWithContentsOfURL:copyURL copying:YES displayName:nil error:outError];
    [[NSFileManager defaultManager] removeItemAtURL:folder error:NULL];
    return duplicate;
}

// MARK: Moving and renaming

- (void)renameDocument:(nullable id)sender {
}

- (void)moveDocumentToUbiquityContainer:(nullable id)sender {
}

- (void)moveDocument:(nullable id)sender {
    [self moveDocumentWithCompletionHandler:nil];
}

- (void)moveDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didMove))completionHandler {
    if (completionHandler != nil) completionHandler(NO);
}

// QUIRK: a failed move reports the file manager's error and leaves the URL
// as it was (macOS 27.0.1, a missing file). Pinned by DocumentServicesTests.
- (void)moveToURL:(NSURL *)url completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler {
    NSURL *from = self.fileURL;
    NSError *error = nil;
    if (from == nil) {
        error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileNoSuchFileError userInfo:nil];
    } else if ([[NSFileManager defaultManager] moveItemAtURL:from toURL:url error:&error]) {
        self.fileURL = url;
        error = nil;
    }
    if (completionHandler != nil) completionHandler(error);
}

// MARK: Locking

- (void)lockDocument:(nullable id)sender {
    [self lockDocumentWithCompletionHandler:nil];
}

- (void)unlockDocument:(nullable id)sender {
    [self unlockDocumentWithCompletionHandler:nil];
}

- (void)lockDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didLock))completionHandler {
    [self lockWithCompletionHandler:^(NSError *error) {
        if (error != nil) [self presentError:error];
        if (completionHandler != nil) completionHandler(error == nil);
    }];
}

/// Sets or clears the file's immutable mark.
static NSError *_Nullable SetImmutable(NSURL *_Nullable url, BOOL immutable) {
    if (url == nil) return nil;
    NSError *error = nil;
    [[NSFileManager defaultManager] setAttributes:@{NSFileImmutable: @(immutable)} ofItemAtPath:url.path error:&error];
    return error;
}

- (void)lockWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler {
    NSError *error = SetImmutable(self.fileURL, YES);
    if (completionHandler != nil) completionHandler(error);
}

- (void)unlockDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didUnlock))completionHandler {
    [self unlockWithCompletionHandler:^(NSError *error) {
        if (error != nil) [self presentError:error];
        if (completionHandler != nil) completionHandler(error == nil);
    }];
}

- (void)unlockWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler {
    NSError *error = SetImmutable(self.fileURL, NO);
    if (completionHandler != nil) completionHandler(error);
}

// MARK: Page layout and printing

- (void)runModalPageLayoutWithPrintInfo:(NSPrintInfo *)printInfo delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo {
    NSPageLayout *pageLayout = [NSPageLayout pageLayout];
    [self preparePageLayout:pageLayout];
    SendDocumentCallback(delegate, didRunSelector, self, NO, contextInfo);
}

- (BOOL)preparePageLayout:(NSPageLayout *)pageLayout {
    return YES;
}

- (void)printDocumentWithSettings:(NSDictionary<NSPrintInfoAttributeKey, id> *)printSettings showPrintPanel:(BOOL)showPrintPanel delegate:(nullable id)delegate didPrintSelector:(nullable SEL)didPrintSelector contextInfo:(nullable void *)contextInfo {
    NSError *error = nil;
    BOOL toFile = [printSettings[NSPrintJobDisposition] isEqual:NSPrintSaveJob] && printSettings[NSPrintJobSavingURL] == nil && printSettings[NSPrintSavePath] == nil;
    NSPrintOperation *operation = toFile ? self.PDFPrintOperation : [self printOperationWithSettings:printSettings error:&error];
    if (operation == nil) {
        if (error != nil) [self presentError:error];
        SendDocumentCallback(delegate, didPrintSelector, self, NO, contextInfo);
        return;
    }
    operation.showsPrintPanel = showPrintPanel;
    [self runModalPrintOperation:operation delegate:delegate didRunSelector:didPrintSelector contextInfo:contextInfo];
}

// QUIRK: the default raises NSInternalInconsistencyException, saying it is a
// subclass's job (macOS 27.0.1). Pinned by DocumentServicesTests.
- (nullable NSPrintOperation *)printOperationWithSettings:(NSDictionary<NSPrintInfoAttributeKey, id> *)printSettings error:(NSError **)outError {
    [NSException raise:NSInternalInconsistencyException format:@"%@ is a subclass responsibility but has not been overridden.", NSStringFromSelector(_cmd)];
    return nil;
}

- (void)runModalPrintOperation:(NSPrintOperation *)printOperation delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo {
    BOOL success = [printOperation runOperation];
    SendDocumentCallback(delegate, didRunSelector, self, success, contextInfo);
}

- (void)saveDocumentToPDF:(nullable id)sender {
    [self printDocumentWithSettings:@{NSPrintJobDisposition: NSPrintSaveJob} showPrintPanel:NO delegate:nil didPrintSelector:NULL contextInfo:NULL];
}

// QUIRK: each call asks for a new operation with only the save disposition
// in the settings (macOS 27.0.1). Pinned by DocumentServicesTests.
- (NSPrintOperation *)PDFPrintOperation {
    return [self printOperationWithSettings:@{NSPrintJobDisposition: NSPrintSaveJob} error:NULL];
}

// MARK: Sharing

- (BOOL)allowsDocumentSharing {
    return NO;
}

- (void)shareDocumentWithSharingService:(NSSharingService *)sharingService completionHandler:(void (^ _Nullable)(BOOL success))completionHandler {
    if (completionHandler != nil) completionHandler(NO);
}

- (void)prepareSharingServicePicker:(NSSharingServicePicker *)sharingServicePicker {
}

- (nullable NSArray<id<NSPreviewRepresentableActivityItem>> *)previewRepresentableActivityItems {
    return Serializer(self).previewItems;
}

- (void)setPreviewRepresentableActivityItems:(nullable NSArray<id<NSPreviewRepresentableActivityItem>> *)items {
    Serializer(self).previewItems = items;
}

// MARK: Errors

- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo {
    NSError *presented = [self willPresentError:error];
    [[NSDocumentController sharedDocumentController] presentError:presented modalForWindow:window delegate:delegate didPresentSelector:didPresentSelector contextInfo:contextInfo];
}

// MARK: Presenting the file

- (NSSet<NSURLResourceKey> *)observedPresentedItemUbiquityAttributes {
    return [NSSet setWithObjects:NSURLUbiquitousItemIsSharedKey, NSURLUbiquitousSharedItemCurrentUserRoleKey, NSURLUbiquitousSharedItemCurrentUserPermissionsKey,
                                 NSURLUbiquitousSharedItemOwnerNameComponentsKey, NSURLUbiquitousItemUploadingErrorKey, nil];
}

- (NSOperationQueue *)presentedItemOperationQueue {
    return Serializer(self).presenterQueue;
}

- (void)relinquishPresentedItemToReader:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^ _Nullable reacquirer)(void)))reader {
    reader(nil);
}

- (void)relinquishPresentedItemToWriter:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^ _Nullable reacquirer)(void)))writer {
    [self performAsynchronousFileAccessUsingBlock:^(void (^done)(void)) {
        writer(^{ done(); });
    }];
}

- (void)savePresentedItemChangesWithCompletionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler {
    if ([[self class] autosavesInPlace] && self.hasUnautosavedChanges) {
        [self autosaveWithImplicitCancellability:NO completionHandler:completionHandler];
    } else {
        completionHandler(nil);
    }
}

- (void)accommodatePresentedItemDeletionWithCompletionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler {
    completionHandler(nil);
}

// QUIRK: the new URL is taken on a later turn of the main run loop, not at
// once (macOS 27.0.1). Pinned by DocumentServicesTests.
- (void)presentedItemDidMoveToURL:(NSURL *)newURL {
    NSURL *moved = [newURL copy];
    dispatch_async(dispatch_get_main_queue(), ^{
        self.fileURL = moved;
    });
}

- (void)presentedItemDidChange {
}

- (void)presentedItemDidChangeUbiquityAttributes:(NSSet<NSURLResourceKey> *)attributes {
}

- (void)presentedItemDidGainVersion:(NSFileVersion *)version {
}

- (void)presentedItemDidLoseVersion:(NSFileVersion *)version {
}

- (void)presentedItemDidResolveConflictVersion:(NSFileVersion *)version {
}

// MARK: Handoff

// QUIRK: every document has an activity of type com.apple.appkit.document,
// even with no ubiquitous activity type declared (macOS 27.0.1). Pinned by
// DocumentServicesTests.
- (nullable NSUserActivity *)userActivity {
    AppKitDocumentSerializer *serializer = Serializer(self);
    if (!serializer.userActivityMade) {
        serializer.userActivityMade = YES;
        serializer.userActivity = [[NSUserActivity alloc] initWithActivityType:@"com.apple.appkit.document"];
    }
    return serializer.userActivity;
}

- (void)setUserActivity:(nullable NSUserActivity *)userActivity {
    AppKitDocumentSerializer *serializer = Serializer(self);
    serializer.userActivityMade = YES;
    serializer.userActivity = userActivity;
}

- (void)updateUserActivityState:(NSUserActivity *)activity {
    if (self.fileURL != nil) [activity addUserInfoEntriesFromDictionary:@{NSUserActivityDocumentURLKey: self.fileURL}];
}

- (void)restoreUserActivityState:(NSUserActivity *)userActivity {
}

// MARK: Scripting

- (NSString *)lastComponentOfFileName {
    return self.fileURL.lastPathComponent ?: self.displayName;
}

// QUIRK: an untitled document is given a file of that name in the home
// folder (macOS 27.0.1). Pinned by DocumentServicesTests.
- (void)setLastComponentOfFileName:(NSString *)lastComponentOfFileName {
    NSURL *folder = self.fileURL.URLByDeletingLastPathComponent ?: [NSURL fileURLWithPath:NSHomeDirectory() isDirectory:YES];
    self.fileURL = [folder URLByAppendingPathComponent:lastComponentOfFileName];
}

- (nullable id)handleSaveScriptCommand:(NSScriptCommand *)command {
    NSDictionary *arguments = command.evaluatedArguments;
    NSURL *url = arguments[@"File"];
    NSString *type = arguments[@"FileType"] ?: self.fileType;
    if (url == nil) {
        [self saveDocument:nil];
        return nil;
    }
    __block BOOL finished = NO;
    [self saveToURL:url ofType:type forSaveOperation:NSSaveAsOperation completionHandler:^(NSError *error) {
        if (error != nil) {
            command.scriptErrorNumber = (int)error.code;
            command.scriptErrorString = error.localizedDescription;
        }
        finished = YES;
    }];
    WaitUntil(^BOOL { return finished; });
    return nil;
}

- (nullable id)handleCloseScriptCommand:(NSCloseCommand *)command {
    NSSaveOptions options = command.saveOptions;
    if (options == NSSaveOptionsYes && self.isDocumentEdited) [self saveDocument:nil];
    if (options == NSSaveOptionsAsk && self.isDocumentEdited) {
        [self canCloseDocumentWithDelegate:self shouldCloseSelector:@selector(_appKitScriptDocument:shouldClose:contextInfo:) contextInfo:NULL];
        return nil;
    }
    [self close];
    return nil;
}

/// Closes the document when the question asked by a close command says to.
- (void)_appKitScriptDocument:(NSDocument *)document shouldClose:(BOOL)shouldClose contextInfo:(nullable void *)contextInfo {
    if (shouldClose) [document close];
}

- (nullable id)handlePrintScriptCommand:(NSScriptCommand *)command {
    NSDictionary *arguments = command.evaluatedArguments;
    NSDictionary *settings = arguments[@"PrintSettings"] ?: @{};
    BOOL showPanel = [arguments[@"ShowPrintDialog"] boolValue];
    [self printDocumentWithSettings:settings showPrintPanel:showPanel delegate:nil didPrintSelector:NULL contextInfo:NULL];
    return nil;
}

// QUIRK: the document is named among the application's ordered documents by
// its display name (macOS 27.0.1). Pinned by DocumentServicesTests.
- (NSScriptObjectSpecifier *)objectSpecifier {
    NSScriptClassDescription *application = [NSScriptClassDescription classDescriptionForClass:[NSApplication class]];
    return [[NSNameSpecifier alloc] initWithContainerClassDescription:application containerSpecifier:nil key:@"orderedDocuments" name:self.displayName];
}

// MARK: Restoring windows

// QUIRK: a document with no windows makes them first, and when none has the
// identifier the first window is given (macOS 27.0.1). Pinned by
// DocumentServicesTests.
- (void)restoreDocumentWindowWithIdentifier:(NSUserInterfaceItemIdentifier)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow * _Nullable, NSError * _Nullable))completionHandler {
    if (self.windowControllers.count == 0) [self makeWindowControllers];
    NSWindow *found = nil;
    for (NSWindowController *controller in self.windowControllers) {
        if ([controller.window.identifier isEqualToString:identifier]) {
            found = controller.window;
            break;
        }
    }
    if (found == nil) found = self.windowControllers.firstObject.window;
    completionHandler(found, found == nil ? [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadUnknownError userInfo:nil] : nil);
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
    for (NSString *keyPath in [[self class] restorableStateKeyPaths]) [coder encodeObject:[self valueForKeyPath:keyPath] forKey:keyPath];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder backgroundQueue:(NSOperationQueue *)queue {
    [self encodeRestorableStateWithCoder:coder];
}

- (void)restoreStateWithCoder:(NSCoder *)coder {
    for (NSString *keyPath in [[self class] restorableStateKeyPaths]) {
        if (![coder containsValueForKey:keyPath]) continue;
        NSArray<Class> *classes = [[self class] allowedClassesForRestorableStateKeyPath:keyPath];
        id value = classes.count > 0 ? [coder decodeObjectOfClasses:[NSSet setWithArray:classes] forKey:keyPath] : [coder decodeObjectForKey:keyPath];
        [self setValue:value forKeyPath:keyPath];
    }
}

- (void)invalidateRestorableState {
    for (NSWindowController *controller in self.windowControllers) [controller.window invalidateRestorableState];
}

+ (NSArray<NSString *> *)restorableStateKeyPaths {
    return @[];
}

+ (NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(NSString *)keyPath {
    return @[];
}

@end

// MARK: Document controllers

@implementation NSDocumentController (NSDocumentControllerServices)

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
// QUIRK: decoding gives the shared controller (macOS 27.0.1). Pinned by
// DocumentServicesTests.
- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    return (id)[NSDocumentController sharedDocumentController];
}
#pragma clang diagnostic pop

- (void)encodeWithCoder:(NSCoder *)coder {
}

- (BOOL)allowsAutomaticShareMenu {
    return NO;
}

// QUIRK: a "Share" item whose action is submenuAction:, over an empty
// "Share" menu (macOS 27.0.1). Pinned by DocumentServicesTests.
- (NSMenuItem *)standardShareMenuItem {
    NSString *title = @"Share";
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title action:@selector(submenuAction:) keyEquivalent:@""];
    item.submenu = [[NSMenu alloc] initWithTitle:title];
    return item;
}

- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo {
    NSError *presented = [self willPresentError:error];
    BOOL recovered = [self presentError:presented];
    SendRecoveryCallback(delegate, didPresentSelector, recovered, contextInfo);
}

+ (void)restoreWindowWithIdentifier:(NSUserInterfaceItemIdentifier)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow * _Nullable, NSError * _Nullable))completionHandler {
    completionHandler(nil, [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadUnknownError userInfo:nil]);
}

@end

NS_ASSUME_NONNULL_END
#endif
