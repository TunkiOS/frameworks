#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPMediaItemArtwork;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos)
@interface MPContentItem : NSObject
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (copy, nonatomic, nullable) NSString *title;
@property (copy, nonatomic, nullable) NSString *subtitle;
@property (nonatomic, strong, nullable) MPMediaItemArtwork *artwork;
@property (assign, nonatomic) float playbackProgress;
@property (getter=isStreamingContent, assign, nonatomic) BOOL streamingContent API_AVAILABLE(ios(10.0), macos(10.12.2), tvos(10.0));
@property (getter=isExplicitContent, assign, nonatomic) BOOL explicitContent API_AVAILABLE(ios(10.0), macos(10.12.2), tvos(10.0));
@property (getter=isContainer, assign, nonatomic) BOOL container;
@property (getter=isPlayable, assign, nonatomic) BOOL playable;
@end

#ifdef __cplusplus
}
#endif
