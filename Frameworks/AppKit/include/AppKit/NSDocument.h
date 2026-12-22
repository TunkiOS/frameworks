#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSUserInterfaceValidation.h>

@class NSPrintInfo, NSSavePanel, NSWindow, NSWindowController, NSPrintOperation;
@class NSPageLayout, NSSharingService, NSSharingServicePicker;
@protocol NSPreviewRepresentableActivityItem;

NS_ASSUME_NONNULL_BEGIN

/// The model of one document: its file, its type, its unsaved changes and
/// the window controllers that show it. A subclass reads and writes the
/// contents; this class keeps the bookkeeping and saves through the
/// subclass's methods.
@interface NSDocument : NSObject

/// Makes an untitled document with no type.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Whether documents of the type may be read on a thread other than the main one.
+ (BOOL)canConcurrentlyReadDocumentsOfType:(NSString *)typeName;

/// The type of the contents.
@property (nullable, copy) NSString *fileType;
/// The file of the document, nil while it is untitled.
@property (nullable, copy) NSURL *fileURL;
/// When the file was last known to be changed.
@property (nullable, copy) NSDate *fileModificationDate;
/// Whether the document is a draft that has never been saved by the user.
@property (getter=isDraft) BOOL draft;

/// Reads the saved file again, throwing away the changes.
- (IBAction)revertDocumentToSaved:(nullable id)sender NS_SWIFT_NAME(revertToSaved(_:));
/// Replaces the contents with those of a file.
- (BOOL)revertToContentsOfURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError;

/// Reads the contents from a file, through a file wrapper.
- (BOOL)readFromURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError;
/// Reads the contents from a file wrapper, through the data of a regular file.
- (BOOL)readFromFileWrapper:(NSFileWrapper *)fileWrapper ofType:(NSString *)typeName error:(NSError **)outError;
/// Reads the contents from data; a subclass that reads data must override it.
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)typeName error:(NSError **)outError;
/// Whether the whole file has been read.
@property (getter=isEntireFileLoaded, readonly) BOOL entireFileLoaded;
/// Writes the contents to a file, through a file wrapper.
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError;
/// The contents as a file wrapper, made of the data of the type.
- (nullable NSFileWrapper *)fileWrapperOfType:(NSString *)typeName error:(NSError **)outError;
/// The contents as data; a subclass that writes data must override it.
- (nullable NSData *)dataOfType:(NSString *)typeName error:(NSError **)outError;

/// Writes the contents to a file so that the old file survives a failure.
- (BOOL)writeSafelyToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation error:(NSError **)outError;
/// Writes the contents for a save of a kind, knowing where the old contents are.
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError **)outError;
/// The file attributes a save writes.
- (nullable NSDictionary<NSString *, id> *)fileAttributesToWriteToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError **)outError;
/// Whether a save keeps the old file as a backup.
@property (readonly) BOOL keepBackupFile;
/// Where the backup of the last save is, if one was kept.
@property (nullable, readonly, copy) NSURL *backupFileURL;

/// Saves to the document's file, or asks for one if it has none.
- (IBAction)saveDocument:(nullable id)sender;
/// Asks for a new file and saves there.
- (IBAction)saveDocumentAs:(nullable id)sender;
/// Asks for a file and saves a copy there.
- (IBAction)saveDocumentTo:(nullable id)sender;
/// Saves, then tells the delegate how it went.
- (void)saveDocumentWithDelegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo;
/// Runs a save panel for a kind of save, then saves where it chose.
- (void)runModalSavePanelForSaveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo;
/// Lets the document set up a save panel before it runs.
- (BOOL)prepareSavePanel:(NSSavePanel *)savePanel NS_SWIFT_NAME(prepareSavePanel(_:));
/// Whether the last save panel hid the extension.
@property (readonly) BOOL fileNameExtensionWasHiddenInLastRunSavePanel;
/// The type chosen in the last save panel.
@property (nullable, readonly, copy) NSString *fileTypeFromLastRunSavePanel;
/// Saves to a file, then tells the delegate how it went.
- (void)saveToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo;
/// Saves to a file, then calls the handler with the error, if any.
- (void)saveToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation completionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler;
/// Whether a save of the kind may write on another thread.
- (BOOL)canAsynchronouslyWriteToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation;

