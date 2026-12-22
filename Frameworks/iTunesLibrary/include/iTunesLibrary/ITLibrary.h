#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

@class ITLibMediaItem;
@class ITLibPlaylist;
@class ITLibArtwork;
@class ITLibLibraryData;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ITLibExportFeature : NSUInteger;
typedef enum ITLibExportFeature ITLibExportFeature;

enum API_UNAVAILABLE(ios) ITLibExportFeature : NSUInteger {
    ITLibExportFeatureNone = 0
};
enum __attribute__((enum_extensibility(open))) ITLibInitOptions : NSUInteger;
typedef enum ITLibInitOptions ITLibInitOptions;

enum API_UNAVAILABLE(ios) ITLibInitOptions : NSUInteger {
    ITLibInitOptionNone = 0,
    ITLibInitOptionLazyLoadData = 1
};
__attribute__((visibility("default"))) extern const NSNotificationName ITLibraryDidChangeNotification API_AVAILABLE(macos(13.0));

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibrary : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull applicationVersion;
@property (readonly, assign, nonatomic) ITLibExportFeature features;
@property (readonly, assign, nonatomic) NSUInteger apiMajorVersion;
@property (readonly, assign, nonatomic) NSUInteger apiMinorVersion;
@property (readonly, copy, nonatomic, nullable) NSURL *mediaFolderLocation API_UNAVAILABLE(ios);
@property (readonly, copy, nonatomic, nullable) NSURL *musicFolderLocation;
@property (readonly, getter=shouldShowContentRating, assign, nonatomic) BOOL showContentRating;
@property (readonly, retain, nonatomic) NSArray<ITLibMediaItem *> * _Nonnull allMediaItems;
@property (readonly, retain, nonatomic) NSArray<ITLibPlaylist *> * _Nonnull allPlaylists;
+ (nullable instancetype)libraryWithAPIVersion:(nonnull NSString *)requestedAPIVersion error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)libraryWithAPIVersion:(nonnull NSString *)requestedAPIVersion options:(ITLibInitOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14));
- (nullable instancetype)initWithAPIVersion:(nonnull NSString *)requestedAPIVersion error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithAPIVersion:(nonnull NSString *)requestedAPIVersion options:(ITLibInitOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14)) __attribute__((objc_designated_initializer));
- (nullable ITLibArtwork *)artworkForMediaFile:(nonnull NSURL *)mediaFileURL;
- (BOOL)reloadData;
- (void)unloadData API_AVAILABLE(macos(10.14));
@end

#ifdef __cplusplus
}
#endif
