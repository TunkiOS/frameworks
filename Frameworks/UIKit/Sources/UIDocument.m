#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

// A document reads and writes its file on the main queue, as the system's does, handing the contents to and
// from the subclass. Changes are counted by the app's calls and by the undo manager's groups, undos and redos.

@implementation UIDocument {
    NSURL *_url;
    NSString *_name;
    UIDocumentState _state;
    NSInteger _changes;
    NSInteger _editingDisabled;
    NSUndoManager *_undo;
    NSOperationQueue *_queue;
    NSProgress *_progress;
    NSDate *_modified;
    NSUserActivity *_activity;
}

// QUIRK: a document that is not a file URL, nil included, raises NSInvalidArgumentException; observed on Mac
// Catalyst 27.0, pinned by testDocument.
- (instancetype)initWithFileURL:(NSURL *)url {
    if (!url.isFileURL) {
        [NSException raise:NSInvalidArgumentException format:@"must pass a valid file URL to -[UIDocument initWithFileURL:]"];
    }
    self = [super init];
    if (!self) return nil;
    _url = [url copy];
    _state = UIDocumentStateClosed;
    _queue = [[NSOperationQueue alloc] init];
    _queue.maxConcurrentOperationCount = 1;
    return self;
}

// QUIRK: a document is made for a file, so making one with nothing raises NSInternalInconsistencyException;
// observed on Mac Catalyst 27.0, pinned by runClassCreationTests.
- (instancetype)init {
    [NSException raise:NSInternalInconsistencyException format:@"%@ needs a file: make it with initWithFileURL:.", self.class];
    return nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (NSURL *)fileURL { return _url; }

// QUIRK: the name is nil until the document is opened or saved; observed on Mac Catalyst 27.0, pinned by
// testDocument.
- (NSString *)localizedName { return _name; }

- (NSString *)fileType {
    NSString *extension = _url.pathExtension;
    if (extension.length == 0) return nil;
    return [UTType typeWithFilenameExtension:extension].identifier;
}

- (NSString *)savingFileType { return self.fileType; }

- (NSString *)fileNameExtensionForType:(NSString *)typeName saveOperation:(UIDocumentSaveOperation)saveOperation {
    NSString *extension = typeName ? [UTType typeWithIdentifier:typeName].preferredFilenameExtension : nil;
    return extension ?: _url.pathExtension;
}

- (NSDate *)fileModificationDate { @synchronized (self) { return _modified; } }
- (void)setFileModificationDate:(NSDate *)date { @synchronized (self) { _modified = [date copy]; } }
- (UIDocumentState)documentState { return _state; }
- (NSProgress *)progress { return _progress; }

- (void)setState:(UIDocumentState)state {
    if (state == _state) return;
    _state = state;
    [[NSNotificationCenter defaultCenter] postNotificationName:UIDocumentStateChangedNotification object:self];
}

// Shows or hides the progress of the file's reading or writing, in the state too.
- (void)setShowsProgress:(BOOL)shows {
    _progress = shows ? [NSProgress discreteProgressWithTotalUnitCount:1] : nil;
    [self setState:shows ? _state | UIDocumentStateProgressAvailable : _state & ~UIDocumentStateProgressAvailable];
}

// MARK: Opening and closing

// Reads from a file in the document's queue, then goes on in the main queue.
- (void)read:(NSURL *)url then:(void (^)(BOOL read, NSError *error))finish {
    [_queue addOperationWithBlock:^{
        NSError *error = nil;
        BOOL read = [self readFromURL:url error:&error];
        dispatch_async(dispatch_get_main_queue(), ^{ finish(read, error); });
    }];
}

// QUIRK: a file is read and written in the document's own queue, its contents are made before the call to save returns and loaded in
// the main queue, and the state shows a progress meanwhile. A document that reverts shows disabled editing until it has. Observed on
// Mac Catalyst 27.0, pinned by testDocumentFileAccess.
// QUIRK: a document whose file cannot be read stays closed and shows a saving error, which a later save does
// not clear; observed on Mac Catalyst 27.0, pinned by testDocument.
- (void)openWithCompletionHandler:(void (^)(BOOL))completionHandler {
    [self read:_url then:^(BOOL read, NSError *error) {
        if (read) {
            self->_name = self->_url.URLByDeletingPathExtension.lastPathComponent;
            self->_changes = 0;
            [self readModificationDate];
            [self setState:self->_state & ~(UIDocumentStateClosed | UIDocumentStateSavingError)];
        } else {
            [self setState:self->_state | UIDocumentStateSavingError];
            if (error) [self handleError:error userInteractionPermitted:YES];
        }
        if (completionHandler) completionHandler(read);
    }];
}

- (void)closeWithCompletionHandler:(void (^)(BOOL))completionHandler {
    [self autosaveWithCompletionHandler:^(BOOL saved) {
        [self setState:self->_state | UIDocumentStateClosed];
        if (completionHandler) completionHandler(saved);
    }];
}

- (void)revertToContentsOfURL:(NSURL *)url completionHandler:(void (^)(BOOL))completionHandler {
    [self setState:_state | UIDocumentStateEditingDisabled];
    [self read:url then:^(BOOL read, NSError *error) {
        if (read) {
            self->_url = [url copy];
            [self updateChangeCount:UIDocumentChangeCleared];
            [self.undoManager removeAllActions];
            [self readModificationDate];
        } else if (error) {
            [self handleError:error userInteractionPermitted:YES];
        }
        [self setState:self->_state & ~UIDocumentStateEditingDisabled];
        if (completionHandler) completionHandler(read);
    }];
}

- (void)readModificationDate {
    NSDate *date = nil;
    [_url getResourceValue:&date forKey:NSURLContentModificationDateKey error:nil];
    self.fileModificationDate = date;
}

// MARK: Reading and writing

- (BOOL)loadFromContents:(id)contents ofType:(NSString *)typeName error:(NSError **)outError {
    [NSException raise:NSInternalInconsistencyException format:@"loadFromContents:ofType:error: is a subclass responsibility but has not been overridden."];
    return NO;
}

- (id)contentsForType:(NSString *)typeName error:(NSError **)outError {
    return nil;
}

// A directory is read as a file wrapper, anything else as data.
- (BOOL)readFromURL:(NSURL *)url error:(NSError **)outError {
    NSNumber *directory = nil;
    [url getResourceValue:&directory forKey:NSURLIsDirectoryKey error:nil];
    id contents;
    if (directory.boolValue) {
        contents = [[NSFileWrapper alloc] initWithURL:url options:0 error:outError];
    } else {
        contents = [NSData dataWithContentsOfURL:url options:0 error:outError];
    }
    if (!contents) return NO;
    if (NSThread.isMainThread) return [self loadFromContents:contents ofType:self.fileType error:outError];
    __block BOOL loaded = NO;
    __block NSError *error = nil;
    dispatch_sync(dispatch_get_main_queue(), ^{
        NSError *failure = nil;
        [self setShowsProgress:YES];
        loaded = [self loadFromContents:contents ofType:self.fileType error:&failure];
        error = failure;
        [self setShowsProgress:NO];
    });
    if (outError) *outError = error;
    return loaded;
}

- (void)saveToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation completionHandler:(void (^)(BOOL))completionHandler {
    id token = [self changeCountTokenForSaveOperation:saveOperation];
    NSError *failure = nil;
    id contents = [self contentsForType:self.savingFileType ?: @"public.data" error:&failure];
    NSDictionary *attributes = contents ? [self fileAttributesToWriteToURL:url forSaveOperation:saveOperation error:&failure] : nil;
    void (^finish)(BOOL, NSError *) = ^(BOOL saved, NSError *error) {
        if (saved) {
            self->_url = [url copy];
            self->_name = url.URLByDeletingPathExtension.lastPathComponent;
            [self updateChangeCountWithToken:token forSaveOperation:saveOperation];
            [self readModificationDate];
            [self setState:self->_state & ~UIDocumentStateClosed];
        } else {
            [self setState:self->_state | UIDocumentStateSavingError];
            if (error) [self handleError:error userInteractionPermitted:YES];
        }
        if (completionHandler) completionHandler(saved);
    };
    if (!contents) {
        dispatch_async(dispatch_get_main_queue(), ^{ finish(NO, failure); });
        return;
    }
    [_queue addOperationWithBlock:^{
        dispatch_sync(dispatch_get_main_queue(), ^{ [self setShowsProgress:YES]; });
        NSError *error = nil;
        BOOL saved = [self writeContents:contents andAttributes:attributes safelyToURL:url forSaveOperation:saveOperation error:&error];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self setShowsProgress:NO];
            finish(saved, error);
        });
    }];
}

