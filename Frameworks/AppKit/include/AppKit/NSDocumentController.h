#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSUserInterfaceValidation.h>

@class NSDocument, NSOpenPanel, NSWindow, NSMenuItem;

NS_ASSUME_NONNULL_BEGIN

/// Makes, opens and keeps an application's documents, by the document types
/// its information property list declares, and remembers the documents
/// opened most recently.
@interface NSDocumentController : NSObject

/// The application's controller: the first one made, or a new one.
@property (class, readonly, strong) __kindof NSDocumentController *sharedDocumentController;
/// Makes a controller; the first one made is the shared one.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The open documents.
@property (readonly, copy) NSArray<__kindof NSDocument *> *documents;
/// The document of the main window.
@property (nullable, readonly, strong) __kindof NSDocument *currentDocument;
/// The folder an open panel starts in: that of the current document's file.
@property (nullable, readonly, copy) NSString *currentDirectory;
/// The open document of a file.
- (nullable __kindof NSDocument *)documentForURL:(NSURL *)url;
/// The open document one of whose window controllers has the window.
- (nullable __kindof NSDocument *)documentForWindow:(NSWindow *)window;
/// Adds a document to those open.
- (void)addDocument:(NSDocument *)document;
/// Removes a document from those open.
- (void)removeDocument:(NSDocument *)document;

/// Opens an untitled document of the default type.
- (IBAction)newDocument:(nullable id)sender;
/// Opens an untitled document of the default type, showing its windows if asked.
- (nullable __kindof NSDocument *)openUntitledDocumentAndDisplay:(BOOL)displayDocument error:(NSError **)outError;
/// Makes an untitled document of a type, of the class the type names.
- (nullable __kindof NSDocument *)makeUntitledDocumentOfType:(NSString *)typeName error:(NSError **)outError;
/// Opens the documents chosen in an open panel.
- (IBAction)openDocument:(nullable id)sender;
/// Runs an open panel and gives the files chosen, nil if it was cancelled.
- (nullable NSArray<NSURL *> *)URLsFromRunningOpenPanel;
/// Runs an open panel for types, every type the application reads if none are given.
- (NSInteger)runModalOpenPanel:(NSOpenPanel *)openPanel forTypes:(nullable NSArray<NSString *> *)types;
/// Runs an open panel and gives the files chosen to the handler.
- (void)beginOpenPanelWithCompletionHandler:(void (^)(NSArray<NSURL *> * _Nullable))completionHandler;
/// Runs an open panel for types and gives its answer to the handler.
- (void)beginOpenPanel:(NSOpenPanel *)openPanel forTypes:(nullable NSArray<NSString *> *)inTypes completionHandler:(void (^)(NSInteger result))completionHandler NS_SWIFT_NAME(beginOpenPanel(_:forTypes:completionHandler:));
/// Opens the document of a file, or finds it open, and gives it to the handler.
- (void)openDocumentWithContentsOfURL:(NSURL *)url display:(BOOL)displayDocument completionHandler:(void (^)(NSDocument * _Nullable document, BOOL documentWasAlreadyOpen, NSError * _Nullable error))completionHandler;
/// Makes a document from a file, of the class the type names.
- (nullable __kindof NSDocument *)makeDocumentWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError;
/// Opens a document of a file from the contents of another and gives it to the handler.
- (void)reopenDocumentForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(NSURL *)contentsURL display:(BOOL)displayDocument completionHandler:(void (^)(NSDocument * _Nullable document, BOOL documentWasAlreadyOpen, NSError * _Nullable error))completionHandler;
/// Makes a document of a file from the contents of another.
- (nullable __kindof NSDocument *)makeDocumentForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(NSURL *)contentsURL ofType:(NSString *)typeName error:(NSError **)outError;

/// Seconds between autosaves; zero for none.
@property NSTimeInterval autosavingDelay;
/// Saves every document that has a file.
- (IBAction)saveAllDocuments:(nullable id)sender;
/// Whether any open document has changes that are not saved.
@property (readonly) BOOL hasEditedDocuments;
/// Looks over the documents with unsaved changes, then tells the delegate whether to go on.
- (void)reviewUnsavedDocumentsWithAlertTitle:(nullable NSString *)title cancellable:(BOOL)cancellable delegate:(nullable id)delegate didReviewAllSelector:(nullable SEL)didReviewAllSelector contextInfo:(nullable void *)contextInfo;
/// Closes the documents that may close, then tells the delegate whether all did.
- (void)closeAllDocumentsWithDelegate:(nullable id)delegate didCloseAllSelector:(nullable SEL)didCloseAllSelector contextInfo:(nullable void *)contextInfo;
/// Opens a copy of a file as an untitled document.
- (nullable __kindof NSDocument *)duplicateDocumentWithContentsOfURL:(NSURL *)url copying:(BOOL)duplicateByCopying displayName:(nullable NSString *)displayNameOrNil error:(NSError **)outError;

