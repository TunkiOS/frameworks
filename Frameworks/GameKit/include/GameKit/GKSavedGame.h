#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKLocalPlayer.h>
#import <GameKit/GKSavedGameListener.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos)
@interface GKSavedGame : NSObject <NSCopying>
@property (readonly, atomic, nullable) NSString *name;
@property (readonly, atomic, nullable) NSString *deviceName;
@property (readonly, atomic, nullable) NSDate *modificationDate;
- (void)loadDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable __strong, NSError * _Nullable))handler;
@end

API_UNAVAILABLE(tvos, watchos)
@interface GKLocalPlayer(GKSavedGame) <GKSavedGameListener>
- (void)fetchSavedGamesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
- (void)saveGameData:(nonnull NSData *)data withName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(GKSavedGame * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
- (void)deleteSavedGamesWithName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
- (void)resolveConflictingSavedGames:(nonnull NSArray<GKSavedGame *> *)conflictingSavedGames withData:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.10), ios(8.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
