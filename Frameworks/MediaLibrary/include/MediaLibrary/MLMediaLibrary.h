#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MLMediaSource;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.15))
@interface MLMediaLibrary : NSObject
- (nonnull instancetype)initWithOptions:(nonnull NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSDictionary<NSString *,MLMediaSource *> *mediaSources API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@end

API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourcePhotosIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceiPhotoIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceiTunesIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceApertureIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceiMovieIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceFinalCutIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceGarageBandIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceLogicIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourcePhotoBoothIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceCustomFoldersIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceMoviesFolderIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaSourceAppDefinedFoldersIdentifier;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadSourceTypesKey;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadIncludeSourcesKey;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadExcludeSourcesKey;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadFoldersKey;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadAppleLoops;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadMoviesFolder;
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaLoadAppFoldersKey;

#ifdef __cplusplus
}
#endif
