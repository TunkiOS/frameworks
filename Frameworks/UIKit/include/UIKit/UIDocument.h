#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a document is created for.
typedef NSString *UIDocumentCreationIntent NS_EXTENSIBLE_STRING_ENUM NS_SWIFT_NAME(UIDocument.CreationIntent) API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(tvos, watchos);

/// What kind of change a document is told about.
typedef NS_ENUM(NSInteger, UIDocumentChangeKind) {
    /// A change was made.
    UIDocumentChangeDone,
    /// A change was undone.
    UIDocumentChangeUndone,
    /// A change was redone.
    UIDocumentChangeRedone,
    /// The changes were saved or thrown away.
    UIDocumentChangeCleared
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIDocument.ChangeKind);

/// Whether a save makes a new file or replaces one.
typedef NS_ENUM(NSInteger, UIDocumentSaveOperation) {
    /// Makes a new file.
    UIDocumentSaveForCreating,
    /// Replaces the file.
    UIDocumentSaveForOverwriting
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIDocument.SaveOperation);

/// The state a document is in.
typedef NS_OPTIONS(NSUInteger, UIDocumentState) {
    /// Open and editable.
    UIDocumentStateNormal = 0,
    /// Not open.
    UIDocumentStateClosed = 1 << 0,
    /// Another version of the file conflicts with it.
    UIDocumentStateInConflict = 1 << 1,
    /// Reading or writing it failed.
    UIDocumentStateSavingError = 1 << 2,
    /// It may not be edited for now.
    UIDocumentStateEditingDisabled = 1 << 3,
    /// Its progress can be followed.
    UIDocumentStateProgressAvailable = 1 << 4
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIDocument.State);

