#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSError.h>
#import <CoreData/NSManagedObjectContext.h>
#import <CoreData/NSPersistentStoreCoordinator.h>
#import <CoreData/NSManagedObjectModel.h>
#import <CoreData/NSPersistentStoreDescription.h>

@class NSURL;

NS_ASSUME_NONNULL_BEGIN

/// Bundles a model, a store coordinator and a main-queue context, and sets up the stores an app needs.
API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0)) NS_SWIFT_SENDABLE
@interface NSPersistentContainer : NSObject {
}

/// Creates a container whose model is the compiled model of that name in the app's bundles.
+ (instancetype)persistentContainerWithName:(NSString *)name;
/// Creates a container with the name and the given model.
+ (instancetype)persistentContainerWithName:(NSString *)name managedObjectModel:(NSManagedObjectModel *)model;

/// The container's name, which also names its default store file.
@property (copy, readonly) NSString *name;
/// The context on the main queue, for use by the user interface.
@property (strong, readonly) NSManagedObjectContext *viewContext;
/// The model the container's stores use.
@property (strong, readonly) NSManagedObjectModel *managedObjectModel;
/// The coordinator that manages the container's stores.
@property (strong, readonly) NSPersistentStoreCoordinator *persistentStoreCoordinator;
/// Descriptions of the stores the container loads.
@property (copy) NSArray<NSPersistentStoreDescription *> *persistentStoreDescriptions;

/// Creates a container whose model is the compiled model of that name in the app's bundles.
- (instancetype)initWithName:(NSString *)name;

/// Creates a container with the name and the given model.
- (instancetype)initWithName:(NSString *)name managedObjectModel:(NSManagedObjectModel *)model NS_DESIGNATED_INITIALIZER;

/// Adds every described store to the coordinator, calling the block once for each with its result.
- (void)loadPersistentStoresWithCompletionHandler:(void (^)(NSPersistentStoreDescription *, NSError * _Nullable))block NS_SWIFT_DISABLE_ASYNC;

/// Makes a new private-queue context attached to the container's coordinator.
- (NSManagedObjectContext *)newBackgroundContext NS_RETURNS_RETAINED;
/// Runs the block on a new private-queue context.
- (void)performBackgroundTask:(void (^NS_SWIFT_SENDABLE)(NSManagedObjectContext *))block;

@end

// Declared apart from the class's main interface because the framework's Swift interface also
// names a class property `defaultDirectoryURL`, which a Swift implementation of this method would
// collide with. The method belongs to the same class and has the same selector and type.
/// Where containers keep their stores.
@interface NSPersistentContainer (NSDefaultDirectory)

/// The directory in which containers put their stores by default.
+ (NSURL *)defaultDirectoryURL;

@end

NS_ASSUME_NONNULL_END
