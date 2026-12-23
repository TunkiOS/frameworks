import Foundation
import MediaRemote

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

func testEndpoints() {
    let local = MRAVLocalEndpoint.shared()
    check(local === MRAVLocalEndpoint.shared() && MRAVEndpointGetLocalEndpoint(nil) === local, "one endpoint")
    check(local.isLocalEndpoint && local.isConnected && !local.canModifyGroupMembership && local.groupLeader == nil, "this computer")
    check(local.outputDevices.isEmpty && local.personalOutputDevices == nil && local.uniqueIdentifier == "LOCAL", "this computer")
    check(MRAVEndpointIsLocalEndpoint(local) && !MRAVEndpointCanModifyGroupMembership(local), "functions")
    check(MRAVEndpointCopyUniqueIdentifier(local) as String? == "LOCAL" && CFArrayGetCount(MRAVEndpointCopyOutputDevices(local)) == 0, "functions")
    let other = MRAVLocalEndpoint.sharedLocalEndpointForRoutingContext(withUID: "none")
    check(other !== local && other === MRAVLocalEndpoint.sharedLocalEndpointForRoutingContext(withUID: "none"), "a context")
    check(MRActiveEndpointTypeForCurrentApplication() == 0, "the kind")
}

func testDiscovery() {
    let session = MRAVRoutingDiscoverySessionCreate(8)
    check(MRAVRoutingDiscoverySessionGetEndpointFeatures(session) == 8 && MRAVRoutingDiscoverySessionGetDiscoveryMode(session) == 0, "a search")
    check(!MRAVRoutingDiscoverySessionHasAvailableEndpoints(session), "a search")
    check(MRAVRoutingDiscoverySessionCopyAvailableEndpoints(session) == nil && MRAVRoutingDiscoverySessionCopyAvailableOutputDevices(session) == nil, "a search")
    let token = MRAVRoutingDiscoverySessionAddEndpointsChangedCallback(session) { _ in }
    check(token is NSNumber, "a token")
    MRAVRoutingDiscoverySessionRemoveEndpointsChangedCallback(session, token)
}

/// Apple's isn't asked to search, or for what the system plays through.
func testNothingFound() {
    let session = MRAVRoutingDiscoverySessionCreate(8), done = DispatchSemaphore(value: 0)
    MRAVRoutingDiscoverySessionSetDiscoveryMode(session, 1)
    check(MRAVRoutingDiscoverySessionGetDiscoveryMode(session) == 1, "a mode")
    MRAVEndpointResolveActiveSystemEndpointWithType(0, 1, DispatchQueue(label: "test")) { endpoint in
        check(endpoint == nil, "no endpoint")
        done.signal()
    }
    check(done.wait(timeout: .now() + 5) == .success, "an answer")
}

testEndpoints()
testDiscovery()
if !Bundle(for: MRAVEndpoint.self).bundlePath.hasPrefix("/System/") { testNothingFound() }
print("MediaRemote tests passed")