/// Shows an error; here it is not shown and NO is returned.
- (BOOL)presentError:(NSError *)error;
/// The error to show in place of the one given.
- (NSError *)willPresentError:(NSError *)error;

/// How many recent documents are kept.
@property (readonly) NSUInteger maximumRecentDocumentCount;
/// Forgets the recent documents.
- (IBAction)clearRecentDocuments:(nullable id)sender;
/// Puts a document's file first among the recent documents.
- (void)noteNewRecentDocument:(NSDocument *)document;
/// Puts a file first among the recent documents.
- (void)noteNewRecentDocumentURL:(NSURL *)url;
/// The recent documents' files, newest first.
@property (readonly, copy) NSArray<NSURL *> *recentDocumentURLs;

/// The type untitled documents are of: the first the application edits.
@property (nullable, readonly) NSString *defaultType;
/// The type of a file: the declared type of its extension, else the type the system gives it.
- (nullable NSString *)typeForContentsOfURL:(NSURL *)url error:(NSError **)outError;
/// The names of the document classes of the application's types.
@property (readonly, copy) NSArray<NSString *> *documentClassNames;
/// The document class of a type.
- (nullable Class)documentClassForType:(NSString *)typeName;
/// The name of a type shown to the user.
- (nullable NSString *)displayNameForType:(NSString *)typeName;

/// Whether a menu item or other control that sends to the controller is enabled.
- (BOOL)validateUserInterfaceItem:(id <NSValidatedUserInterfaceItem>)item;

@end

/// The methods document controllers had before documents were opened with
/// completion handlers, each done with the method that replaced it.
@interface NSDocumentController (NSDeprecated)
/// Opens the document of a file, or finds it open.
- (nullable id)openDocumentWithContentsOfURL:(NSURL *)url display:(BOOL)displayDocument error:(NSError **)outError API_DEPRECATED("Use -openDocumentWithContentsOfURL:display:completionHandler: instead", macos(10.4,10.7));
/// Reads a file into the open document of another.
- (BOOL)reopenDocumentForURL:(nullable NSURL *)url withContentsOfURL:(NSURL *)contentsURL error:(NSError **)outError API_DEPRECATED("Use -reopenDocumentForURL:withContentsOfURL:display:completionHandler: instead", macos(10.4,10.7));
/// The extensions of a type.
- (nullable NSArray *)fileExtensionsFromType:(NSString *)typeName API_DEPRECATED("", macos(10.0,10.5));
/// The type of an extension.
- (nullable NSString *)typeFromFileExtension:(NSString *)fileNameExtensionOrHFSFileType API_DEPRECATED("", macos(10.0,10.5));
/// The open document of the file at a path.
- (nullable id)documentForFileName:(NSString *)fileName API_DEPRECATED("", macos(10.0,10.4));
/// Runs an open panel and gives the paths chosen.
- (nullable NSArray *)fileNamesFromRunningOpenPanel API_DEPRECATED("", macos(10.0,10.4));
/// Makes a document from the file at a path.
- (nullable id)makeDocumentWithContentsOfFile:(NSString *)fileName ofType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Makes a document from a file.
- (nullable id)makeDocumentWithContentsOfURL:(NSURL *)url ofType:(null_unspecified NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Makes an untitled document of a type.
- (nullable id)makeUntitledDocumentOfType:(NSString *)type API_DEPRECATED("", macos(10.0,10.4));
/// Opens the document of the file at a path.
- (nullable id)openDocumentWithContentsOfFile:(NSString *)fileName display:(BOOL)display API_DEPRECATED("", macos(10.0,10.4));
/// Opens the document of a file.
- (nullable id)openDocumentWithContentsOfURL:(NSURL *)url display:(BOOL)display API_DEPRECATED("", macos(10.0,10.4));
/// Opens an untitled document of a type.
- (nullable id)openUntitledDocumentOfType:(NSString*)type display:(BOOL)display API_DEPRECATED("", macos(10.0,10.4));
/// Sets whether opening a document makes its windows.
- (void)setShouldCreateUI:(BOOL)flag API_DEPRECATED("", macos(10.0,10.4));
/// Whether opening a document makes its windows.
- (BOOL)shouldCreateUI API_DEPRECATED("", macos(10.0,10.4));
@end

/// The rest of the document controller: archiving, the Share menu and error sheets.
@interface NSDocumentController (NSDocumentControllerServices)
/// The shared controller; an archive holds nothing of it.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Writes nothing.
- (void)encodeWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Whether a Share menu is added to the File menu; no.
@property (readonly) BOOL allowsAutomaticShareMenu API_UNAVAILABLE(macCatalyst);
/// A Share item with an empty Share submenu.
- (NSMenuItem *)standardShareMenuItem API_UNAVAILABLE(macCatalyst);
/// Presents the error, then tells the delegate the user did not recover.
- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// Restores a document window from saved state; no document is reopened here, so the handler gets an error.
+ (void)restoreWindowWithIdentifier:(NSUserInterfaceItemIdentifier)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow * _Nullable, NSError * _Nullable))completionHandler API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