/// Whether autosaving can go ahead.
- (BOOL)checkAutosavingSafetyAndReturnError:(NSError **)outError;
/// Asks for an autosave soon.
- (void)scheduleAutosaving;
/// Whether there are changes not yet autosaved.
@property (readonly) BOOL hasUnautosavedChanges;
/// Autosaves, then tells the delegate how it went.
- (void)autosaveDocumentWithDelegate:(nullable id)delegate didAutosaveSelector:(nullable SEL)didAutosaveSelector contextInfo:(nullable void *)contextInfo;
/// Autosaves, then calls the handler with the error, if any.
- (void)autosaveWithImplicitCancellability:(BOOL)autosavingIsImplicitlyCancellable completionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler;
/// Whether documents of the class autosave into their own files.
@property (class, readonly) BOOL autosavesInPlace;
/// Whether documents of the class keep old versions.
@property (class, readonly) BOOL preservesVersions;
/// Whether untitled documents of the class are autosaved as drafts.
@property (class, readonly) BOOL autosavesDrafts;
/// The type autosaves are written as.
@property (nullable, readonly, copy) NSString *autosavingFileType;
/// Where the last autosave was written.
@property (nullable, copy) NSURL *autosavedContentsFileURL;

/// Asks whether the document may close, then tells the delegate.
- (void)canCloseDocumentWithDelegate:(id)delegate shouldCloseSelector:(nullable SEL)shouldCloseSelector contextInfo:(nullable void *)contextInfo;
/// Closes the document's windows and removes it from the document controller.
- (void)close;

/// The print settings of the document.
@property (copy) NSPrintInfo *printInfo;
/// Whether the document takes new print settings.
- (BOOL)shouldChangePrintInfo:(NSPrintInfo *)newPrintInfo;

/// Whether the document has changes that are not saved.
@property (getter=isDocumentEdited, readonly) BOOL documentEdited;
/// Whether the document is shown read-only, as an old version.
@property (getter=isInViewingMode, readonly) BOOL inViewingMode;
/// Counts a change, an undo, a redo, a save or an autosave.
- (void)updateChangeCount:(NSDocumentChangeType)change;
/// A token that records the change count before a save.
- (id)changeCountTokenForSaveOperation:(NSSaveOperationType)saveOperation;
/// Counts a save that began when the token was taken.
- (void)updateChangeCountWithToken:(id)changeCountToken forSaveOperation:(NSSaveOperationType)saveOperation;
/// The undo manager whose changes the document counts, made when first asked for.
@property (nullable, strong) NSUndoManager *undoManager;
/// Whether the document makes an undo manager when asked for one.
@property BOOL hasUndoManager;

/// Shows an error; here it is not shown and NO is returned.
- (BOOL)presentError:(NSError *)error;
/// The error to show in place of the one given.
- (NSError *)willPresentError:(NSError *)error;
/// Tells the document an error will not be shown.
- (void)willNotPresentError:(NSError *)error;

/// Makes the window controllers: by default one for the window nib, if there is one.
- (void)makeWindowControllers;
/// The name of the nib of the document's window.
@property (nullable, readonly, copy) NSNibName windowNibName;
/// Called before a window controller loads its nib.
- (void)windowControllerWillLoadNib:(NSWindowController *)windowController;
/// Called after a window controller loaded its nib.
- (void)windowControllerDidLoadNib:(NSWindowController *)windowController;
/// Connects the window of a nib; here it does nothing.
- (void)setWindow:(nullable NSWindow *)window;
/// Adds a window controller and makes the document its document.
- (void)addWindowController:(NSWindowController *)windowController;
/// Removes a window controller.
- (void)removeWindowController:(NSWindowController *)windowController;
/// Shows each window controller's window.
- (void)showWindows;
/// The window controllers, in the order they were added.
@property (readonly, copy) NSArray<__kindof NSWindowController *> *windowControllers;
/// Sets the name shown for the document, nil to go back to the file's name.
- (void)setDisplayName:(nullable NSString *)displayNameOrNil;
/// The name shown for the document: the one set, the file's name or "Untitled".
@property (copy, null_resettable) NSString *displayName;
/// The name of a new draft.
- (NSString *)defaultDraftName;
/// The window a sheet for the document goes on.
@property (nullable, readonly, strong) NSWindow *windowForSheet;

