#pragma once
#include <os/availability.h>
#import <SceneKit/SCNNode.h>

@class AVAudioNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNAudioSource : NSObject <NSCopying, NSSecureCoding>
- (nullable instancetype)initWithFileNamed:(nonnull NSString *)name;
- (nullable instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
+ (nullable instancetype)audioSourceNamed:(nonnull NSString *)fileName;
@property (getter=isPositional, nonatomic) BOOL positional;
@property (nonatomic) float volume;
@property (nonatomic) float rate;
@property (nonatomic) float reverbBlend;
@property (nonatomic) BOOL loops;
@property (nonatomic) BOOL shouldStream;
- (void)load;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNAudioPlayer : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithSource:(nonnull SCNAudioSource *)source __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAVAudioNode:(nonnull AVAudioNode *)audioNode __attribute__((objc_designated_initializer));
+ (nonnull instancetype)audioPlayerWithSource:(nonnull SCNAudioSource *)source;
+ (nonnull instancetype)audioPlayerWithAVAudioNode:(nonnull AVAudioNode *)audioNode;
@property (copy, nonatomic, nullable) void (^willStartPlayback)(void);
@property (copy, nonatomic, nullable) void (^didFinishPlayback)(void);
@property (readonly, nonatomic, nullable) AVAudioNode *audioNode;
@property (readonly, nonatomic, nullable) SCNAudioSource *audioSource;
@end

@interface SCNNode(SCNAudioSupport)
- (void)addAudioPlayer:(nonnull SCNAudioPlayer *)player API_AVAILABLE(macos(10.11), ios(9.0));
- (void)removeAllAudioPlayers API_AVAILABLE(macos(10.11), ios(9.0));
- (void)removeAudioPlayer:(nonnull SCNAudioPlayer *)player API_AVAILABLE(macos(10.11), ios(9.0));
@property (readonly, nonatomic) NSArray<SCNAudioPlayer *> * _Nonnull audioPlayers API_AVAILABLE(ios(9.0), macos(10.11));
@end

#ifdef __cplusplus
}
#endif
