#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKReleaseState.h>
#import <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something to reach.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKAchievementDescription : NSObject <NSCoding, NSSecureCoding>
/// Fetches everything that there is to reach.
+ (void)loadAchievementDescriptionsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// What tells it from others.
@property (readonly, copy, atomic, nullable) NSString *identifier;
/// What several games of a developer share it by.
@property (readonly, retain, nonatomic, nullable) NSString *groupIdentifier API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// The title.
@property (readonly, copy, atomic, nullable) NSString *title;
/// What to say once it was reached.
@property (readonly, copy, atomic, nullable) NSString *achievedDescription;
/// What to say before.
@property (readonly, copy, atomic, nullable) NSString *unachievedDescription;
/// How many points it gives.
@property (readonly, assign, atomic) NSInteger maximumPoints;
/// Whether players can't see it before they have reached it.
@property (readonly, getter=isHidden, assign, atomic) BOOL hidden;
/// Whether it can be reached again.
@property (readonly, getter=isReplayable, assign, nonatomic) BOOL replayable API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// How many players have reached it, in percent, or nil.
@property (readonly, copy, nullable) NSNumber *rarityPercent __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
/// Whether everyone can see it.
@property (readonly, assign, nonatomic) GKReleaseState releaseState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4), visionos(2.4));
/// The activity that belongs to it.
@property (readonly, copy, nonatomic) NSString * _Nonnull activityIdentifier API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What to start that activity with.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,NSString *> * _Nonnull activityProperties API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

/// Images of something to reach.
@interface GKAchievementDescription(UI)
#if TARGET_OS_OSX
/// The image, if it was fetched.
@property (readonly, retain, atomic, nullable) NSImage *image API_DEPRECATED("No longer supported.", macos(10.8, 14.2));
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler;
/// The image for something that wasn't reached yet.
+ (nonnull NSImage *)incompleteAchievementImage;
/// The image for something that was reached and has none of its own.
+ (nonnull NSImage *)placeholderCompletedAchievementImage;
#else
/// The image, if it was fetched.
@property (readonly, retain, atomic, nullable) UIImage *image API_DEPRECATED("No longer supported.", macos(10.8, 14.2));
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler;
/// The image for something that wasn't reached yet.
+ (nonnull UIImage *)incompleteAchievementImage;
/// The image for something that was reached and has none of its own.
+ (nonnull UIImage *)placeholderCompletedAchievementImage;
#endif
@end

#ifdef __cplusplus
}
#endif
