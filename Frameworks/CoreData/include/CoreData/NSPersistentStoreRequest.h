#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentStore;

/// The kind of work a store request asks for.
typedef NS_ENUM(NSUInteger, NSPersistentStoreRequestType) {
    /// Reads objects or values.
    NSFetchRequestType = 1,
    /// Writes a context's changes.
    NSSaveRequestType,
    /// Inserts many objects straight into the store.
    NSBatchInsertRequestType API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0)) = 5,
    /// Changes properties of many objects straight in the store.
    NSBatchUpdateRequestType API_AVAILABLE(macosx(10.10), ios(8.0)) = 6,
    /// Deletes many objects straight from the store.
    NSBatchDeleteRequestType API_AVAILABLE(macosx(10.11), ios(9.0)) = 7
};

/// Abstract base of the requests a coordinator passes to its stores.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSPersistentStoreRequest : NSObject <NSCopying> {
}

/// The stores the request is limited to, or nil for all of them.
@property (nullable, nonatomic, strong) NSArray<NSPersistentStore *> *affectedStores;

/// The kind of request.
@property (readonly) NSPersistentStoreRequestType requestType;

@end

NS_ASSUME_NONNULL_END
