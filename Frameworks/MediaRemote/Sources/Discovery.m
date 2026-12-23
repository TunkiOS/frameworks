#import <MediaRemote/MediaRemote.h>

/// A search. Nothing looks for speakers and televisions here, so that it never finds any.
__attribute__((visibility("hidden")))
@interface MRDiscovery : NSObject {
    @package
    uint32_t _features;
    _Atomic uint32_t _mode;
    _Atomic NSUInteger _count;
}
@end
@implementation MRDiscovery
@end

static MRDiscovery *Discovery(MRAVRoutingDiscoverySessionRef session) { return (__bridge MRDiscovery *)(void *)session; }

MRAVRoutingDiscoverySessionRef MRAVRoutingDiscoverySessionCreate(uint32_t endpointFeatures) {
    MRDiscovery *discovery = [MRDiscovery new];
    discovery->_features = endpointFeatures;
    return (MRAVRoutingDiscoverySessionRef)(void *)CFBridgingRetain(discovery);
}
uint32_t MRAVRoutingDiscoverySessionGetEndpointFeatures(MRAVRoutingDiscoverySessionRef session) { return session ? Discovery(session)->_features : 0; }
uint32_t MRAVRoutingDiscoverySessionGetDiscoveryMode(MRAVRoutingDiscoverySessionRef session) { return session ? Discovery(session)->_mode : 0; }
void MRAVRoutingDiscoverySessionSetDiscoveryMode(MRAVRoutingDiscoverySessionRef session, uint32_t mode) {
    if (session) Discovery(session)->_mode = mode;
}
BOOL MRAVRoutingDiscoverySessionHasAvailableEndpoints(MRAVRoutingDiscoverySessionRef session) { return NO; }
// QUIRK: a search that has found nothing gives null, not an empty array. Observed on macOS 27.0, and pinned by the public tests ("a search").
CFArrayRef MRAVRoutingDiscoverySessionCopyAvailableEndpoints(MRAVRoutingDiscoverySessionRef session) { return NULL; }
CFArrayRef MRAVRoutingDiscoverySessionCopyAvailableOutputDevices(MRAVRoutingDiscoverySessionRef session) { return NULL; }
// The endpoints never change, so that the block isn't needed.
id MRAVRoutingDiscoverySessionAddEndpointsChangedCallback(MRAVRoutingDiscoverySessionRef session, void (^callback)(NSArray *)) {
    return session ? @(++Discovery(session)->_count) : nil;
}
void MRAVRoutingDiscoverySessionRemoveEndpointsChangedCallback(MRAVRoutingDiscoverySessionRef session, id token) {}