/// A document in a file: it reads and writes the file on the main queue through the subclass's contents,
/// counts unsaved changes, and saves them when it is closed.
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NONISOLATED
@interface UIDocument : NSObject <NSFilePresenter, NSProgressReporting>
/// A closed document for a file URL; any other URL raises NSInvalidArgumentException.
- (instancetype)initWithFileURL:(NSURL *)url NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);
/// The document's file.
@property (readonly) NSURL *fileURL API_UNAVAILABLE(tvos);
/// The file's name without its extension, once the document is opened or saved; nil before.
@property (readonly, copy) NSString *localizedName API_UNAVAILABLE(tvos);
/// The type of the file, from its extension.
@property (readonly, copy, nullable) NSString *fileType API_UNAVAILABLE(tvos);
/// When the file was last written.
@property (copy, nullable) NSDate *fileModificationDate API_UNAVAILABLE(tvos);
/// The document's state; closed until it is opened.
@property (readonly) UIDocumentState documentState API_UNAVAILABLE(tvos);
/// The progress of reading or writing; nil, as none is reported.
@property (readonly, nullable) NSProgress *progress API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos);
/// Reads the file and opens the document, then calls the block on the main queue.
- (void)openWithCompletionHandler:(void (^ __nullable)(BOOL success))completionHandler API_UNAVAILABLE(tvos);
/// Saves unsaved changes and closes the document, then calls the block on the main queue.
- (void)closeWithCompletionHandler:(void (^ __nullable)(BOOL success))completionHandler API_UNAVAILABLE(tvos);
/// Takes in the file's contents, data or a file wrapper; a subclass must override it.
- (BOOL)loadFromContents:(id)contents ofType:(nullable NSString *)typeName error:(NSError **)outError API_UNAVAILABLE(tvos);
/// The contents to write, data or a file wrapper; nil by default.
- (nullable id)contentsForType:(NSString *)typeName error:(NSError **)outError API_UNAVAILABLE(tvos);
/// Stops editing for now; the state does not show it.
- (void)disableEditing API_UNAVAILABLE(tvos);
/// Lets editing start again.
- (void)enableEditing API_UNAVAILABLE(tvos);
/// The undo manager whose changes count as the document's; made when first asked for.
@property (strong, null_resettable) NSUndoManager *undoManager API_UNAVAILABLE(tvos);
/// Whether there are changes not yet saved.
@property (nonatomic, readonly) BOOL hasUnsavedChanges API_UNAVAILABLE(tvos, watchos);
/// Counts a change, an undo or a redo, or clears the count.
- (void)updateChangeCount:(UIDocumentChangeKind)change API_UNAVAILABLE(tvos);
/// A token for the changes made so far, for a save.
- (id)changeCountTokenForSaveOperation:(UIDocumentSaveOperation)saveOperation API_UNAVAILABLE(tvos);
/// Clears the count if no change was made since the token was taken.
- (void)updateChangeCountWithToken:(id)changeCountToken forSaveOperation:(UIDocumentSaveOperation)saveOperation API_UNAVAILABLE(tvos);
/// Writes the document to a file, which becomes its file, then calls the block on the main queue.
- (void)saveToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation completionHandler:(void (^ __nullable)(BOOL success))completionHandler API_UNAVAILABLE(tvos);
/// Saves the document if it has unsaved changes.
- (void)autosaveWithCompletionHandler:(void (^ __nullable)(BOOL success))completionHandler API_UNAVAILABLE(tvos);
/// The type the document is saved as: its file's type.
@property (nonatomic, readonly, nullable) NSString *savingFileType API_UNAVAILABLE(tvos, watchos);
/// The extension of a file of a type.
- (NSString *)fileNameExtensionForType:(nullable NSString *)typeName saveOperation:(UIDocumentSaveOperation)saveOperation API_UNAVAILABLE(tvos);
/// Writes contents and attributes to a file, replacing it whole.
- (BOOL)writeContents:(id)contents andAttributes:(nullable NSDictionary *)additionalFileAttributes safelyToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation error:(NSError **)outError API_UNAVAILABLE(tvos);
/// Writes contents, data or a file wrapper, to a file.
- (BOOL)writeContents:(id)contents toURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation originalContentsURL:(nullable NSURL *)originalContentsURL error:(NSError **)outError API_UNAVAILABLE(tvos);
/// The attributes to give a written file; none by default.
- (nullable NSDictionary *)fileAttributesToWriteToURL:(NSURL *)url forSaveOperation:(UIDocumentSaveOperation)saveOperation error:(NSError **)outError API_UNAVAILABLE(tvos);
/// Reads a file, data or a directory, and hands it to loadFromContents:ofType:error:.
- (BOOL)readFromURL:(NSURL *)url error:(NSError **)outError API_UNAVAILABLE(tvos);
/// Runs a block on the document's queue for file access, one at a time.
- (void)performAsynchronousFileAccessUsingBlock:(void (^)(void))block API_UNAVAILABLE(tvos);
/// Told of a reading or writing error; finishes handling it, not recovered.
- (void)handleError:(NSError *)error userInteractionPermitted:(BOOL)userInteractionPermitted API_UNAVAILABLE(tvos);
/// Called when an error is handled; does nothing by default.
- (void)finishedHandlingError:(NSError *)error recovered:(BOOL)recovered API_UNAVAILABLE(tvos);
/// Called when the user may no longer be asked about an error; does nothing by default.
- (void)userInteractionNoLongerPermittedForError:(NSError *)error API_UNAVAILABLE(tvos);
/// Reads a file again, throwing away unsaved changes.
- (void)revertToContentsOfURL:(NSURL *)url completionHandler:(void (^ __nullable)(BOOL success))completionHandler API_UNAVAILABLE(tvos);
@end

/// A document's user activity, for continuing work with it elsewhere.
@interface UIDocument (ActivityContinuation)
/// The activity for the document; none until set.
@property (nonatomic, strong, nullable) NSUserActivity *userActivity API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Puts the document's file URL in an activity's user info.
- (void)updateUserActivityState:(NSUserActivity *)userActivity API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Takes in an activity's state; does nothing by default.
- (void)restoreUserActivityState:(NSUserActivity *)userActivity API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
@end

@class UINavigationItem;

/// Renaming a document from its navigation item's title.
@interface UIDocument (UIKitRenaming)
/// Renames the document's file to the new title, keeping its extension.
- (void)navigationItem:(UINavigationItem *)navigationItem didEndRenamingWithTitle:(NSString *)title API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
