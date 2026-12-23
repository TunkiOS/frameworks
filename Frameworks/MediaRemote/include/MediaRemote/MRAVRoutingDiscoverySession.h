// Written for this project: Apple publishes no header for these functions. The names are the ones the SDK lists as exported.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A search for endpoints that a program could play through.
typedef struct CF_BRIDGED_TYPE(id) __MRAVRoutingDiscoverySession *MRAVRoutingDiscoverySessionRef;

/// Begins a search for endpoints with some features. The caller releases it with `CFRelease`.
__attribute__((visibility("default"))) extern MRAVRoutingDiscoverySessionRef _Nullable MRAVRoutingDiscoverySessionCreate(uint32_t endpointFeatures) CF_RETURNS_RETAINED;
/// The features that are searched for.
__attribute__((visibility("default"))) extern uint32_t MRAVRoutingDiscoverySessionGetEndpointFeatures(MRAVRoutingDiscoverySessionRef _Nullable session);
/// How hard it searches. A new one has 0, which is not at all.
__attribute__((visibility("default"))) extern uint32_t MRAVRoutingDiscoverySessionGetDiscoveryMode(MRAVRoutingDiscoverySessionRef _Nullable session);
/// Sets how hard it searches.
__attribute__((visibility("default"))) extern void MRAVRoutingDiscoverySessionSetDiscoveryMode(MRAVRoutingDiscoverySessionRef _Nullable session, uint32_t mode);
/// Whether an endpoint was found.
__attribute__((visibility("default"))) extern BOOL MRAVRoutingDiscoverySessionHasAvailableEndpoints(MRAVRoutingDiscoverySessionRef _Nullable session);
/// The endpoints that were found, which the caller releases, or null if there are none.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable MRAVRoutingDiscoverySessionCopyAvailableEndpoints(MRAVRoutingDiscoverySessionRef _Nullable session) CF_RETURNS_RETAINED;
/// The devices that were found, which the caller releases, or null if there are none.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable MRAVRoutingDiscoverySessionCopyAvailableOutputDevices(MRAVRoutingDiscoverySessionRef _Nullable session) CF_RETURNS_RETAINED;
/// Adds a block for when the endpoints change, and returns what takes it away again.
__attribute__((visibility("default"))) extern id _Nullable MRAVRoutingDiscoverySessionAddEndpointsChangedCallback(MRAVRoutingDiscoverySessionRef _Nullable session,
                                                                                                                  void (^callback)(NSArray *_Nullable endpoints));
/// Takes away a block.
__attribute__((visibility("default"))) extern void MRAVRoutingDiscoverySessionRemoveEndpointsChangedCallback(MRAVRoutingDiscoverySessionRef _Nullable session, id _Nullable token);

NS_ASSUME_NONNULL_END