/// The types documents of the class read, from the application's document types.
@property (class, readonly, copy) NSArray<NSString *> *readableTypes;
/// The types documents of the class write, from the application's document types.
@property (class, readonly, copy) NSArray<NSString *> *writableTypes;
/// Whether the class writes the type.
+ (BOOL)isNativeType:(NSString *)type;
/// The types a save of the kind may write.
- (NSArray<NSString *> *)writableTypesForSaveOperation:(NSSaveOperationType)saveOperation;
/// The filename extension of a type.
- (nullable NSString *)fileNameExtensionForType:(NSString *)typeName saveOperation:(NSSaveOperationType)saveOperation;

/// Whether a menu item or other control that sends to the document is enabled.
- (BOOL)validateUserInterfaceItem:(id <NSValidatedUserInterfaceItem>)item;

/// Whether documents of the class are kept in iCloud.
@property (class, readonly) BOOL usesUbiquitousStorage;

@end

/// The methods documents had before they were kept by URL, each done with
/// the method that replaced it. A subclass that overrides the older data
/// methods is still read and written through them.
/// The ways to make a document of a type or from a file. They are kept
/// apart from the class so that subclasses written in Swift inherit them.
@interface NSDocument (NSDocumentCreation)
/// Makes an untitled document of a type.
- (nullable instancetype)initWithType:(NSString *)typeName error:(NSError **)outError;
/// Makes a document from the contents of a file.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError;
/// Makes a document of a file from the contents of another, as when reopening an autosaved copy.
- (nullable instancetype)initForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(NSURL *)contentsURL ofType:(NSString *)typeName error:(NSError **)outError;
@end

@interface NSDocument (NSDeprecated)
/// Whether the save panel shows the file formats control.
@property (readonly) BOOL shouldRunSavePanelWithAccessoryView API_DEPRECATED_WITH_REPLACEMENT("savePanelShowsFileFormatsControl", macos(10.0, API_TO_BE_DEPRECATED));
/// Saves to a file, reporting failure in the error.
- (BOOL)saveToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation error:(NSError **)outError API_DEPRECATED("Use -saveToURL:ofType:forSaveOperation:completionHandler: instead", macos(10.4,10.6));
/// The contents as data.
- (nullable NSData *)dataRepresentationOfType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// The file attributes a save writes.
- (nullable NSDictionary *)fileAttributesToWriteToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType API_DEPRECATED("", macos(10.1,10.4));
/// The path of the file.
- (nullable NSString *)fileName API_DEPRECATED("", macos(10.0,10.4));
/// The contents as a file wrapper.
- (nullable NSFileWrapper *)fileWrapperRepresentationOfType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Makes a document from the file at a path.
- (nullable id)initWithContentsOfFile:(NSString *)absolutePath ofType:(NSString *)typeName API_DEPRECATED("", macos(10.0,10.4));
/// Makes a document from a file.
- (nullable id)initWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName API_DEPRECATED("", macos(10.0,10.4));
/// Reads the contents from data.
- (BOOL)loadDataRepresentation:(NSData *)data ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Reads the contents from a file wrapper.
- (BOOL)loadFileWrapperRepresentation:(NSFileWrapper *)wrapper ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Prints the document; there is no printer here, so nothing is printed.
- (void)printShowingPrintPanel:(BOOL)flag API_DEPRECATED("", macos(10.0,10.4));
/// Reads the contents from the file at a path.
- (BOOL)readFromFile:(NSString *)fileName ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Reads the contents from a file.
- (BOOL)readFromURL:(NSURL *)url ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Reads the saved file at a path again.
- (BOOL)revertToSavedFromFile:(NSString *)fileName ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Reads the saved file again.
- (BOOL)revertToSavedFromURL:(NSURL *)url ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Runs the page layout panel, which is cancelled here.
- (NSInteger)runModalPageLayoutWithPrintInfo:(NSPrintInfo *)printInfo API_DEPRECATED("", macos(10.0,10.4));
/// Saves to the file at a path, then tells the delegate how it went.
- (void)saveToFile:(NSString *)fileName saveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo API_DEPRECATED("", macos(10.0,10.4));
/// Sets the file by its path.
- (void)setFileName:(nullable NSString *)fileName API_DEPRECATED("", macos(10.0,10.4));
/// Writes the contents to the file at a path.
- (BOOL)writeToFile:(NSString *)fileName ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Writes the contents to the file at a path for a save of a kind.
- (BOOL)writeToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName originalFile:(nullable NSString *)fullOriginalDocumentPath saveOperation:(NSSaveOperationType)saveOperationType API_DEPRECATED("", macos(10.0,10.4));
/// Writes the contents to a file.
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Writes the contents to the file at a path so that a failure leaves the old file.
- (BOOL)writeWithBackupToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType API_DEPRECATED("", macos(10.0,10.4));
@end

