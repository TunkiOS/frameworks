#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds files that others name.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLAssetResolver <NSObject>
/// Whether it can find a file.
- (BOOL)canResolveAssetNamed:(nonnull NSString *)name;
/// Where a file is.
- (nonnull NSURL *)resolveAssetNamed:(nonnull NSString *)name;
@end

@class MDLAsset;

/// Finds files next to the one an asset was read from.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLRelativeAssetResolver : NSObject <MDLAssetResolver>
/// Makes one for an asset.
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset;
/// The asset.
@property (readwrite, nonatomic, weak) MDLAsset * _Nullable asset;
@end

/// Finds files in a folder.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLPathAssetResolver : NSObject <MDLAssetResolver>
/// Makes one for a folder.
- (nonnull instancetype)initWithPath:(nonnull NSString *)path;
/// Where it looks.
@property (readwrite, copy, nonatomic) NSString * _Nonnull path;
@end

/// Finds files in a bundle.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLBundleAssetResolver : NSObject <MDLAssetResolver>
/// Makes one for a bundle.
- (nonnull instancetype)initWithBundle:(nonnull NSString *)path;
/// Where the bundle is.
@property (readwrite, copy, nonatomic) NSString * _Nonnull path;
@end

#ifdef __cplusplus
}
#endif
