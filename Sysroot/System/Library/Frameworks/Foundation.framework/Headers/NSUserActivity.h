/* What a person was doing, to go on with it on another device or to find it
 * again. See NSUserActivity in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_USERACTIVITY_H
#define _SYSROOT_NS_USERACTIVITY_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDate, NSDictionary, NSError, NSInputStream, NSOutputStream, NSSet<ObjectType>, NSString, NSURL;
@protocol NSUserActivityDelegate;

NS_ASSUME_NONNULL_BEGIN

/* The app's own name for an activity it may want deleted. */
typedef NSString *NSUserActivityPersistentIdentifier NS_SWIFT_BRIDGED_TYPEDEF;

/* Reading a web page: what an app that takes over a link is given. */
FOUNDATION_EXPORT NSString *const NSUserActivityTypeBrowsingWeb;

FOUNDATION_EXPORT
@interface NSUserActivity : NSObject

/* The type is one of those the app lists in its Info.plist. */
- (instancetype)initWithActivityType:(NSString *)type NS_DESIGNATED_INITIALIZER;
- (instancetype)init;
@property (readonly, copy) NSString *activityType;
@property (nullable, copy) NSString *title;

/* What is needed to go on, which should be little. */
@property (nullable, copy) NSDictionary *userInfo;
- (void)addUserInfoEntriesFromDictionary:(NSDictionary *)entries;
@property (nullable, copy) NSSet<NSString *> *requiredUserInfoKeys;
@property BOOL needsSave;
@property (nullable, weak) id<NSUserActivityDelegate> delegate;

/* The page to open where the app is not, and where that page came from. */
@property (nullable, copy) NSURL *webpageURL;
@property (nullable, copy) NSURL *referrerURL;

/* The one the person is at now. */
- (void)becomeCurrent;
- (void)resignCurrent;
- (void)invalidate;
@property (nullable, copy) NSDate *expirationDate;

/* What the system may use it for. */
@property (getter=isEligibleForHandoff) BOOL eligibleForHandoff;
@property (getter=isEligibleForSearch) BOOL eligibleForSearch;
@property (getter=isEligibleForPublicIndexing) BOOL eligibleForPublicIndexing;
@property (copy) NSSet<NSString *> *keywords;
@property (nullable, copy) NSString *targetContentIdentifier;

/* Streams between the device that had the activity and the one that has. */
@property BOOL supportsContinuationStreams;
- (void)getContinuationStreamsWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSInputStream *_Nullable input, NSOutputStream *_Nullable output, NSError *_Nullable error))done;

/* Forgetting activities that were donated. */
@property (nullable, copy) NSUserActivityPersistentIdentifier persistentIdentifier;
+ (void)deleteSavedUserActivitiesWithPersistentIdentifiers:(NSArray<NSUserActivityPersistentIdentifier> *)identifiers
                                         completionHandler:(void (NS_SWIFT_SENDABLE ^)(void))done;
+ (void)deleteAllSavedUserActivitiesWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(void))done;

@end

/* Told before the activity is saved, and when another device takes it. */
@protocol NSUserActivityDelegate <NSObject>
@optional
- (void)userActivityWillSave:(NSUserActivity *)activity;
- (void)userActivityWasContinued:(NSUserActivity *)activity;
- (void)userActivity:(NSUserActivity *)activity
    didReceiveInputStream:(NSInputStream *)input
             outputStream:(NSOutputStream *)output;
@end

NS_ASSUME_NONNULL_END

#endif
