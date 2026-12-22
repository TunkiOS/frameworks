#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKBasePlayer.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKError.h>

@class GKPlayerInternal;
@class GKGame;
@class GKLocalPlayer;
@class UIImage;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const GKPlayerIDNoLongerAvailable API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKPlayer : GKBasePlayer
- (BOOL)scopedIDsArePersistent API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
@property (readonly, retain, atomic, nonnull) NSString *gamePlayerID API_AVAILABLE(ios(12.4), macos(10.14.6), tvos(12.4)) API_UNAVAILABLE(watchos);
@property (readonly, retain, atomic, nonnull) NSString *teamPlayerID API_AVAILABLE(ios(12.4), macos(10.14.6), tvos(12.4)) API_UNAVAILABLE(watchos);
@property (readonly, atomic, nonnull) NSString *displayName API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, copy, atomic, nonnull) NSString *alias;
+ (nonnull instancetype)anonymousGuestPlayerWithIdentifier:(nonnull NSString *)guestIdentifier API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, atomic, nullable) NSString *guestIdentifier API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, atomic) BOOL isInvitable API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((enum_extensibility(open))) GKPhotoSize : NSInteger;
typedef enum GKPhotoSize GKPhotoSize;

enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) GKPhotoSize : NSInteger {
    GKPhotoSizeSmall = 0,
    GKPhotoSizeNormal
};

@interface GKPlayer(UI)
#if TARGET_OS_OSX
- (void)loadPhotoForSize:(GKPhotoSize)size withCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
#else
- (void)loadPhotoForSize:(GKPhotoSize)size withCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
#endif
@end

__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSNotificationName _Nonnull GKPlayerDidChangeNotificationName API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));

@interface GKPlayer(Deprecated)
@property (readonly, atomic) BOOL isFriend API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@property (readonly, retain, atomic, nonnull) NSString *playerID API_DEPRECATED("No longer supported.", ios(4.1, 13.0), macos(10.8, 10.15), tvos(9.0, 13.0));
+ (void)loadPlayersForIdentifiers:(nonnull NSArray<NSString *> *)identifiers withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", ios(4.1, 14.5), tvos(9.0, 14.5), macos(10.8, 11.3), watchos(3.0, 7.4));
@end

#ifdef __cplusplus
}
#endif
