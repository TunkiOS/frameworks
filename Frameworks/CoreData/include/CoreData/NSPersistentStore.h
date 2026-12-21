#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSString.h>
#import <Foundation/NSError.h>
#import <Foundation/NSURL.h>
#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSManagedObjectID;
@class NSManagedObjectModel;
@class NSManagedObjectContext;
@class NSPersistentStore;
@class NSPersistentStoreRequest;
@class NSPersistentStoreCoordinator;

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
@class NSCoreDataCoreSpotlightDelegate;
#endif

/// Abstract base of every store a coordinator manages: it holds a store's location, options and metadata.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSPersistentStore : NSObject {
}

/// Reads the metadata dictionary of the store file at a location, or nil with an error.
+ (nullable NSDictionary<NSString *, id> *)metadataForPersistentStoreWithURL:(NSURL *)url error:(NSError **)error;

/// Writes a metadata dictionary into the store file at a location; NO with an error on failure.
+ (BOOL)setMetadata:(nullable NSDictionary<NSString *, id> *)metadata forPersistentStoreWithURL:(NSURL*)url error:(NSError **)error NS_SWIFT_NAME(setMetadata(_:forPersistentStoreAt:));

/// The class that migrates stores of this kind.
+ (Class)migrationManagerClass API_AVAILABLE(macosx(10.6),ios(3.0));

/// Creates a store for a coordinator, a model configuration, a location and options.
- (instancetype)initWithPersistentStoreCoordinator:(nullable NSPersistentStoreCoordinator *)root configurationName:(nullable NSString *)name URL:(NSURL *)url options:(nullable NSDictionary *)options NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(persistentStoreCoordinator:configurationName:at:options:));
/// Not available: a store needs a location.
- (instancetype)init NS_UNAVAILABLE;

/// Reads the store's metadata; subclasses override it, returning NO with an error on failure.
-(BOOL)loadMetadata:(NSError **)error;

/// The coordinator the store belongs to.
@property (nullable, nonatomic, readonly, weak) NSPersistentStoreCoordinator *persistentStoreCoordinator;

/// The name of the model configuration the store holds.
@property (readonly, copy) NSString *configurationName;
/// The options the store was opened with.
@property (nullable, readonly, strong) NSDictionary *options;

/// Where the store lives.
@property (nullable, strong) NSURL *URL;

/// A unique string naming the store.
@property (null_resettable, copy) NSString *identifier;

/// The store type's name, such as the SQLite type.
@property (readonly, copy) NSString *type;

/// Whether changes may be saved to the store.
@property (getter=isReadOnly) BOOL readOnly;

/// The store's metadata dictionary.
@property (null_resettable, nonatomic, strong) NSDictionary<NSString *, id> *metadata;

/// Called after the store is added to a coordinator.
- (void)didAddToPersistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator;

/// Called before the store is removed from a coordinator.
- (void)willRemoveFromPersistentStoreCoordinator:(nullable NSPersistentStoreCoordinator *)coordinator;

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)

/// The Spotlight indexer attached to the store.
@property (nonatomic, readonly) NSCoreDataCoreSpotlightDelegate *coreSpotlightExporter API_AVAILABLE(macosx(10.13),ios(11.0)) API_UNAVAILABLE(tvos,watchos);
#endif

@end

NS_ASSUME_NONNULL_END
