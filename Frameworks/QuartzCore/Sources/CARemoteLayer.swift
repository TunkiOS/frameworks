import Foundation
import QuartzCorePrivate

#if os(macOS) || targetEnvironment(macCatalyst)

private let remoteClients = ContextRegistry()

@objc @implementation
extension CARemoteLayerClient {
    @nonobjc private var identifier: UInt32 = 0
    @nonobjc private var root: CALayer?

    /// Initializes a local client record. Remote Mach transport requires the platform server.
    @objc(initWithServerPort:) init(serverPort port: mach_port_t) {
        super.init()
        identifier = remoteClients.register(self)
    }

    /// Drops the client registration and root layer.
    @objc func invalidate() {
        remoteClients.remove(identifier)
        root = nil
    }

    /// The server's client identifier.
    @objc var clientId: UInt32 { identifier }

    /// The root layer supplied by the client.
    @objc var layer: CALayer? {
        get { root }
        set { root = newValue }
    }
}

@objc @implementation
extension CARemoteLayerServer {
    @nonobjc private static let singleton = CARemoteLayerServer()

    /// Returns the singleton server.
    @objc(sharedServer) class func shared() -> CARemoteLayerServer { singleton }

    /// The cross-process Mach service is currently unavailable.
    @objc var serverPort: mach_port_t { 0 }
}
#endif

@objc(CARemoteLayerServer) @implementation
extension CALayer {
    @objc(layerWithRemoteClientId:) convenience init(remoteClientId identifier: UInt32) {
        self.init()
        #if os(macOS) || targetEnvironment(macCatalyst)
        if let client = remoteClients.object(identifier) as? CARemoteLayerClient, let root = client.layer {
            bounds = root.bounds
            contents = root.contents
            backgroundColor = root.backgroundColor
        }
        #endif
    }

    /// Creates a local copy of the known client's layer, or an empty layer.
    @objc(_layerForRemoteClientId:) private class func layerForRemoteClientId(_ identifier: UInt32) -> CALayer {
        #if os(macOS) || targetEnvironment(macCatalyst)
        guard let client = remoteClients.object(identifier) as? CARemoteLayerClient, let root = client.layer else { return CALayer() }
        return root.presentation() ?? CALayer()
        #else
        return CALayer()
        #endif
    }
}
