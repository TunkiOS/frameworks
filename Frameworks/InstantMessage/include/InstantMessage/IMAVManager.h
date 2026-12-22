#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <CoreVideo/CVOpenGLBuffer.h>
#import <InstantMessage/IMService.h>
#import <InstantMessage/IMAVControl.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IMAVManagerStateChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMAVManagerURLToShareChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

enum {
    IMAVInactive = 0,
    IMAVRequested = 1,
    IMAVShuttingDown = 2,
    IMAVStartingUp = 3,
    IMAVPending = 4,
    IMAVRunning = 5
};
typedef NSUInteger IMAVManagerState API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

enum {
    IMVideoOptimizationDefault = 0,
    IMVideoOptimizationStills = 1 << 0,
    IMVideoOptimizationReplacement = 1 << 1
};
typedef NSUInteger IMVideoOptimizationOptions API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

@interface IMAVManager : NSObject
+ (IMAVManager *)sharedAVManager API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (IMAVManagerState)state API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSURL *)URLToShare API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setVideoDataSource:(id)dataSource API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (id)videoDataSource API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setVideoOptimizationOptions:(IMVideoOptimizationOptions)options API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (IMVideoOptimizationOptions)videoOptimizationOptions API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setNumberOfAudioChannels:(NSInteger)count API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSInteger)numberOfAudioChannels API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSString *)audioDeviceUID API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSArray *)audioDeviceChannels API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (IMAVControlBar *)controlBar API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)start API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)stop API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface NSObject(IMVideoDataSource)
- (void)getPixelBufferPixelFormat:(OSType *)pixelFormatOut API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (BOOL)renderIntoPixelBuffer:(CVPixelBufferRef)buffer forTime:(CVTimeStamp *)timeStamp API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)getOpenGLBufferContext:(CGLContextObj *)contextOut pixelFormat:(CGLPixelFormatObj *)pixelFormatOut API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (BOOL)renderIntoOpenGLBuffer:(CVOpenGLBufferRef)buffer onScreen:(int *)screenInOut forTime:(CVTimeStamp *)timeStamp API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

#ifdef __cplusplus
}
#endif
