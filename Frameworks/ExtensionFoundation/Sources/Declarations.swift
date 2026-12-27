@_exported import ExtensionFoundation
import Foundation
import Observation
import XPC

@available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
public protocol AppExtension {
  associatedtype Configuration : AppExtensionConfiguration
  @preconcurrency @MainActor var configuration: Self.Configuration { get }
  @preconcurrency @MainActor init()
  @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
  typealias Identifier = AppExtensionPoint.Identifier
  @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
  typealias Implementing = AppExtensionPoint.Capabilities
  @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
  typealias Bind = AppExtensionPoint.Bind
  @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
  @MainActor @AppExtensionPoint.Bind var extensionPoint: AppExtensionPoint { get }
}

@available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
extension AppExtension {
  @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
  @MainActor public var extensionPoint: AppExtensionPoint { fatalError("not implemented") }
}

@available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
extension AppExtension {
  @preconcurrency @MainActor public static func main() throws { fatalError("not implemented") }
}

@available(macOS 26.0, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@MainActor @preconcurrency public struct ConnectionHandler : AppExtensionConfiguration {
  @MainActor @preconcurrency public init(onSessionRequest requestHandler: @escaping @Sendable (XPCListener.IncomingSessionRequest) -> XPCListener.IncomingSessionRequest.Decision) { fatalError("not implemented") }
  @MainActor @preconcurrency public init(onConnection connectionHandler: @escaping @Sendable (NSXPCConnection) -> Bool) { fatalError("not implemented") }
  nonisolated public func accept(connection: NSXPCConnection) -> Bool { fatalError("not implemented") }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension AppExtensionPoint {
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
  final public class Monitor : @unchecked Sendable {
    public init() { fatalError("not implemented") }
    convenience public init(appExtensionPoint: AppExtensionPoint) async throws { fatalError("not implemented") }
    final public func addAppExtensionPoint(_ appExtensionPoint: AppExtensionPoint) async throws { fatalError("not implemented") }
    final public func removeAppExtensionPoint(_ appExtensionPoint: AppExtensionPoint) async throws { fatalError("not implemented") }
    final public var state: AppExtensionPoint.Monitor.State { fatalError("not implemented") }
    final public var identities: [AppExtensionIdentity] { fatalError("not implemented") }
    public struct State : Equatable, Sendable {
      public var identities: [AppExtensionIdentity] { fatalError("not implemented") }
      public var unapprovedCount: Int { fatalError("not implemented") }
      public var disabledCount: Int { fatalError("not implemented") }
      public static func == (a: AppExtensionPoint.Monitor.State, b: AppExtensionPoint.Monitor.State) -> Bool { fatalError("not implemented") }
    }
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension AppExtensionPoint.Monitor : nonisolated Observable {
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
public struct AppExtensionPoint : Sendable, Identifiable, Hashable, Equatable {
  public enum Error : Swift.Error {
    case unspecifiedAppExtensionPointName
    case hostMustBeApplicationOrAppExtension
    case hostMustHaveBundleIdentifier
    case hostMustDefineAppExtensionPoint(String)
    case invalidAppExtensionPoint
  }
  public protocol Attribute {
  }
  @resultBuilder public struct Definition {
    public static func buildBlock<each T>(_ name: AppExtensionPoint.Name, _ attributes: repeat each T) -> AppExtensionPoint where repeat each T : AppExtensionPoint.Attribute { fatalError("not implemented") }
  }
  @resultBuilder public struct Bind {
    public static func buildBlock(_ identifier: AppExtensionPoint.Identifier) -> AppExtensionPoint { fatalError("not implemented") }
    @available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
    public static func buildBlock(_ identifier: AppExtensionPoint.Identifier, _ capabilities: AppExtensionPoint.Capabilities) -> AppExtensionPoint { fatalError("not implemented") }
  }
  public var id: String { fatalError("not implemented") }
  public static func == (lhs: AppExtensionPoint, rhs: AppExtensionPoint) -> Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Hasher) { fatalError("not implemented") }
  public init(identifier: StaticString) throws { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
  public typealias ID = String
  public var hashValue: Int { fatalError("not implemented") }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
public protocol ExtensionPointDefining {
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension AppExtensionPoint : ExtensionPointDefining {
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension AppExtensionPoint {
  public struct Name {
    public init(_ value: StaticString) { fatalError("not implemented") }
  }
  public struct Identifier {
    public init(_ value: StaticString) { fatalError("not implemented") }
    public init(host bundleIdentifier: StaticString, name: StaticString) { fatalError("not implemented") }
  }
  public struct Scope : AppExtensionPoint.Attribute {
    public enum Restriction {
      case application
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      @available(iOS, unavailable)
      case none
    }
    public init(restriction: AppExtensionPoint.Scope.Restriction = .application) { fatalError("not implemented") }
  }
  @available(macOS 26.0, iOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct UserInterface : AppExtensionPoint.Attribute {
    public var value: Bool { fatalError("not implemented") }
    public init(_ value: Bool = true) { fatalError("not implemented") }
  }
  @available(macOS 26.0, iOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public struct EnhancedSecurity : AppExtensionPoint.Attribute {
    public init(_ value: Bool = true) { fatalError("not implemented") }
  }
}

@available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
@preconcurrency @MainActor public protocol AppExtensionConfiguration : Sendable {
  nonisolated func accept(connection: NSXPCConnection) -> Bool
}

@available(macOS 13.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
public struct AppExtensionIdentity : Identifiable, Hashable, Sendable {
  public var id: String { fatalError("not implemented") }
  public var extensionPointIdentifier: String { fatalError("not implemented") }
  public var bundleIdentifier: String { fatalError("not implemented") }
  public var localizedName: String { fatalError("not implemented") }
  public func hash(into hasher: inout Hasher) { fatalError("not implemented") }
  public static func == (lhs: AppExtensionIdentity, rhs: AppExtensionIdentity) -> Bool { fatalError("not implemented") }
  @available(macOS 13.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
  public typealias ID = String
  public var hashValue: Int { fatalError("not implemented") }
}

@available(macOS, introduced: 13.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
@available(iOS, unavailable)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension AppExtensionIdentity {
  public static func matching(appExtensionPointIDs: String...) throws -> AppExtensionIdentity.Identities { fatalError("not implemented") }
}

@available(macOS, introduced: 13.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
@available(iOS, unavailable)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension AppExtensionIdentity {
  public struct Identities : AsyncSequence {
    public typealias Element = [AppExtensionIdentity]
    public struct AsyncIterator : AsyncIteratorProtocol {
      public mutating func next() async -> [AppExtensionIdentity]? { fatalError("not implemented") }
      @available(iOS 26.0, tvOS 26.0, watchOS 26.0, *)
      @available(macOS, introduced: 13.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
      @available(visionOS, unavailable)
      public typealias Element = [AppExtensionIdentity]
      @available(iOS 26.0, tvOS 26.0, watchOS 26.0, *)
      @available(macOS, introduced: 15.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
      @available(visionOS, unavailable)
      @_implements(AsyncIteratorProtocol, Failure) public typealias __AsyncIteratorProtocol_Failure = Never
    }
    public func makeAsyncIterator() -> AppExtensionIdentity.Identities.AsyncIterator { fatalError("not implemented") }
    @available(iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    @available(macOS, introduced: 15.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
    @available(visionOS, unavailable)
    @_implements(AsyncSequence, Failure) public typealias __AsyncSequence_Failure = Never
  }
}

@available(macOS, introduced: 13.0, deprecated: 26.0, message: "Replaced with AppExtensionPoint.Monitor")
@available(iOS, unavailable)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension AppExtensionIdentity {
  public struct Availability : CustomStringConvertible, Sendable {
    public init() { fatalError("not implemented") }
    public var enabledCount: Int { fatalError("not implemented") }
    public var disabledCount: Int { fatalError("not implemented") }
    public var unapprovedCount: Int { fatalError("not implemented") }
    public var totalCount: Int { fatalError("not implemented") }
    public var description: String { fatalError("not implemented") }
  }
  public static var availabilityUpdates: AsyncStream<AppExtensionIdentity.Availability> { fatalError("not implemented") }
}

@available(macOS 13.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
public struct AppExtensionProcess {
  public init(configuration: AppExtensionProcess.Configuration) async throws { fatalError("not implemented") }
  public init(configuration: AppExtensionProcess.Configuration) throws { fatalError("not implemented") }
  public func makeXPCConnection() throws -> NSXPCConnection { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public func makeXPCSession() throws -> XPCSession { fatalError("not implemented") }
  public func invalidate() { fatalError("not implemented") }
}

@available(macOS 13.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension AppExtensionProcess {
  public struct Configuration {
    public var appExtensionIdentity: AppExtensionIdentity {
      get { fatalError("not implemented") }
      set { fatalError("not implemented") }
    }
    public var onInterruption: () -> Void {
      get { fatalError("not implemented") }
      set { fatalError("not implemented") }
    }
    public init(appExtensionIdentity: AppExtensionIdentity, onInterruption: @escaping () -> Void = {}) { fatalError("not implemented") }
  }
}

@available(macOS 26.2, iOS 26.2, watchOS 26.2, tvOS 26.2, *)
extension AppExtensionPoint {
  public protocol Capability : Identifiable where Self.ID == String {
  }
  public struct Capabilities : @unchecked Sendable {
    @resultBuilder public struct Builder {
      public static func buildBlock<each T>(_ capabilities: repeat each T) -> AppExtensionPoint.Capabilities where repeat each T : AppExtensionPoint.Capability { fatalError("not implemented") }
    }
    public init(@AppExtensionPoint.Capabilities.Builder _ builder: () -> AppExtensionPoint.Capabilities) { fatalError("not implemented") }
  }
}
