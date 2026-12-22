#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZConsoleDevice;
@class VZDirectorySharingDevice;
@class VZGraphicsDevice;
@class VZMemoryBalloonDevice;
@class VZNetworkDevice;
@class VZSocketDevice;
@class VZUSBController;
@class VZVirtualMachineConfiguration;
@class VZVirtualMachineStartOptions;
@protocol VZVirtualMachineDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VZVirtualMachineState : NSInteger;
typedef enum VZVirtualMachineState VZVirtualMachineState;

enum __attribute__((swift_name("VZVirtualMachine.State"))) API_AVAILABLE(macos(11.0)) VZVirtualMachineState : NSInteger {
    VZVirtualMachineStateStopped,
    VZVirtualMachineStateRunning,
    VZVirtualMachineStatePaused,
    VZVirtualMachineStateError,
    VZVirtualMachineStateStarting,
    VZVirtualMachineStatePausing,
    VZVirtualMachineStateResuming,
    VZVirtualMachineStateStopping API_AVAILABLE(macos(12.0)),
    VZVirtualMachineStateSaving API_AVAILABLE(macos(14.0)),
    VZVirtualMachineStateRestoring API_AVAILABLE(macos(14.0))
};
#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtualMachine : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration;
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration queue:(nonnull dispatch_queue_t)queue __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) dispatch_queue_t queue API_AVAILABLE(macos(26.0));
@property (readonly, getter=isSupported, class) BOOL supported;
@property (readonly) VZVirtualMachineState state;
@property (weak, nullable) id<VZVirtualMachineDelegate> delegate;
@property (readonly) BOOL canStart;
@property (readonly) BOOL canStop API_AVAILABLE(macos(12.0));
@property (readonly) BOOL canPause;
@property (readonly) BOOL canResume;
@property (readonly) BOOL canRequestStop;
@property (readonly, copy) NSArray<VZConsoleDevice *> *consoleDevices API_AVAILABLE(macos(13.0));
@property (readonly, copy) NSArray<VZDirectorySharingDevice *> *directorySharingDevices API_AVAILABLE(macos(12.0));
@property (readonly, copy) NSArray<VZGraphicsDevice *> *graphicsDevices API_AVAILABLE(macos(14.0));
@property (readonly, copy) NSArray<VZMemoryBalloonDevice *> * _Nonnull memoryBalloonDevices;
@property (readonly, copy) NSArray<VZNetworkDevice *> *networkDevices API_AVAILABLE(macos(12.0));
@property (readonly, copy) NSArray<VZSocketDevice *> * _Nonnull socketDevices;
@property (readonly, copy) NSArray<VZUSBController *> *usbControllers API_AVAILABLE(macos(15.0));
- (void)startWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("start()")));
- (void)startWithOptions:(nonnull VZVirtualMachineStartOptions *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0)) __attribute__((swift_name("start(options:completionHandler:)")));
- (void)stopWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0));
- (void)pauseWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("pause()")));
- (void)resumeWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("resume()")));
- (void)restoreMachineStateFromURL:(nonnull NSURL *)saveFileURL completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("restoreMachineStateFrom(url:completionHandler:)"))) API_AVAILABLE(macos(14.0));
- (void)saveMachineStateToURL:(nonnull NSURL *)saveFileURL completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("saveMachineStateTo(url:completionHandler:)"))) API_AVAILABLE(macos(14.0));
- (BOOL)requestStopWithError:(NSError * _Nullable * _Nullable)error;
@end

#else

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtualMachine : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration;
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration queue:(nonnull dispatch_queue_t)queue __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) dispatch_queue_t queue API_AVAILABLE(macos(26.0));
@property (readonly, getter=isSupported, class) BOOL supported;
@property (readonly) VZVirtualMachineState state;
@property (weak, nullable) id<VZVirtualMachineDelegate> delegate;
@property (readonly) BOOL canStart;
@property (readonly) BOOL canStop API_AVAILABLE(macos(12.0));
@property (readonly) BOOL canPause;
@property (readonly) BOOL canResume;
@property (readonly) BOOL canRequestStop;
@property (readonly, copy) NSArray<VZConsoleDevice *> *consoleDevices API_AVAILABLE(macos(13.0));
@property (readonly, copy) NSArray<VZDirectorySharingDevice *> *directorySharingDevices API_AVAILABLE(macos(12.0));
@property (readonly, copy) NSArray<VZGraphicsDevice *> *graphicsDevices API_AVAILABLE(macos(14.0));
@property (readonly, copy) NSArray<VZMemoryBalloonDevice *> * _Nonnull memoryBalloonDevices;
@property (readonly, copy) NSArray<VZNetworkDevice *> *networkDevices API_AVAILABLE(macos(12.0));
@property (readonly, copy) NSArray<VZSocketDevice *> * _Nonnull socketDevices;
@property (readonly, copy) NSArray<VZUSBController *> *usbControllers API_AVAILABLE(macos(15.0));
- (void)startWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("start()")));
- (void)startWithOptions:(nonnull VZVirtualMachineStartOptions *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0)) __attribute__((swift_name("start(options:completionHandler:)")));
- (void)stopWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0));
- (void)pauseWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("pause()")));
- (void)resumeWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("resume()")));
- (BOOL)requestStopWithError:(NSError * _Nullable * _Nullable)error;
@end

#endif

#ifdef __cplusplus
}
#endif
