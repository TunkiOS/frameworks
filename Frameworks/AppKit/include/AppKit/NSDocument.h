#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSUserInterfaceValidation.h>

@class NSPrintInfo, NSSavePanel, NSWindow, NSWindowController, NSPrintOperation;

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

NS_ASSUME_NONNULL_END
