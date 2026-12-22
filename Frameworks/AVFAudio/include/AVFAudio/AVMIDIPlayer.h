#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVAudioTime;
typedef void (^AVMIDIPlayerCompletionHandler)(void);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPlayer : NSObject {
@protected
    void *_impl;
}
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)inURL soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithData:(nonnull NSData *)data soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError;
- (void)prepareToPlay;
- (void)play:(AVMIDIPlayerCompletionHandler _Nullable)completionHandler;
- (void)stop;
@property (readonly, nonatomic) NSTimeInterval duration;
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
@property (nonatomic) float rate;
@property (nonatomic) NSTimeInterval currentPosition;
@end

#ifdef __cplusplus
}
#endif
