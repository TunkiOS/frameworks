#import <Foundation/Foundation.h>
#import <AppKit/NSDocument.h>

@class NSManagedObjectModel, NSManagedObjectContext;

NS_ASSUME_NONNULL_BEGIN

/// A document whose contents are Core Data managed objects kept in a persistent store at its file.
API_UNAVAILABLE(macCatalyst)
@interface NSPersistentDocument : NSDocument
/// The context the document's objects live in, made with a coordinator over the model when first asked for.
@property (nullable, strong) NSManagedObjectContext *managedObjectContext;
/// The model merged from the main bundle's models.
@property (nullable, readonly, strong) NSManagedObjectModel *managedObjectModel;
/// Adds a store of the file type's store type at the URL to the context's coordinator.
- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)url ofType:(NSString *)fileType modelConfiguration:(nullable NSString *)configuration storeOptions:(nullable NSDictionary<NSString *, id> *)storeOptions error:(NSError **)error;
/// The store type the application's document types give the file type, or XML.
- (NSString *)persistentStoreTypeForFileType:(NSString *)fileType;
/// Saves the context's objects into the store at the URL, adding or moving the store first when needed.
- (BOOL)writeToURL:(NSURL *)absoluteURL ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError **)error;
/// Reads the objects through a store at the URL.
- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)error;
/// Drops the context's objects and stores and reads the URL again.
- (BOOL)revertToContentsOfURL:(NSURL *)inAbsoluteURL ofType:(NSString *)inTypeName error:(NSError **)outError;
@end

/// The store setup persistent documents had before model configurations.
@interface NSPersistentDocument (NSDeprecated)
/// Adds the store with no configuration or options.
- (BOOL)configurePersistentStoreCoordinatorForURL:(null_unspecified NSURL *)url ofType:(null_unspecified NSString *)fileType error:(NSError **)error API_DEPRECATED("", macos(10.4,10.5));
@end

NS_ASSUME_NONNULL_END
