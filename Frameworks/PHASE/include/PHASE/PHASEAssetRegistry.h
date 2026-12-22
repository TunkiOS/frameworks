#pragma once
#include <os/availability.h>
#import <CoreAudioTypes/CoreAudioTypes.h>
#import <AVFAudio/AVAudioFormat.h>
#import <PHASE/PHASESoundEventNodes.h>
#import <PHASE/PHASETypes.h>

@class PHASEMetaParameter;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEAsset : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) NSString * _Nonnull identifier;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESoundAsset : PHASEAsset
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSData *data;
@property (readonly) PHASEAssetType type;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESoundEventNodeAsset : PHASEAsset
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGlobalMetaParameterAsset : PHASEAsset
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEAssetRegistry : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable PHASEGlobalMetaParameterAsset *)registerGlobalMetaParameter:(nonnull PHASEMetaParameterDefinition *)metaParameterDefinition error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("registerGlobalMetaParameter(metaParameterDefinition:)")));
- (nullable PHASESoundEventNodeAsset *)registerSoundEventAssetWithRootNode:(nonnull PHASESoundEventNodeDefinition *)rootNode identifier:(nullable NSString *)identifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("registerSoundEventAsset(rootNode:identifier:)")));
- (nullable PHASESoundAsset *)registerSoundAssetAtURL:(nonnull NSURL *)url identifier:(nullable NSString *)identifier assetType:(PHASEAssetType)assetType channelLayout:(nullable AVAudioChannelLayout *)channelLayout normalizationMode:(PHASENormalizationMode)normalizationMode error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("registerSoundAsset(url:identifier:assetType:channelLayout:normalizationMode:)")));
- (nullable PHASESoundAsset *)registerSoundAssetWithData:(nonnull NSData *)data identifier:(nullable NSString *)identifier format:(nonnull AVAudioFormat *)format normalizationMode:(PHASENormalizationMode)normalizationMode error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("registerSoundAsset(data:identifier:format:normalizationMode:)")));
- (void)unregisterAssetWithIdentifier:(nonnull NSString *)identifier completion:(void (^ _Nullable)(bool))handler __attribute__((swift_name("unregisterAsset(identifier:completion:)")));
- (nullable PHASEAsset *)assetForIdentifier:(nonnull NSString *)identifier;
@property (readonly, copy, atomic) NSDictionary<NSString *,PHASEMetaParameter *> * _Nonnull globalMetaParameters;
@end

#ifdef __cplusplus
}
#endif
