#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLAssetResolver <NSObject>
- (BOOL)canResolveAssetNamed:(nonnull NSString *)name;
- (nonnull NSURL *)resolveAssetNamed:(nonnull NSString *)name;
@end

@class MDLAsset;

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLRelativeAssetResolver : NSObject <MDLAssetResolver>
- (nonnull instancetype)initWithAsset:(nonnull MDLAsset *)asset;
@property (readwrite, nonatomic, weak) MDLAsset * _Nullable asset;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLPathAssetResolver : NSObject <MDLAssetResolver>
- (nonnull instancetype)initWithPath:(nonnull NSString *)path;
@property (readwrite, copy, nonatomic) NSString * _Nonnull path;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLBundleAssetResolver : NSObject <MDLAssetResolver>
- (nonnull instancetype)initWithBundle:(nonnull NSString *)path;
@property (readwrite, copy, nonatomic) NSString * _Nonnull path;
@end

#ifdef __cplusplus
}
#endif