- (void)autosaveWithCompletionHandler:(void (^)(BOOL))completionHandler {
    if (!self.hasUnsavedChanges || (_state & UIDocumentStateClosed)) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completionHandler) completionHandler(YES);
        });
        return;
    }
    [self saveToURL:_url forSaveOperation:UIDocumentSaveForOverwriting completionHandler:completionHandler];
}

- (BOOL)writeContents:(id)contents andAttributes:(NSDictionary *)additionalFileAttributes safelyToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation error:(NSError **)outError {
    NSURL *original = saveOperation == UIDocumentSaveForOverwriting ? _url : nil;
    if (![self writeContents:contents toURL:url forSaveOperation:saveOperation originalContentsURL:original error:outError]) return NO;
    if (additionalFileAttributes.count) {
        return [[NSFileManager defaultManager] setAttributes:additionalFileAttributes ofItemAtPath:url.path error:outError];
    }
    return YES;
}

- (BOOL)writeContents:(id)contents toURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation originalContentsURL:(NSURL *)originalContentsURL error:(NSError **)outError {
    if ([contents isKindOfClass:[NSFileWrapper class]]) {
        return [(NSFileWrapper *)contents writeToURL:url options:NSFileWrapperWritingAtomic originalContentsURL:originalContentsURL error:outError];
    }
    if ([contents isKindOfClass:[NSData class]]) {
        return [(NSData *)contents writeToURL:url options:NSDataWritingAtomic error:outError];
    }
    if (outError) *outError = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileWriteUnknownError userInfo:nil];
    return NO;
}

