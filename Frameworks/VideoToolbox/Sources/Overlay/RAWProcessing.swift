#if os(macOS) || targetEnvironment(macCatalyst)
import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension VTRAWProcessingSession {
  /// Something about the processing that can be changed.
  public enum Parameter : Equatable, Sendable {
    /// One that is on or off.
    case bool(VTRAWProcessingSession.Parameter.BooleanParameter)
    /// A whole number.
    case int(VTRAWProcessingSession.Parameter.IntegerParameter)
    /// A number.
    case float(VTRAWProcessingSession.Parameter.FloatParameter)
    /// A choice from a list.
    case list(VTRAWProcessingSession.Parameter.ListParameter)
    /// Others that belong together.
    case subgroup(details: VTRAWProcessingSession.Parameter.Details, elements: [VTRAWProcessingSession.Parameter])
    /// What describes a parameter.
    public struct Details : Equatable, Sendable {
      /// What people see it called.
      public internal(set) var name: String
      /// What it does, for people.
      public internal(set) var description: String
      /// Whether it can be changed now.
      public internal(set) var isEnabled: Bool
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.Details, b: VTRAWProcessingSession.Parameter.Details) -> Bool {
        a.name == b.name && a.description == b.description && a.isEnabled == b.isEnabled
      }
    }
    /// The values of a parameter.
    public struct Values<Value> : Equatable, Sendable where Value : Equatable, Value : Sendable {
      /// The value it starts with.
      public internal(set) var initial: Value
      /// The value it has.
      public internal(set) var current: Value
      /// The value that changes nothing, if there is one.
      public internal(set) var neutral: Value?
      /// The value the camera recorded, if it did.
      public internal(set) var camera: Value?
      /// The least it can be, if that is limited.
      public internal(set) var minimum: Value?
      /// The most it can be, if that is limited.
      public internal(set) var maximum: Value?
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.Values<Value>, b: VTRAWProcessingSession.Parameter.Values<Value>) -> Bool {
        a.initial == b.initial && a.current == b.current && a.neutral == b.neutral && a.camera == b.camera && a.minimum == b.minimum && a.maximum == b.maximum
      }
    }
    /// A parameter that is on or off.
    public struct BooleanParameter : Equatable, Sendable {
      /// Its name, its description and whether it is enabled.
      public internal(set) var details: VTRAWProcessingSession.Parameter.Details
      /// The values it has and can have.
      public internal(set) var values: VTRAWProcessingSession.Parameter.Values<Bool>
      /// What `updateParameter(values:)` knows it by.
      public internal(set) var key: String
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.BooleanParameter, b: VTRAWProcessingSession.Parameter.BooleanParameter) -> Bool {
        a.details == b.details && a.values == b.values && a.key == b.key
      }
    }
    /// A parameter that is a whole number.
    public struct IntegerParameter : Equatable, Sendable {
      /// Its name, its description and whether it is enabled.
      public internal(set) var details: VTRAWProcessingSession.Parameter.Details
      /// The values it has and can have.
      public internal(set) var values: VTRAWProcessingSession.Parameter.Values<Int>
      /// What `updateParameter(values:)` knows it by.
      public internal(set) var key: String
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.IntegerParameter, b: VTRAWProcessingSession.Parameter.IntegerParameter) -> Bool {
        a.details == b.details && a.values == b.values && a.key == b.key
      }
    }
    /// A parameter that is a number.
    public struct FloatParameter : Equatable, Sendable {
      /// Its name, its description and whether it is enabled.
      public internal(set) var details: VTRAWProcessingSession.Parameter.Details
      /// The values it has and can have.
      public internal(set) var values: VTRAWProcessingSession.Parameter.Values<Float>
      /// What `updateParameter(values:)` knows it by.
      public internal(set) var key: String
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.FloatParameter, b: VTRAWProcessingSession.Parameter.FloatParameter) -> Bool {
        a.details == b.details && a.values == b.values && a.key == b.key
      }
    }
    /// A parameter that is one of a list, by its `id`.
    public struct ListParameter : Equatable, Sendable {
      /// One of the choices.
      public struct Element : Equatable, Sendable {
        /// The value that chooses it.
        public internal(set) var id: Int
        /// Its name, its description and whether it is enabled.
        public internal(set) var details: VTRAWProcessingSession.Parameter.Details
        /// Whether two are alike in everything.
        public static func == (a: VTRAWProcessingSession.Parameter.ListParameter.Element, b: VTRAWProcessingSession.Parameter.ListParameter.Element) -> Bool {
          a.id == b.id && a.details == b.details
        }
      }
      /// Its name, its description and whether it is enabled.
      public internal(set) var details: VTRAWProcessingSession.Parameter.Details
      /// The values it has and can have.
      public internal(set) var values: VTRAWProcessingSession.Parameter.Values<Int>
      /// What can be chosen.
      public internal(set) var elements: [VTRAWProcessingSession.Parameter.ListParameter.Element]
      /// What `updateParameter(values:)` knows it by.
      public internal(set) var key: String
      /// Whether two are alike in everything.
      public static func == (a: VTRAWProcessingSession.Parameter.ListParameter, b: VTRAWProcessingSession.Parameter.ListParameter) -> Bool {
        a.details == b.details && a.values == b.values && a.elements == b.elements && a.key == b.key
      }
    }
    /// Whether two are alike in everything.
    public static func == (a: VTRAWProcessingSession.Parameter, b: VTRAWProcessingSession.Parameter) -> Bool {
      switch (a, b) {
      case (.bool(let a), .bool(let b)): a == b
      case (.int(let a), .int(let b)): a == b
      case (.float(let a), .float(let b)): a == b
      case (.list(let a), .list(let b)): a == b
      case (.subgroup(let a, let first), .subgroup(let b, let second)): a == b && first == second
      default: false
      }
    }
  }
}

