#pragma once
#import <PushKit/PKDefines.h>
#import <PushKit/PKPushCredentials.h>
#import <PushKit/PKPushPayload.h>
#import <PushKit/PKVoIPPushMetadata.h>

NS_ASSUME_NONNULL_BEGIN

/// Voice over IP pushes.
PK_EXPORT PKPushType const PKPushTypeVoIP API_AVAILABLE(ios(9.0), macCatalyst(14.0), watchos(9.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos);
/// Legacy watch complication pushes.
PK_EXPORT PKPushType const PKPushTypeComplication API_AVAILABLE(watchos(6.0)) API_DEPRECATED("Complication pushes are registered on watchOS", ios(9.0, 13.0), macCatalyst(9.0, 13.0)) API_UNAVAILABLE(visionos, macos, tvos);
/// File provider pushes.
PK_EXPORT PKPushType const PKPushTypeFileProvider API_AVAILABLE(macos(10.15), ios(11.0), macCatalyst(13.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos);

@protocol PKPushRegistryDelegate;

/// Selects the push notification categories to receive.
API_AVAILABLE(macos(10.15), macCatalyst(13.0), ios(8.0), watchos(6.0), tvos(13.0))
@interface PKPushRegistry : NSObject
/// The recipient of notifications about this registration.
@property(readwrite, weak, nullable) id<PKPushRegistryDelegate> delegate;
/// The selected notification types.
@property(readwrite, copy, nullable) NSSet<PKPushType> *desiredPushTypes;
/// Returns the registered token for this type, if there is one.
- (nullable NSData *)pushTokenForType:(PKPushType)type;
/// Creates a registry with the requested callback queue.
- (instancetype)initWithQueue:(nullable dispatch_queue_t)queue NS_DESIGNATED_INITIALIZER;
/// Use the initializer that selects a callback queue.
- (instancetype)init NS_UNAVAILABLE;
@end

/// Receives token changes and delivered notifications.
@protocol PKPushRegistryDelegate <NSObject>
@required
/// Provides a newly assigned token.
- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)pushCredentials forType:(PKPushType)type;
@optional
/// Receives a push using the legacy callback without a completion handler.
- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type API_DEPRECATED("Use the callback with a completion handler", ios(8.0, 11.0), macCatalyst(8.0, 11.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Receives a push and an action to acknowledge completion.
- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type withCompletionHandler:(void (^)(void))completion API_AVAILABLE(macos(10.15), macCatalyst(13.0), ios(11.0), watchos(6.0), tvos(13.0));
/// Receives a VoIP push with metadata and an action to acknowledge completion.
- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingVoIPPushWithPayload:(PKPushPayload *)payload metadata:(PKVoIPPushMetadata *)metadata withCompletionHandler:(void (^)(void))completion API_AVAILABLE(macos(26.4), macCatalyst(26.4), ios(26.4), watchos(26.4));
/// Notifies the recipient that a token can no longer be used.
- (void)pushRegistry:(PKPushRegistry *)registry didInvalidatePushTokenForType:(PKPushType)type;
@end

NS_ASSUME_NONNULL_END
