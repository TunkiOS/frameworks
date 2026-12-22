#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPMediaEntity;
@class MPMediaQuery;
@class MPMediaPlaylist;
@class MPMediaPlaylistCreationMetadata;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPMediaLibraryAuthorizationStatus : NSInteger;
typedef enum MPMediaLibraryAuthorizationStatus MPMediaLibraryAuthorizationStatus;

/// Whether the program may use the library.
enum API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaLibraryAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    MPMediaLibraryAuthorizationStatusNotDetermined = 0,
    /// The user said no.
    MPMediaLibraryAuthorizationStatusDenied,
    /// The user can't allow it.
    MPMediaLibraryAuthorizationStatusRestricted,
    /// The user said yes.
    MPMediaLibraryAuthorizationStatusAuthorized
};

/// The user's songs, episodes and movies.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaLibrary : NSObject <NSSecureCoding>
/// The library.
+ (nonnull MPMediaLibrary *)defaultMediaLibrary;
/// When it last changed.
@property (readonly, nonatomic) NSDate * _Nonnull lastModifiedDate;
/// Starts to tell of changes. Each call needs one that ends it.
- (void)beginGeneratingLibraryChangeNotifications;
/// Stops telling of changes.
- (void)endGeneratingLibraryChangeNotifications;
/// Whether the program may use it.
+ (MPMediaLibraryAuthorizationStatus)authorizationStatus API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
/// Asks the user, unless that was done before.
+ (void)requestAuthorization:(nonnull void (^)(MPMediaLibraryAuthorizationStatus))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
/// Adds something from the store.
- (void)addItemWithProductID:(nonnull NSString *)productID completionHandler:(nullable void (^)(NSArray<__kindof MPMediaEntity *> * _Nonnull __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
/// Finds the program's playlist with an identifier, or makes it.
- (void)getPlaylistWithUUID:(nonnull NSUUID *)uuid creationMetadata:(nullable MPMediaPlaylistCreationMetadata *)creationMetadata completionHandler:(nonnull void (^)(MPMediaPlaylist * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
@end

/// The library has changed.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaLibraryDidChangeNotification API_UNAVAILABLE(tvos, watchos, macos);

#ifdef __cplusplus
}
#endif
