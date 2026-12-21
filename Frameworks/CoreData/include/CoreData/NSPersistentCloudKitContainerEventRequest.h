#pragma once
#import <CoreData/NSPersistentStoreRequest.h>
#import <CoreData/NSPersistentStoreResult.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentCloudKitContainerEvent;

/// A request that reads the CloudKit container events a store has recorded.
API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0))
@interface NSPersistentCloudKitContainerEventRequest : NSPersistentStoreRequest
/// What the request's result holds.
@property NSPersistentCloudKitContainerEventResultType resultType;

/// A request for the events after the date.
+ (nonnull instancetype)fetchEventsAfterDate:(NSDate *)date;
/// A request for the events after the event; all of them when nil.
+ (nonnull instancetype)fetchEventsAfterEvent:(nullable NSPersistentCloudKitContainerEvent *)event;

/// A request for the events that match a fetch request over events.
+ (nonnull instancetype)fetchEventsMatchingFetchRequest:(NSFetchRequest *)fetchRequest;

/// A fetch request over events, for narrowing an event request.
+ (NSFetchRequest *)fetchRequestForEvents;

@end

NS_ASSUME_NONNULL_END
