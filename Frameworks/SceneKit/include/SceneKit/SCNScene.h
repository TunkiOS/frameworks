#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNSceneSource.h>
#import <SceneKit/SCNMaterialProperty.h>

@class NSImage;
@class SCNNode;
@class SCNPhysicsWorld;
@protocol SCNSceneExportDelegate;
typedef void (^SCNSceneExportProgressHandler)(float, NSError * _Nullable __strong, BOOL * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const SCNSceneExportDestinationURL API_AVAILABLE(macos(10.9));
typedef NSString *SCNSceneAttribute __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneStartTimeAttributeKey;
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneEndTimeAttributeKey;
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneFrameRateAttributeKey;
__attribute__((visibility("default"))) extern const SCNSceneAttribute SCNSceneUpAxisAttributeKey API_AVAILABLE(macos(10.10));

__attribute__((visibility("default")))
@interface SCNScene : NSObject <NSSecureCoding>
+ (nonnull instancetype)scene;
@property (readonly, nonatomic) SCNNode * _Nonnull rootNode;
@property (readonly, nonatomic) SCNPhysicsWorld *physicsWorld API_AVAILABLE(macos(10.10));
- (nullable id)attributeForKey:(nonnull NSString *)key;
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key;
@property (readonly, nonatomic) SCNMaterialProperty *background API_AVAILABLE(macos(10.9));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull lightingEnvironment API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name API_AVAILABLE(macos(10.9));
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options API_AVAILABLE(macos(10.10));
+ (nullable instancetype)sceneWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
- (BOOL)writeToURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,id> *)options delegate:(nullable id<SCNSceneExportDelegate>)delegate progressHandler:(nullable SCNSceneExportProgressHandler)progressHandler API_AVAILABLE(macos(10.9), ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CGFloat fogStartDistance API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat fogEndDistance API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat fogDensityExponent API_AVAILABLE(macos(10.10));
@property (retain, nonatomic) id fogColor API_AVAILABLE(macos(10.10));
@property (nonatomic) BOOL wantsScreenSpaceReflection API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) NSInteger screenSpaceReflectionSampleCount API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat screenSpaceReflectionMaximumDistance API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat screenSpaceReflectionStride API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (getter=isPaused, nonatomic) BOOL paused API_AVAILABLE(macos(10.10));
@end

API_AVAILABLE(ios(10.0), macos(10.9), tvos(10.0)) API_UNAVAILABLE(watchos)
@protocol SCNSceneExportDelegate <NSObject>
@optional
- (nullable NSURL *)writeImage:(nonnull NSImage *)image withSceneDocumentURL:(nonnull NSURL *)documentURL originalImageURL:(nullable NSURL *)originalImageURL API_AVAILABLE(macos(10.9), ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);
@end

// The names these had before.
#define SCNSceneAttributeStartTime SCNSceneStartTimeAttributeKey
#define SCNSceneAttributeEndTime SCNSceneEndTimeAttributeKey
#define SCNSceneAttributeFrameRate SCNSceneFrameRateAttributeKey
#define SCNSceneAttributeUpAxis SCNSceneUpAxisAttributeKey

#ifdef __cplusplus
}
#endif