- (NSDictionary *)fileAttributesToWriteToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation error:(NSError **)outError {
    return @{};
}

// MARK: Editing and changes

// QUIRK: disabling editing does not show in the document's state; observed on Mac Catalyst 27.0, pinned by
// testDocument.
- (void)disableEditing { _editingDisabled++; }
- (void)enableEditing { if (_editingDisabled > 0) _editingDisabled--; }

- (NSUndoManager *)undoManager {
    if (!_undo) self.undoManager = nil;
    return _undo;
}

- (void)setUndoManager:(NSUndoManager *)undoManager {
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    if (_undo) {
        [center removeObserver:self name:nil object:_undo];
    }
    _undo = undoManager ?: [[NSUndoManager alloc] init];
    [center addObserver:self selector:@selector(undoGroupClosed:) name:NSUndoManagerDidCloseUndoGroupNotification object:_undo];
    [center addObserver:self selector:@selector(undoneChange:) name:NSUndoManagerDidUndoChangeNotification object:_undo];
    [center addObserver:self selector:@selector(redoneChange:) name:NSUndoManagerDidRedoChangeNotification object:_undo];
}

- (void)undoGroupClosed:(NSNotification *)notification {
    if (!_undo.isUndoing && !_undo.isRedoing) [self updateChangeCount:UIDocumentChangeDone];
}
- (void)undoneChange:(NSNotification *)notification { [self updateChangeCount:UIDocumentChangeUndone]; }
- (void)redoneChange:(NSNotification *)notification { [self updateChangeCount:UIDocumentChangeRedone]; }

