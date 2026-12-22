#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <CoreData/CoreData.h>

// Core Data is reached by class name, so that AppKit does not link it: a
// program with persistent documents links it itself.

NS_ASSUME_NONNULL_BEGIN

/// The XML store type's name, the type documents use when Info.plist names none.
static NSString *const XMLStoreType = @"XML";

@implementation NSPersistentDocument {
    NSManagedObjectContext *_context;
    NSManagedObjectModel *_model;
}

- (nullable NSManagedObjectModel *)managedObjectModel {
    if (_model == nil) _model = [NSClassFromString(@"NSManagedObjectModel") mergedModelFromBundles:nil];
    return _model;
}

// QUIRK: the context made shares the document's undo manager and uses
// confinement concurrency (macOS 27.0.1). Pinned by DocumentServicesTests.
- (nullable NSManagedObjectContext *)managedObjectContext {
    if (_context == nil) {
        NSManagedObjectModel *model = self.managedObjectModel;
        Class contextClass = NSClassFromString(@"NSManagedObjectContext");
        if (model == nil || contextClass == Nil) return nil;
        NSPersistentStoreCoordinator *coordinator = [[NSClassFromString(@"NSPersistentStoreCoordinator") alloc] initWithManagedObjectModel:model];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        NSManagedObjectContext *context = [[contextClass alloc] init];
#pragma clang diagnostic pop
        context.persistentStoreCoordinator = coordinator;
        context.undoManager = self.undoManager;
        _context = context;
    }
    return _context;
}

// The context given takes the document's undo manager.
- (void)setManagedObjectContext:(nullable NSManagedObjectContext *)managedObjectContext {
    _context = managedObjectContext;
    managedObjectContext.undoManager = self.undoManager;
}

/// The application's document type entry for the file type, if one names it.
static NSDictionary *_Nullable DocumentTypeEntry(NSString *fileType) {
    for (NSDictionary *entry in [NSBundle mainBundle].infoDictionary[@"CFBundleDocumentTypes"]) {
        if (![entry isKindOfClass:[NSDictionary class]]) continue;
        if ([entry[@"CFBundleTypeName"] isEqual:fileType] || [entry[@"LSItemContentTypes"] containsObject:fileType]) return entry;
    }
    return nil;
}

// QUIRK: with no store type in Info.plist every file type, a store type's
// own name included, gives XML (macOS 27.0.1). Pinned by DocumentServicesTests.
- (NSString *)persistentStoreTypeForFileType:(NSString *)fileType {
    NSString *storeType = DocumentTypeEntry(fileType)[@"NSPersistentStoreTypeKey"];
    return [storeType isKindOfClass:[NSString class]] ? storeType : XMLStoreType;
}

// QUIRK: the store is added with NSPersistentStoreRemoveStoreOnCleanup set,
// and adding the same store twice fails (macOS 27.0.1). Pinned by
// DocumentServicesTests.
- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)url ofType:(NSString *)fileType modelConfiguration:(nullable NSString *)configuration storeOptions:(nullable NSDictionary<NSString *, id> *)storeOptions error:(NSError **)error {
    NSPersistentStoreCoordinator *coordinator = self.managedObjectContext.persistentStoreCoordinator;
    if (coordinator == nil) {
        if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadUnknownError userInfo:nil];
        return NO;
    }
    NSMutableDictionary *options = [NSMutableDictionary dictionaryWithDictionary:storeOptions ?: @{}];
    options[@"NSPersistentStoreRemoveStoreOnCleanup"] = @YES;
    return [coordinator addPersistentStoreWithType:[self persistentStoreTypeForFileType:fileType] configuration:configuration URL:url options:options error:error] != nil;
}

- (BOOL)writeToURL:(NSURL *)absoluteURL ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError **)error {
    NSManagedObjectContext *context = self.managedObjectContext;
    NSPersistentStoreCoordinator *coordinator = context.persistentStoreCoordinator;
    NSPersistentStore *store = coordinator.persistentStores.firstObject;
    if (store == nil) {
        if (![self configurePersistentStoreCoordinatorForURL:absoluteURL ofType:typeName modelConfiguration:nil storeOptions:nil error:error]) return NO;
    } else if (![store.URL isEqual:absoluteURL]) {
        NSString *storeType = [self persistentStoreTypeForFileType:typeName];
        if (saveOperation == NSSaveToOperation || saveOperation == NSAutosaveElsewhereOperation) {
            // A copy: the store stays where it is.
            if (![context save:error]) return NO;
            NSPersistentStoreCoordinator *copier = [[NSClassFromString(@"NSPersistentStoreCoordinator") alloc] initWithManagedObjectModel:coordinator.managedObjectModel];
            NSPersistentStore *source = [copier addPersistentStoreWithType:store.type configuration:nil URL:store.URL options:nil error:error];
            return source != nil && [copier migratePersistentStore:source toURL:absoluteURL options:nil withType:storeType error:error] != nil;
        }
        if ([coordinator migratePersistentStore:store toURL:absoluteURL options:nil withType:storeType error:error] == nil) return NO;
    }
    return [context save:error];
}

- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)error {
    return [self configurePersistentStoreCoordinatorForURL:absoluteURL ofType:typeName modelConfiguration:nil storeOptions:nil error:error];
}

- (BOOL)revertToContentsOfURL:(NSURL *)inAbsoluteURL ofType:(NSString *)inTypeName error:(NSError **)outError {
    NSManagedObjectContext *context = self.managedObjectContext;
    [context reset];
    for (NSPersistentStore *store in context.persistentStoreCoordinator.persistentStores) {
        [context.persistentStoreCoordinator removePersistentStore:store error:NULL];
    }
    if (![self readFromURL:inAbsoluteURL ofType:inTypeName error:outError]) return NO;
    [self updateChangeCount:NSChangeCleared];
    return YES;
}

@end

@implementation NSPersistentDocument (NSDeprecated)

- (BOOL)configurePersistentStoreCoordinatorForURL:(null_unspecified NSURL *)url ofType:(null_unspecified NSString *)fileType error:(NSError **)error {
    return [self configurePersistentStoreCoordinatorForURL:url ofType:fileType modelConfiguration:nil storeOptions:nil error:error];
}

@end

NS_ASSUME_NONNULL_END
#endif