/// Gives RAW processing sessions their Swift initializer.
@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
public protocol _VTRAWProcessingSessionInitTrampoline : _VTInitTrampoline where Self.T == VTRAWProcessingSession {
}

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension _VTRAWProcessingSessionInitTrampoline {
  /// Throws, as no extension here processes RAW pictures.
  @available(macOS 15.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(iOS, unavailable)
  @available(visionOS, unavailable)
  public init(formatDescription: CMFormatDescription, outputPixelBufferAttributes: [String : any Sendable]) throws {
    throw statusError(Status.couldNotCreateInstance)
  }
}

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension VTRAWProcessingSession : _VTRAWProcessingSessionInitTrampoline {
  @available(macOS 15.0, *)
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public typealias T = VTRAWProcessingSession
}

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension VTRAWProcessingSession : @unchecked Sendable {
  /// What can be changed about the processing.
  public var processingParameters: [VTRAWProcessingSession.Parameter] {
    get throws { throw statusError(Status.invalidSession) }
  }
  /// The parameters, each time they change: never, without a processor.
  public func parameters() -> any AsyncSequence<[VTRAWProcessingSession.Parameter], Never> {
    AsyncStream { $0.finish() }
  }
  /// Changes parameters, by their keys.
  public func updateParameter(values: [String : Any]) throws { throw statusError(Status.invalidSession) }
}

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension VTRAWProcessingSession {
  /// Processes a RAW picture.
  @available(macOS 15.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(iOS, unavailable)
  @available(visionOS, unavailable)
  public func process(frame: CVPixelBuffer) async throws -> CVPixelBuffer { throw statusError(Status.invalidSession) }
}

@available(macOS 15.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(iOS, unavailable)
@available(visionOS, unavailable)
extension VTRAWProcessingSession {
  /// The device that processes the pictures; none, and setting one has no effect, without a processor.
  @available(macOS 15.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(iOS, unavailable)
  @available(visionOS, unavailable)
  public var metalDevice: (any Metal::MTLDevice)? {
    get { nil }
    set {}
  }
}

/// Throws, as no extension processes the format's RAW pictures.
@available(macOS 15.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
public func VTRAWProcessorExtensionProperties(_ formatDesc: CMFormatDescription) throws -> [VTExtensionPropertiesKey : Any] {
  throw statusError(Status.couldNotFindExtension)
}
#endif
