// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Something that plays sound and video for a program: this computer, or a group of speakers and televisions.
__attribute__((visibility("default")))
@interface MRAVEndpoint : NSObject

/// The name to show.
@property (strong, nullable) NSString *localizedName;
/// What tells the endpoint from others.
@property (strong, nullable) NSString *uniqueIdentifier;
/// The devices that play.
@property (readonly) NSArray *outputDevices;
/// The devices that only the user hears, such as headphones.
@property (readonly, nullable) NSArray *personalOutputDevices;
/// The device that the others of the group follow.
@property (readonly, nullable) id groupLeader;
/// Whether it is this computer.
@property (readonly, getter=isLocalEndpoint) BOOL localEndpoint;
/// Whether there is a connection to it.
@property (readonly, getter=isConnected) BOOL connected;
/// Whether devices can join it and leave it.
@property (readonly) BOOL canModifyGroupMembership;

@end

/// This computer.
__attribute__((visibility("default")))
@interface MRAVLocalEndpoint : MRAVEndpoint

/// The one that the program plays through.
+ (MRAVLocalEndpoint *)sharedLocalEndpoint;
/// The one for a part of the program that has its own devices.
+ (MRAVLocalEndpoint *)sharedLocalEndpointForRoutingContextWithUID:(nullable NSString *)identifier;

@end

/// This computer, for a part of the program that has its own devices or, without one, for all of it.
__attribute__((visibility("default"))) extern MRAVEndpoint *_Nullable MRAVEndpointGetLocalEndpoint(NSString *_Nullable routingContext);
/// Whether an endpoint is this computer.
__attribute__((visibility("default"))) extern BOOL MRAVEndpointIsLocalEndpoint(MRAVEndpoint *_Nullable endpoint);
/// Whether devices can join an endpoint and leave it.
__attribute__((visibility("default"))) extern BOOL MRAVEndpointCanModifyGroupMembership(MRAVEndpoint *_Nullable endpoint);
/// The name of an endpoint, which the caller releases.
__attribute__((visibility("default"))) extern CFStringRef _Nullable MRAVEndpointCopyLocalizedName(MRAVEndpoint *_Nullable endpoint) CF_RETURNS_RETAINED;
/// What tells an endpoint from others, which the caller releases.
__attribute__((visibility("default"))) extern CFStringRef _Nullable MRAVEndpointCopyUniqueIdentifier(MRAVEndpoint *_Nullable endpoint) CF_RETURNS_RETAINED;
/// The devices of an endpoint, which the caller releases.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable MRAVEndpointCopyOutputDevices(MRAVEndpoint *_Nullable endpoint) CF_RETURNS_RETAINED;

/// Which kind of endpoint the program plays through. It is always 0 here.
__attribute__((visibility("default"))) extern NSInteger MRActiveEndpointTypeForCurrentApplication(void);
/// Finds the endpoint that the system plays through, and gives a block it on a queue. There is none here.
__attribute__((visibility("default"))) extern void MRAVEndpointResolveActiveSystemEndpointWithType(NSInteger type, double timeout, dispatch_queue_t _Nullable queue,
                                                                                                    void (^_Nullable completion)(MRAVEndpoint *_Nullable endpoint));

NS_ASSUME_NONNULL_END
