#pragma once
#include <os/availability.h>
#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@class ISyncClient;
@class ISyncSession;
@class ISyncChange;
@protocol NSPersistentStoreCoordinatorSyncing;

@interface NSPersistentStoreCoordinator(CoreDataSync)
- (BOOL)syncWithClient:(ISyncClient *)client inBackground:(BOOL)flag handler:(id<NSPersistentStoreCoordinatorSyncing>)syncHandler error:(NSError * *)rError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setStoresFastSyncDetailsAtURL:(NSURL *)url forPersistentStore:(NSPersistentStore *)store API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

@protocol NSPersistentStoreCoordinatorSyncing <NSObject>
@optional
- (NSArray *)managedObjectContextsToMonitorWhenSyncingPersistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)managedObjectContextsToReloadAfterSyncingPersistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)persistentStoreCoordinatorShouldStartSyncing:(NSPersistentStoreCoordinator *)coordinator API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator willPushChangesInSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didPushChangesInSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator willPullChangesInSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didPullChangesInSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didFinishSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didCancelSyncSession:(ISyncSession *)session error:(NSError *)error API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDictionary *)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator willPushRecord:(NSDictionary *)record forManagedObject:(NSManagedObject *)managedObject inSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator willDeleteRecordWithIdentifier:(NSString *)identifier inSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncChange *)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator willApplyChange:(ISyncChange *)change toManagedObject:(NSManagedObject *)managedObject inSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didApplyChange:(ISyncChange *)change toManagedObject:(NSManagedObject *)managedObject inSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)persistentStoreCoordinator:(NSPersistentStoreCoordinator *)coordinator didCommitChanges:(NSDictionary *)changes inSyncSession:(ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end
