#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#import <ShazamKit/SHDefines.h>
#import <ShazamKit/SHCatalog.h>
#import <ShazamKit/SHSignature.h>
#import <ShazamKit/SHMatch.h>

@class SHSession;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol SHSessionDelegate <NSObject>
@optional
- (void)session:(nonnull SHSession *)session didFindMatch:(nonnull SHMatch *)match;
- (void)session:(nonnull SHSession *)session didNotFindMatchForSignature:(nonnull SHSignature *)signature error:(nullable NSError *)error;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHSession : NSObject
@property (readonly, atomic, strong) SHCatalog * _Nonnull catalog;
@property (atomic, weak) id<SHSessionDelegate> _Nullable delegate;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCatalog:(nonnull SHCatalog *)catalog;
- (void)matchStreamingBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)time;
- (void)matchSignature:(nonnull SHSignature *)signature;
@end

#ifdef __cplusplus
}
#endif
