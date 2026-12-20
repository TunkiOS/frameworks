#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The session activation state.
typedef NS_ENUM(NSInteger, WCSessionActivationState) {
    WCSessionActivationStateNotActivated = 0,
    WCSessionActivationStateInactive = 1,
    WCSessionActivationStateActivated = 2,
};
FOUNDATION_EXPORT NSString * const WCErrorDomain;
typedef NS_ENUM(NSInteger, WCErrorCode) {
    WCErrorCodeGenericError = 7001,
    WCErrorCodeSessionNotSupported = 7002,
};
@class WCSession;
/// Receives session activity.
@protocol WCSessionDelegate <NSObject>
- (void)session:(WCSession *)session activationDidCompleteWithState:(WCSessionActivationState)activationState error:(nullable NSError *)error;
@optional
- (void)sessionDidBecomeInactive:(WCSession *)session;
- (void)sessionDidDeactivate:(WCSession *)session;
@end
/// A user information transfer.
@interface WCSessionUserInfoTransfer : NSObject
@end
/// A file transfer.
@interface WCSessionFileTransfer : NSObject
@end
/// A session for communication with a paired watch.
@interface WCSession : NSObject
+ (BOOL)isSupported;
@property (class, readonly) WCSession *defaultSession;
@property (nonatomic, weak, nullable) id<WCSessionDelegate> delegate;
- (void)activateSession;
@property (readonly, nonatomic) WCSessionActivationState activationState;
@property (readonly, nonatomic, getter=isPaired) BOOL paired;
@property (readonly, nonatomic, getter=isWatchAppInstalled) BOOL watchAppInstalled;
@property (readonly, nonatomic, getter=isComplicationEnabled) BOOL complicationEnabled;
@property (readonly, nonatomic, getter=isReachable) BOOL reachable;
@property (readonly, nonatomic) BOOL hasContentPending;
@property (readonly, nonatomic, copy) NSDictionary<NSString *, id> *applicationContext;
@property (readonly, nonatomic, copy) NSDictionary<NSString *, id> *receivedApplicationContext;
@property (readonly, nonatomic, copy) NSArray<WCSessionUserInfoTransfer *> *outstandingUserInfoTransfers;
@property (readonly, nonatomic, copy) NSArray<WCSessionFileTransfer *> *outstandingFileTransfers;
- (BOOL)updateApplicationContext:(NSDictionary<NSString *, id> *)applicationContext error:(NSError * _Nullable * _Nullable)error;
- (void)sendMessage:(NSDictionary<NSString *, id> *)message replyHandler:(nullable void (^)(NSDictionary<NSString *, id> *))replyHandler errorHandler:(nullable void (^)(NSError *))errorHandler;
- (nullable WCSessionUserInfoTransfer *)transferUserInfo:(NSDictionary<NSString *, id> *)userInfo;
- (nullable WCSessionUserInfoTransfer *)transferCurrentComplicationUserInfo:(NSDictionary<NSString *, id> *)userInfo;
@end

NS_ASSUME_NONNULL_END

#import "WCError.h"
#import "WCSession.h"
#import "WCSessionFileTransfer.h"
#import "WCSessionUserInfoTransfer.h"
