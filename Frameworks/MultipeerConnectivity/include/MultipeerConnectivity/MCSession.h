#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MultipeerConnectivity/MCPeerID.h>
#import <MultipeerConnectivity/MCError.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MCSessionSendDataMode : NSInteger;
typedef enum MCSessionSendDataMode MCSessionSendDataMode;

enum API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0)) MCSessionSendDataMode : NSInteger {
    MCSessionSendDataReliable,
    MCSessionSendDataUnreliable
};
enum __attribute__((enum_extensibility(open))) MCSessionState : NSInteger;
typedef enum MCSessionState MCSessionState;

enum API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0)) MCSessionState : NSInteger {
    MCSessionStateNotConnected,
    MCSessionStateConnecting,
    MCSessionStateConnected
};
enum __attribute__((enum_extensibility(open))) MCEncryptionPreference : NSInteger;
typedef enum MCEncryptionPreference MCEncryptionPreference;

enum API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0)) MCEncryptionPreference : NSInteger {
    MCEncryptionOptional = 0,
    MCEncryptionRequired = 1,
    MCEncryptionNone = 2
};
__attribute__((visibility("default"))) extern const NSUInteger kMCSessionMinimumNumberOfPeers API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0));
__attribute__((visibility("default"))) extern const NSUInteger kMCSessionMaximumNumberOfPeers API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0));
@class NSProgress;
@protocol MCSessionDelegate;

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCSession : NSObject
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID;
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID securityIdentity:(nullable NSArray *)identity encryptionPreference:(MCEncryptionPreference)encryptionPreference __attribute__((objc_designated_initializer));
- (BOOL)sendData:(nonnull NSData *)data toPeers:(nonnull NSArray<MCPeerID *> *)peerIDs withMode:(MCSessionSendDataMode)mode error:(NSError * _Nullable * _Nullable)error;
- (void)disconnect;
- (nullable NSProgress *)sendResourceAtURL:(nonnull NSURL *)resourceURL withName:(nonnull NSString *)resourceName toPeer:(nonnull MCPeerID *)peerID withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (nullable NSOutputStream *)startStreamWithName:(nonnull NSString *)streamName toPeer:(nonnull MCPeerID *)peerID error:(NSError * _Nullable * _Nullable)error;
@property (atomic, weak, nullable) id<MCSessionDelegate> delegate;
@property (readonly, atomic) MCPeerID * _Nonnull myPeerID;
@property (readonly, atomic, nullable) NSArray *securityIdentity;
@property (readonly, atomic) MCEncryptionPreference encryptionPreference;
@property (readonly, atomic) NSArray<MCPeerID *> * _Nonnull connectedPeers;
@end

API_DEPRECATED("No longer supported.", ios(7.0, 27.0), macos(10.10, 27.0), tvos(10.0, 27.0))
@protocol MCSessionDelegate <NSObject>
- (void)session:(nonnull MCSession *)session peer:(nonnull MCPeerID *)peerID didChangeState:(MCSessionState)state;
- (void)session:(nonnull MCSession *)session didReceiveData:(nonnull NSData *)data fromPeer:(nonnull MCPeerID *)peerID;
- (void)session:(nonnull MCSession *)session didReceiveStream:(nonnull NSInputStream *)stream withName:(nonnull NSString *)streamName fromPeer:(nonnull MCPeerID *)peerID;
- (void)session:(nonnull MCSession *)session didStartReceivingResourceWithName:(nonnull NSString *)resourceName fromPeer:(nonnull MCPeerID *)peerID withProgress:(nonnull NSProgress *)progress;
- (void)session:(nonnull MCSession *)session didFinishReceivingResourceWithName:(nonnull NSString *)resourceName fromPeer:(nonnull MCPeerID *)peerID atURL:(nullable NSURL *)localURL withError:(nullable NSError *)error;
@optional
- (void)session:(nonnull MCSession *)session didReceiveCertificate:(nullable NSArray *)certificate fromPeer:(nonnull MCPeerID *)peerID certificateHandler:(nonnull void (^)(BOOL))certificateHandler;
@end

@interface MCSession(MCSessionCustomDiscovery)
- (void)nearbyConnectionDataForPeer:(nonnull MCPeerID *)peerID withCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)connectPeer:(nonnull MCPeerID *)peerID withNearbyConnectionData:(nonnull NSData *)data;
- (void)cancelConnectPeer:(nonnull MCPeerID *)peerID;
@end

#ifdef __cplusplus
}
#endif
