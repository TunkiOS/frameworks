#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKLocalPlayer.h>
#import <GameKit/GKSavedGameListener.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A saved game.
API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos)
@interface GKSavedGame : NSObject <NSCopying>
/// Its name.
@property (readonly, atomic, nullable) NSString *name;
/// The device it was saved on.
@property (readonly, atomic, nullable) NSString *deviceName;
/// When it was saved.
@property (readonly, atomic, nullable) NSDate *modificationDate;
/// Fetches its data.
- (void)loadDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable __strong, NSError * _Nullable))handler;
@end

/// The player's saved games.
API_UNAVAILABLE(tvos, watchos)
@interface GKLocalPlayer(GKSavedGame) <GKSavedGameListener>
/// Fetches all of them.
- (void)fetchSavedGamesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
/// Saves one, over the one with the same name.
- (void)saveGameData:(nonnull NSData *)data withName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(GKSavedGame * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
/// Deletes those with a name.
- (void)deleteSavedGamesWithName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
/// Puts one in place of several with the same name.
- (void)resolveConflictingSavedGames:(nonnull NSArray<GKSavedGame *> *)conflictingSavedGames withData:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
