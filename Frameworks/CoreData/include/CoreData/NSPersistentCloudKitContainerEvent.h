#pragma once
#import <Foundation/NSUUID.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSString.h>
#import <Foundation/NSNotification.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The kind of work a CloudKit container event reports.
typedef NS_ENUM(NSInteger, NSPersistentCloudKitContainerEventType) {
    /// Preparing the store and the CloudKit zone.
    NSPersistentCloudKitContainerEventTypeSetup,
    /// Bringing changes down from CloudKit.
    NSPersistentCloudKitContainerEventTypeImport,
    /// Sending local changes up to CloudKit.
    NSPersistentCloudKitContainerEventTypeExport
} API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0)) NS_SWIFT_NAME(NSPersistentCloudKitContainer.EventType);

/// Posted when a CloudKit container starts or finishes a piece of work.
COREDATA_EXTERN NSNotificationName const NSPersistentCloudKitContainerEventChangedNotification API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0)) NS_SWIFT_NAME(NSPersistentCloudKitContainer.eventChangedNotification);
/// Key of the event in that notification's user info.
COREDATA_EXTERN NSString * const NSPersistentCloudKitContainerEventUserInfoKey API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0)) NS_SWIFT_NAME(NSPersistentCloudKitContainer.eventNotificationUserInfoKey);

/// A record of one piece of a CloudKit container's mirroring work.
API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0))
NS_SWIFT_NAME(NSPersistentCloudKitContainer.Event)
NS_SWIFT_SENDABLE
@interface NSPersistentCloudKitContainerEvent : NSObject<NSCopying>
/// The event's unique identifier.
@property(nonatomic, strong, readonly) NSUUID *identifier;
/// The identifier of the store the work was for.
@property(nonatomic, strong, readonly) NSString *storeIdentifier;
/// The kind of work.
@property(nonatomic, readonly) NSPersistentCloudKitContainerEventType type;
/// When the work began.
@property(nonatomic, strong, readonly) NSDate *startDate;
/// When the work ended, or nil while it runs.
@property(nonatomic, strong, nullable, readonly) NSDate *endDate;
/// Whether the work finished without error.
@property(nonatomic, assign, readonly) BOOL succeeded;
/// Why the work failed, if it did.
@property(nonatomic, strong, nullable, readonly) NSError *error;

/// Not available; events are made by the container.
+ (instancetype)new NS_UNAVAILABLE;
/// Not available; events are made by the container.
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