- (BOOL)hasUnsavedChanges { return _changes != 0; }

- (void)updateChangeCount:(UIDocumentChangeKind)change {
    switch (change) {
    case UIDocumentChangeDone:
    case UIDocumentChangeRedone: _changes++; break;
    case UIDocumentChangeUndone: _changes--; break;
    case UIDocumentChangeCleared: _changes = 0; break;
    }
}

- (id)changeCountTokenForSaveOperation:(UIDocumentSaveOperation)saveOperation {
    return @(_changes);
}

- (void)updateChangeCountWithToken:(id)changeCountToken forSaveOperation:(UIDocumentSaveOperation)saveOperation {
    if ([changeCountToken isEqual:@(_changes)]) _changes = 0;
}

// MARK: Access and errors

- (void)performAsynchronousFileAccessUsingBlock:(void (^)(void))block {
    [_queue addOperationWithBlock:block];
}

- (void)handleError:(NSError *)error userInteractionPermitted:(BOOL)userInteractionPermitted {
    [self finishedHandlingError:error recovered:NO];
}

- (void)finishedHandlingError:(NSError *)error recovered:(BOOL)recovered {}
- (void)userInteractionNoLongerPermittedForError:(NSError *)error {}

// MARK: File presenting

- (NSURL *)presentedItemURL { return _url; }
- (NSOperationQueue *)presentedItemOperationQueue { return _queue; }

- (void)presentedItemDidMoveToURL:(NSURL *)newURL {
    dispatch_async(dispatch_get_main_queue(), ^{ self->_url = [newURL copy]; });
}

// MARK: Activities and renaming

- (NSUserActivity *)userActivity { return _activity; }
- (void)setUserActivity:(NSUserActivity *)userActivity { _activity = userActivity; }

// The activity carries the document's file URL, under the key the system names for it.
- (void)updateUserActivityState:(NSUserActivity *)userActivity {
    [userActivity addUserInfoEntriesFromDictionary:@{NSUserActivityDocumentURLKey: _url}];
}

- (void)restoreUserActivityState:(NSUserActivity *)userActivity {}

- (void)navigationItem:(UINavigationItem *)navigationItem didEndRenamingWithTitle:(NSString *)title {
    NSString *extension = _url.pathExtension;
    NSURL *renamed = [_url.URLByDeletingLastPathComponent URLByAppendingPathComponent:title];
    if (extension.length) renamed = [renamed URLByAppendingPathExtension:extension];
    if ([renamed isEqual:_url]) return;
    NSError *error = nil;
    if ([[NSFileManager defaultManager] moveItemAtURL:_url toURL:renamed error:&error]) {
        _url = renamed;
        _name = renamed.URLByDeletingPathExtension.lastPathComponent;
    } else if (error) {
        [self handleError:error userInteractionPermitted:YES];
    }
}

// QUIRK: the description names the class, the file URL and the state; observed on Mac Catalyst 27.0, pinned by
// testDocument.
- (NSString *)description {
    NSMutableArray<NSString *> *parts = [NSMutableArray array];
    if (_state == UIDocumentStateNormal) [parts addObject:@"Normal"];
    if (_state & UIDocumentStateClosed) [parts addObject:@"Closed"];
    if (_state & UIDocumentStateInConflict) [parts addObject:@"InConflict"];
    if (_state & UIDocumentStateSavingError) [parts addObject:@"SavingError"];
    if (_state & UIDocumentStateEditingDisabled) [parts addObject:@"EditingDisabled"];
    if (_state & UIDocumentStateProgressAvailable) [parts addObject:@"ProgressAvailable"];
    return [NSString stringWithFormat:@"<%@: %p> fileURL: %@ documentState: [%@]", NSStringFromClass([self class]), self,
            _url.absoluteString, [parts componentsJoinedByString:@" | "]];
}

@end
