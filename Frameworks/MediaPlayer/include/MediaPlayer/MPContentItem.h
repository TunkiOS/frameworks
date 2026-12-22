#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPMediaItemArtwork;

#ifdef __cplusplus
extern "C" {
#endif

/// Something to choose, such as in a car.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos)
@interface MPContentItem : NSObject
/// Makes an item.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier __attribute__((objc_designated_initializer));
/// What tells it from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// Its title.
@property (copy, nonatomic, nullable) NSString *title;
/// A second title.
@property (copy, nonatomic, nullable) NSString *subtitle;
/// Its image.
@property (nonatomic, strong, nullable) MPMediaItemArtwork *artwork;
/// How much of it was played, from 0 to 1, or -1 to show nothing.
@property (assign, nonatomic) float playbackProgress;
/// Whether it needs the network.
@property (getter=isStreamingContent, assign, nonatomic) BOOL streamingContent API_AVAILABLE(ios(10.0), macos(10.12.2), tvos(10.0));
/// Whether it isn't for everyone.
@property (getter=isExplicitContent, assign, nonatomic) BOOL explicitContent API_AVAILABLE(ios(10.0), macos(10.12.2), tvos(10.0));
/// Whether there are other items in it.
@property (getter=isContainer, assign, nonatomic) BOOL container;
/// Whether it can be played.
@property (getter=isPlayable, assign, nonatomic) BOOL playable;
@end

#ifdef __cplusplus
}
#endif
