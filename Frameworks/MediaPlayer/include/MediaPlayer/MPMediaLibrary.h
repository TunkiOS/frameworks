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

enum API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaLibraryAuthorizationStatus : NSInteger {
    MPMediaLibraryAuthorizationStatusNotDetermined = 0,
    MPMediaLibraryAuthorizationStatusDenied,
    MPMediaLibraryAuthorizationStatusRestricted,
    MPMediaLibraryAuthorizationStatusAuthorized
};

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaLibrary : NSObject <NSSecureCoding>
+ (nonnull MPMediaLibrary *)defaultMediaLibrary;
@property (readonly, nonatomic) NSDate * _Nonnull lastModifiedDate;
- (void)beginGeneratingLibraryChangeNotifications;
- (void)endGeneratingLibraryChangeNotifications;
+ (MPMediaLibraryAuthorizationStatus)authorizationStatus API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
+ (void)requestAuthorization:(nonnull void (^)(MPMediaLibraryAuthorizationStatus))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
- (void)addItemWithProductID:(nonnull NSString *)productID completionHandler:(nullable void (^)(NSArray<__kindof MPMediaEntity *> * _Nonnull __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
- (void)getPlaylistWithUUID:(nonnull NSUUID *)uuid creationMetadata:(nullable MPMediaPlaylistCreationMetadata *)creationMetadata completionHandler:(nonnull void (^)(MPMediaPlaylist * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default")));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaLibraryDidChangeNotification API_UNAVAILABLE(tvos, watchos, macos);

#ifdef __cplusplus
}
#endif
