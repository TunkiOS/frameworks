#pragma once
#import <Foundation/NSArray.h>

#if (!defined(__swift__) && (__has_include(<CloudKit/CKDatabase.h>)))
#import <CloudKit/CKDatabase.h>
#endif

NS_ASSUME_NONNULL_BEGIN

/// Settings that tie a store description to a CloudKit container.
API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0))
@interface NSPersistentCloudKitContainerOptions : NSObject

/// The identifier of the CloudKit container to mirror to.
@property(readonly, copy) NSString *containerIdentifier;

#if (!defined(__swift__) && (__has_include(<CloudKit/CKDatabase.h>)))
/// Which of the container's databases the store mirrors to.
@property(nonatomic) CKDatabaseScope databaseScope API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));
#else
/// Which of the container's databases the store mirrors to, as its raw value.
@property(nonatomic) NSInteger databaseScope API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0)) NS_REFINED_FOR_SWIFT;
#endif

/// Not available; options need a container identifier.
- (instancetype)init NS_UNAVAILABLE;
/// Creates options for the CloudKit container with the identifier.
- (instancetype)initWithContainerIdentifier:(NSString *)containerIdentifier NS_DESIGNATED_INITIALIZER;

@end

NS_ASSUME_NONNULL_END
