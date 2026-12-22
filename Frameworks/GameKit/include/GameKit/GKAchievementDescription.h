#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKReleaseState.h>
#import <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKAchievementDescription : NSObject <NSCoding, NSSecureCoding>
+ (void)loadAchievementDescriptionsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler;
@property (readonly, copy, atomic, nullable) NSString *identifier;
@property (readonly, retain, nonatomic, nullable) NSString *groupIdentifier API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, copy, atomic, nullable) NSString *title;
@property (readonly, copy, atomic, nullable) NSString *achievedDescription;
@property (readonly, copy, atomic, nullable) NSString *unachievedDescription;
@property (readonly, assign, atomic) NSInteger maximumPoints;
@property (readonly, getter=isHidden, assign, atomic) BOOL hidden;
@property (readonly, getter=isReplayable, assign, nonatomic) BOOL replayable API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, copy, nullable) NSNumber *rarityPercent __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, assign, nonatomic) GKReleaseState releaseState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4), visionos(2.4));
@property (readonly, copy, nonatomic) NSString * _Nonnull activityIdentifier API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,NSString *> * _Nonnull activityProperties API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

@interface GKAchievementDescription(UI)
#if TARGET_OS_OSX
@property (readonly, retain, atomic, nullable) NSImage *image API_DEPRECATED("No longer supported.", macos(10.8, 14.2));
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (nonnull NSImage *)incompleteAchievementImage;
+ (nonnull NSImage *)placeholderCompletedAchievementImage;
#else
@property (readonly, retain, atomic, nullable) UIImage *image API_DEPRECATED("No longer supported.", macos(10.8, 14.2));
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (nonnull UIImage *)incompleteAchievementImage;
+ (nonnull UIImage *)placeholderCompletedAchievementImage;
#endif
@end

#ifdef __cplusplus
}
#endif