/// More of a document: its presented file, lock, printing actions and closing by window.
@interface NSDocument (NSDocumentAdditions)
/// The document's file, as the file presenter it is.
@property (readonly, copy, nullable) NSURL *presentedItemURL;
/// Whether the file is locked; documents here are never locked.
@property (readonly, getter=isLocked) BOOL locked;
/// The page setup action; there is no page setup sheet to show here.
- (void)runPageLayout:(nullable id)sender;
/// The print action; there is no printer to print to here.
- (void)printDocument:(nullable id)sender;
/// Asks whether the window controller's window may close: the document's own
/// closing when it is the last window or closes the document, else yes.
- (void)shouldCloseWindowController:(NSWindowController *)windowController delegate:(nullable id)delegate shouldCloseSelector:(nullable SEL)shouldCloseSelector contextInfo:(nullable void *)contextInfo;
@end

/// The rest of a document: serialized activities and file access, versions,
/// duplicating, moving and locking its file, page layout and printing,
/// sharing, error sheets, presenting its file, handoff, scripting and
/// restoring its windows.
@interface NSDocument (NSDocumentServices)
/// Runs the block once the activities before it have finished, waiting for that first when asked to; the block calls its handler when its activity ends.
- (void)performActivityWithSynchronousWaiting:(BOOL)waitSynchronously usingBlock:(void (^)(void (^activityCompletionHandler)(void)))block API_UNAVAILABLE(macCatalyst);
/// Runs the block now, as part of the activity running.
- (void)continueActivityUsingBlock:(void (NS_NOESCAPE ^)(void))block API_UNAVAILABLE(macCatalyst);
/// Runs the block on the main thread after this returns.
- (void)continueAsynchronousWorkOnMainThreadUsingBlock:(void (^)(void))block API_UNAVAILABLE(macCatalyst);
/// Runs the block once no other access to the file is running.
- (void)performSynchronousFileAccessUsingBlock:(void (NS_NOESCAPE ^)(void))block API_UNAVAILABLE(macCatalyst);
/// Runs the block once no other access to the file is running; the block calls its handler when its access ends.
- (void)performAsynchronousFileAccessUsingBlock:(void (^)(void (^fileAccessCompletionHandler)(void)))block API_UNAVAILABLE(macCatalyst);
/// Lets the user work while a save goes on; nothing waits for that here.
- (void)unblockUserInteraction API_UNAVAILABLE(macCatalyst);
/// Whether the autosave running may be cancelled; no.
@property (readonly) BOOL autosavingIsImplicitlyCancellable API_UNAVAILABLE(macCatalyst);
/// Whether the save panel offers a choice of file formats; yes.
@property (readonly) BOOL savePanelShowsFileFormatsControl API_UNAVAILABLE(macCatalyst);
/// The Browse All Versions action; there is no versions browser here.
- (void)browseDocumentVersions:(nullable id)sender NS_SWIFT_NAME(browseVersions(_:)) API_UNAVAILABLE(macCatalyst);
/// Whether the versions browser is showing; never.
@property (readonly, getter=isBrowsingVersions) BOOL browsingVersions API_UNAVAILABLE(macCatalyst);
/// Leaves the versions browser, which is not showing, and calls the handler.
- (void)stopBrowsingVersionsWithCompletionHandler:(void (^ _Nullable)(void))completionHandler API_UNAVAILABLE(macCatalyst);
/// The Duplicate action.
- (void)duplicateDocument:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Makes a duplicate, then tells the delegate whether it did.
- (void)duplicateDocumentWithDelegate:(nullable id)delegate didDuplicateSelector:(nullable SEL)didDuplicateSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// A new untitled document with the same contents, made by the document controller from a written copy.
- (nullable __kindof NSDocument *)duplicateAndReturnError:(NSError **)outError API_UNAVAILABLE(macCatalyst);
/// The Rename action; there is no title bar to rename in here.
- (void)renameDocument:(nullable id)sender NS_SWIFT_NAME(rename(_:)) API_UNAVAILABLE(macCatalyst);
/// The Move to iCloud action; there is no iCloud container here.
- (void)moveDocumentToUbiquityContainer:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// The Move To action.
- (void)moveDocument:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Asks where to move the file; there is no move panel here, so it is not moved.
- (void)moveDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didMove))completionHandler API_UNAVAILABLE(macCatalyst);
/// Moves the file to the URL and keeps the URL, reporting any error.
- (void)moveToURL:(NSURL *)url completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_UNAVAILABLE(macCatalyst);
/// The Lock action.
- (void)lockDocument:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// The Unlock action.
- (void)unlockDocument:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Locks the file, then says whether it did.
- (void)lockDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didLock))completionHandler API_UNAVAILABLE(macCatalyst);
/// Marks the file immutable, reporting any error.
- (void)lockWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_UNAVAILABLE(macCatalyst);
/// Unlocks the file, then says whether it did.
- (void)unlockDocumentWithCompletionHandler:(void (^ _Nullable)(BOOL didUnlock))completionHandler API_UNAVAILABLE(macCatalyst);
/// Clears the file's immutable mark, reporting any error.
- (void)unlockWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_UNAVAILABLE(macCatalyst);
/// Runs the page layout panel, which is cancelled here, and tells the delegate.
- (void)runModalPageLayoutWithPrintInfo:(NSPrintInfo *)printInfo delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// Readies the page layout panel; yes.
- (BOOL)preparePageLayout:(NSPageLayout *)pageLayout API_UNAVAILABLE(macCatalyst);
/// Prints with the settings through the print operation the document makes, then tells the delegate whether it printed.
- (void)printDocumentWithSettings:(NSDictionary<NSPrintInfoAttributeKey, id> *)printSettings showPrintPanel:(BOOL)showPrintPanel delegate:(nullable id)delegate didPrintSelector:(nullable SEL)didPrintSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// The print operation for the settings; a subclass that prints must make it, so this raises.
- (nullable NSPrintOperation *)printOperationWithSettings:(NSDictionary<NSPrintInfoAttributeKey, id> *)printSettings error:(NSError **)outError API_UNAVAILABLE(macCatalyst);
/// Runs the operation, then tells the delegate whether it succeeded.
- (void)runModalPrintOperation:(NSPrintOperation *)printOperation delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// The Export As PDF action: prints to a file without the print panel.
- (void)saveDocumentToPDF:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// A new print operation that saves rather than prints.
@property (readonly, strong) NSPrintOperation *PDFPrintOperation API_UNAVAILABLE(macCatalyst);
/// Whether the document may be shared; no.
@property (readonly) BOOL allowsDocumentSharing API_UNAVAILABLE(macCatalyst);
/// Shares the file with the service; there is no sharing here, so the handler hears it failed.
- (void)shareDocumentWithSharingService:(NSSharingService *)sharingService completionHandler:(void (^ _Nullable)(BOOL success))completionHandler API_UNAVAILABLE(macCatalyst);
/// Readies a share picker; nothing to change.
- (void)prepareSharingServicePicker:(NSSharingServicePicker *)sharingServicePicker API_UNAVAILABLE(macCatalyst);
/// The items to preview when sharing; nil until set.
@property (nullable, copy) NSArray<id<NSPreviewRepresentableActivityItem>> *previewRepresentableActivityItems API_UNAVAILABLE(macCatalyst);
/// Presents the error, as the document controller does, then tells the delegate the user did not recover.
- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// The ubiquity attributes the document watches: sharing, its owner and the user's role and permissions, and upload errors.
@property (readonly, strong) NSSet<NSURLResourceKey> *observedPresentedItemUbiquityAttributes API_UNAVAILABLE(macCatalyst);
/// The queue presenter messages come on: the document's own serial queue.
@property (readonly, strong) NSOperationQueue *presentedItemOperationQueue API_UNAVAILABLE(macCatalyst);
/// Lets another process read the file, at once.
- (void)relinquishPresentedItemToReader:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^ _Nullable reacquirer)(void)))reader API_UNAVAILABLE(macCatalyst);
/// Lets another process write the file, once no access of the document's own is running.
- (void)relinquishPresentedItemToWriter:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^ _Nullable reacquirer)(void)))writer API_UNAVAILABLE(macCatalyst);
/// Autosaves changes when the document autosaves in place, then calls the handler.
- (void)savePresentedItemChangesWithCompletionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler API_UNAVAILABLE(macCatalyst);
/// Lets the file be deleted; the document stays open.
- (void)accommodatePresentedItemDeletionWithCompletionHandler:(void (^)(NSError * _Nullable errorOrNil))completionHandler API_UNAVAILABLE(macCatalyst);
/// Follows the file to its new URL, on the main thread.
- (void)presentedItemDidMoveToURL:(NSURL *)newURL API_UNAVAILABLE(macCatalyst);
/// Notes that the file changed; the document keeps its contents.
- (void)presentedItemDidChange API_UNAVAILABLE(macCatalyst);
/// Notes changed ubiquity attributes; nothing follows.
- (void)presentedItemDidChangeUbiquityAttributes:(NSSet<NSURLResourceKey> *)attributes API_UNAVAILABLE(macCatalyst);
/// Notes a new version of the file; nothing follows.
- (void)presentedItemDidGainVersion:(NSFileVersion *)version API_UNAVAILABLE(macCatalyst);
/// Notes a removed version of the file; nothing follows.
- (void)presentedItemDidLoseVersion:(NSFileVersion *)version API_UNAVAILABLE(macCatalyst);
/// Notes a resolved conflict version; nothing follows.
- (void)presentedItemDidResolveConflictVersion:(NSFileVersion *)version API_UNAVAILABLE(macCatalyst);
/// The document's handoff activity, made when first asked for.
@property (nullable, strong) NSUserActivity *userActivity API_UNAVAILABLE(macCatalyst);
/// Puts the file's URL in the activity.
- (void)updateUserActivityState:(NSUserActivity *)activity API_UNAVAILABLE(macCatalyst);
/// Continues an activity; nothing to restore.
- (void)restoreUserActivityState:(NSUserActivity *)userActivity API_UNAVAILABLE(macCatalyst);
/// The file's name, or the display name of an untitled document; setting it names the file in the same folder.
@property (copy) NSString *lastComponentOfFileName API_UNAVAILABLE(macCatalyst);
/// The save script command: saves to the file and type the command names, or as it is.
- (nullable id)handleSaveScriptCommand:(NSScriptCommand *)command API_UNAVAILABLE(macCatalyst);
/// The close script command: closes, saving or not as the command says.
- (nullable id)handleCloseScriptCommand:(NSCloseCommand *)command NS_SWIFT_NAME(handleClose(_:)) API_UNAVAILABLE(macCatalyst);
/// The print script command: prints with the command's settings.
- (nullable id)handlePrintScriptCommand:(NSScriptCommand *)command API_UNAVAILABLE(macCatalyst);
/// The document named by its display name among the application's ordered documents.
@property (readonly, strong) NSScriptObjectSpecifier *objectSpecifier API_UNAVAILABLE(macCatalyst);
/// Finds the window with the identifier among the document's, making its windows first if it has none.
- (void)restoreDocumentWindowWithIdentifier:(NSUserInterfaceItemIdentifier)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow * _Nullable, NSError * _Nullable))completionHandler API_UNAVAILABLE(macCatalyst);
/// Writes the document's restorable state; there is none beyond the key paths.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Writes the restorable state, as above.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder backgroundQueue:(NSOperationQueue *)queue API_UNAVAILABLE(macCatalyst);
/// Reads the restorable state written.
- (void)restoreStateWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Notes that the restorable state changed.
- (void)invalidateRestorableState API_UNAVAILABLE(macCatalyst);
/// The key paths kept in restorable state; none.
@property (class, readonly, copy) NSArray<NSString *> *restorableStateKeyPaths API_UNAVAILABLE(macCatalyst);
/// The classes a key path's restorable value may be; none.
+ (NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(NSString *)keyPath API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
