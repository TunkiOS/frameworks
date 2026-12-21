#pragma once
#import <Foundation/NSObject.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentStore;
@class NSEntityDescription;
@class NSURL;

/// An immutable, thread-safe identifier for one managed object, valid across contexts.
API_AVAILABLE(macosx(10.4),ios(3.0)) NS_SWIFT_SENDABLE
@interface NSManagedObjectID : NSObject <NSCopying> {
}

/// The entity of the object this identifier names.
@property (readonly, strong) NSEntityDescription *entity;
/// The store that holds the object, or nil while the identifier is not yet assigned to one.
@property (nullable, readonly, weak) NSPersistentStore *persistentStore;

/// Whether the identifier is a temporary one, given to an object that has not been saved yet.
@property (getter=isTemporaryID, readonly) BOOL temporaryID;

/// A URL that names the object and can be turned back into an identifier by a coordinator.
- (NSURL *)URIRepresentation;

@end

NS_ASSUME_NONNULL_END
