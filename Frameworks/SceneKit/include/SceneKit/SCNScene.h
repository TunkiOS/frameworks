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
/// Told how much is written, from 0 to 1; it can stop the rest.
typedef void (^SCNSceneExportProgressHandler)(float, NSError * _Nullable __strong, BOOL * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

/// Where the scene is being written.
__attribute__((visibility("default"))) extern NSString *const SCNSceneExportDestinationURL API_AVAILABLE(macos(10.9));
/// What a scene says of itself.
typedef NSString *SCNSceneAttribute __attribute__((swift_wrapper(enum)));
/// When its animations start.
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneStartTimeAttributeKey;
/// When its animations end.
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneEndTimeAttributeKey;
/// How many frames a second it was made with.
__attribute__((visibility("default"))) extern const SCNSceneAttribute _Nonnull SCNSceneFrameRateAttributeKey;
/// The way that is up.
__attribute__((visibility("default"))) extern const SCNSceneAttribute SCNSceneUpAxisAttributeKey API_AVAILABLE(macos(10.10));

/// Nodes with their forces and surroundings.
__attribute__((visibility("default")))
@interface SCNScene : NSObject <NSSecureCoding>
/// Makes an empty one.
+ (nonnull instancetype)scene;
/// The node all others are in.
@property (readonly, nonatomic) SCNNode * _Nonnull rootNode;
/// Its forces.
@property (readonly, nonatomic) SCNPhysicsWorld *physicsWorld API_AVAILABLE(macos(10.10));
/// What it says of itself under a key.
- (nullable id)attributeForKey:(nonnull NSString *)key;
/// Sets what it says of itself.
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key;
/// What is behind everything.
@property (readonly, nonatomic) SCNMaterialProperty *background API_AVAILABLE(macos(10.9));
/// The surroundings that shine on everything.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull lightingEnvironment API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// Reads one from a file of the main bundle.
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name API_AVAILABLE(macos(10.9));
/// Reads one from a file in a folder of the main bundle.
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options API_AVAILABLE(macos(10.10));
/// Reads one from a file.
+ (nullable instancetype)sceneWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error;
/// Writes it to a file, whose kind goes by its extension.
- (BOOL)writeToURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,id> *)options delegate:(nullable id<SCNSceneExportDelegate>)delegate progressHandler:(nullable SCNSceneExportProgressHandler)progressHandler API_AVAILABLE(macos(10.9), ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);
/// Where fog begins. The fog is kept, and not drawn.
@property (nonatomic) CGFloat fogStartDistance API_AVAILABLE(macos(10.10));
/// Where fog hides everything; 0 for no fog.
@property (nonatomic) CGFloat fogEndDistance API_AVAILABLE(macos(10.10));
/// How fast fog thickens in between.
@property (nonatomic) CGFloat fogDensityExponent API_AVAILABLE(macos(10.10));
/// The color of the fog.
@property (retain, nonatomic) id fogColor API_AVAILABLE(macos(10.10));
/// Whether surfaces mirror what is on the screen. It is kept, and not drawn.
@property (nonatomic) BOOL wantsScreenSpaceReflection API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How finely that is looked for.
@property (nonatomic) NSInteger screenSpaceReflectionSampleCount API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How far that is looked for.
@property (nonatomic) CGFloat screenSpaceReflectionMaximumDistance API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How many pixels each step of it goes.
@property (nonatomic) CGFloat screenSpaceReflectionStride API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether everything in it stands still.
@property (getter=isPaused, nonatomic) BOOL paused API_AVAILABLE(macos(10.10));
@end

/// Writes a scene's pictures.
API_AVAILABLE(ios(10.0), macos(10.9), tvos(10.0)) API_UNAVAILABLE(watchos)
@protocol SCNSceneExportDelegate <NSObject>
@optional
/// Writes a picture and gives where; none leaves it to the scene.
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
