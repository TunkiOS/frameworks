#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>

NS_ASSUME_NONNULL_BEGIN

@class NSNotification;
@class NSPersistentHistoryToken;
@class NSPersistentHistoryChange;
@class NSEntityDescription;
@class NSFetchRequest;
@class NSManagedObjectContext;

/// The changes one save made to a store, as recorded in its persistent history.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSPersistentHistoryTransaction : NSObject <NSCopying>

/// The entity that describes history transactions in the context's store, or nil when the store keeps no history.
+ (nullable NSEntityDescription *)entityDescriptionWithContext:(NSManagedObjectContext *)context API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// The entity that describes history transactions.
@property (class,nullable,readonly) NSEntityDescription *entityDescription API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));
/// A fetch request over history transactions, for narrowing a history request.
@property (class,nullable,readonly) NSFetchRequest *fetchRequest API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// When the transaction was saved.
@property (readonly,copy) NSDate *timestamp;
/// The object changes the transaction made, or nil when they were not fetched.
@property (nullable,readonly,copy) NSArray<NSPersistentHistoryChange *>*changes;
/// The transaction's number in the store's history.
@property (readonly) int64_t transactionNumber;
/// The identifier of the store that was changed.
@property (readonly,copy) NSString *storeID;
/// The bundle identifier of the app that saved.
@property (readonly,copy) NSString *bundleID;
/// The identifier of the process that saved.
@property (readonly,copy) NSString *processID;
/// The name of the context that saved, if it had one.
@property (nullable,readonly,copy) NSString *contextName;
/// The author the saving context gave, if any.
@property (nullable,readonly,copy) NSString *author;
/// The token that marks this transaction in the history.
@property (readonly,strong) NSPersistentHistoryToken *token;

/// A notification listing the changed object identifiers, for merging into a context.
- (NSNotification *) objectIDNotification;

@end

NS_ASSUME_NONNULL_END
