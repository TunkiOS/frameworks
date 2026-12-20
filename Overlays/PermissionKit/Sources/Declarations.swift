import CoreGraphics
import Foundation
import Swift
import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
import os.log
import os
@available(iOS 26.1, visionOS 26.1, macOS 26.1, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public enum AskError : Foundation::LocalizedError {
  case unknown
  case invalidQuestion
  case contactSyncNotSetup
  case communicationLimitsNotEnabled
  @available(iOS 26.2, visionOS 26.2, macOS 26.2, *)
  case notAvailable
  @available(*, deprecated, message: "The underlying error is now propogated directly.")
  case systemError(underlyingError: any Swift::Error)
  public var errorDescription: Swift::String? {
    get { fatalError("not implemented") }
  }
}
@available(iOS 26.2, visionOS 26.2, macOS 26.2, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
final public class AskCenter {
  public static var shared: PermissionKit::AskCenter { fatalError("not implemented") }
  final public func responses<Topic>(for topicType: Topic.Type) -> some _Concurrency::AsyncSequence<PermissionKit::PermissionResponse<Topic>, Swift::Never> where Topic : PermissionKit::QuestionTopic { AsyncStream<PermissionKit::PermissionResponse<Topic>> { _ in } }
  
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct CommunicationHandle : Swift::Hashable, Swift::Codable, Swift::Sendable {
  public enum Kind : Swift::Codable {
    case phoneNumber
    case emailAddress
    case custom
    public static func == (a: PermissionKit::CommunicationHandle.PermissionKit::Kind, b: PermissionKit::CommunicationHandle.PermissionKit::Kind) -> Swift::Bool { fatalError("not implemented") }
    public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
    public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
  }
  public init(value: Swift::String, kind: PermissionKit::CommunicationHandle.PermissionKit::Kind) { fatalError("not implemented") }
  public var value: Swift::String {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var kind: PermissionKit::CommunicationHandle.PermissionKit::Kind {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public static func == (a: PermissionKit::CommunicationHandle, b: PermissionKit::CommunicationHandle) -> Swift::Bool { fatalError("not implemented") }
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
final public class CommunicationLimits {
  public static var current: PermissionKit::CommunicationLimits { fatalError("not implemented") }
  @available(*, deprecated, message: "Use AskCenter.responses(for:) instead.")
  final public var updates: some _Concurrency::AsyncSequence<PermissionKit::PermissionResponse<PermissionKit::CommunicationTopic>, Swift::Never> {
    get { AsyncStream<PermissionKit::PermissionResponse<PermissionKit::CommunicationTopic>> { _ in } }
  }
  final public func isKnownHandle(_ handle: PermissionKit::CommunicationHandle) async -> Swift::Bool { fatalError("not implemented") }
  final public func knownHandles(in handles: Swift::Set<PermissionKit::CommunicationHandle>) async -> Swift::Set<PermissionKit::CommunicationHandle> { fatalError("not implemented") }
}
extension PermissionKit::CommunicationTopic {
  @available(iOS 26, visionOS 26, macOS 26, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public enum Action : Swift::Codable {
    case friend
    case follow
    case beFollowed
    case call
    case message
    case videoCall
    case audioCall
    case communicate
    case chat
    case connect
    public static func == (a: PermissionKit::CommunicationTopic.PermissionKit::Action, b: PermissionKit::CommunicationTopic.PermissionKit::Action) -> Swift::Bool { fatalError("not implemented") }
    public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
    public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
  }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct CommunicationTopic : PermissionKit::QuestionTopic {
  public static var id: Swift::String { fatalError("not implemented") }
  public var personInformation: [PermissionKit::CommunicationTopic.PermissionKit::PersonInformation] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var actions: Swift::Set<PermissionKit::CommunicationTopic.PermissionKit::Action> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(personInformation: [PermissionKit::CommunicationTopic.PermissionKit::PersonInformation], actions: Swift::Set<PermissionKit::CommunicationTopic.PermissionKit::Action>) { fatalError("not implemented") }
  public init(personInformation: [PermissionKit::CommunicationTopic.PermissionKit::PersonInformation]) { fatalError("not implemented") }
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
extension PermissionKit::CommunicationTopic {
  @available(iOS 26, visionOS 26, macOS 26, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct PersonInformation : Swift::Codable {
    public var handle: PermissionKit::CommunicationHandle {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var nameComponents: Foundation::PersonNameComponents? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var avatarImage: CoreGraphics::CGImage? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(handle: PermissionKit::CommunicationHandle, nameComponents: Foundation::PersonNameComponents? = nil, avatarImage: CoreGraphics::CGImage? = nil) { fatalError("not implemented") }
    public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
    public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct PermissionChoice : Swift::Identifiable, Swift::Hashable, Swift::Codable {
  public enum Answer : Swift::Codable {
    case approval
    case denial
    public static func == (a: PermissionKit::PermissionChoice.PermissionKit::Answer, b: PermissionKit::PermissionChoice.PermissionKit::Answer) -> Swift::Bool { fatalError("not implemented") }
    public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
    public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
  }
  public static var approve: PermissionKit::PermissionChoice { fatalError("not implemented") }
  public static var decline: PermissionKit::PermissionChoice { fatalError("not implemented") }
  public var id: Swift::String {
    get { fatalError("not implemented") }
  }
  public var title: Swift::String {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var answer: PermissionKit::PermissionChoice.PermissionKit::Answer {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public static func == (lhs: PermissionKit::PermissionChoice, rhs: PermissionKit::PermissionChoice) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  @available(macOS 26, iOS 26, visionOS 26, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public typealias ID = Swift::String
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(iOS 27.0, visionOS 27.0, macOS 27.0, macCatalyst 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public enum PermissionFlow : Swift::Sendable {
  case acknowledgmentAlert
  case askToApprove
  case approveInPerson
  public static func == (a: PermissionKit::PermissionFlow, b: PermissionKit::PermissionFlow) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
final public class PermissionQuestion<Topic> : Swift::Identifiable, Swift::Codable where Topic : PermissionKit::QuestionTopic {
  final public var id: Foundation::UUID { fatalError("not implemented") }
  final public var topic: Topic { fatalError("not implemented") }
  final public var choices: [PermissionKit::PermissionChoice] {
    get { fatalError("not implemented") }
  }
  final public var defaultChoice: PermissionKit::PermissionChoice {
    get { fatalError("not implemented") }
  }
  final public var expirationDate: Foundation::Date? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS 26, iOS 26, visionOS 26, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public typealias ID = Foundation::UUID
  final public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionQuestion where Topic == PermissionKit::CommunicationTopic {
  convenience public init(communicationTopic: Topic) { fatalError("not implemented") }
  convenience public init(handles: [PermissionKit::CommunicationHandle]) { fatalError("not implemented") }
  convenience public init(handle: PermissionKit::CommunicationHandle) { fatalError("not implemented") }
}
@available(iOS 26.2, visionOS 26.2, macOS 26.2, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionQuestion where Topic == PermissionKit::SignificantAppUpdateTopic {
  convenience public init(significantAppUpdateTopic: Topic) { fatalError("not implemented") }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct PermissionResponse<Topic> where Topic : PermissionKit::QuestionTopic {
  public var question: PermissionKit::PermissionQuestion<Topic> { fatalError("not implemented") }
  public var choice: PermissionKit::PermissionChoice { fatalError("not implemented") }
}
@available(iOS 27.0, visionOS 27.0, macOS 27.0, macCatalyst 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public enum PermissionResult : Swift::Sendable {
  case askToApprove(didSend: Swift::Bool)
  case approveInPerson(approved: Swift::Bool)
  case cancel
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public protocol QuestionTopic : Swift::Decodable, Swift::Encodable {
  static var id: Swift::String { get }
}
@available(iOS 26.2, visionOS 26.2, macOS 26.2, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct SignificantAppUpdateTopic : PermissionKit::QuestionTopic {
  public static var id: Swift::String { fatalError("not implemented") }
  public var description: Swift::String { fatalError("not implemented") }
  public init(description: Swift::String) { fatalError("not implemented") }
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::CommunicationHandle.PermissionKit::Kind : Swift::Equatable {}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::CommunicationHandle.PermissionKit::Kind : Swift::Hashable {}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::CommunicationTopic.PermissionKit::Action : Swift::Equatable {}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::CommunicationTopic.PermissionKit::Action : Swift::Hashable {}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionChoice.PermissionKit::Answer : Swift::Equatable {}
@available(iOS 26, visionOS 26, macOS 26, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionChoice.PermissionKit::Answer : Swift::Hashable {}
@available(iOS 27.0, visionOS 27.0, macOS 27.0, macCatalyst 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionFlow : Swift::Equatable {}
@available(iOS 27.0, visionOS 27.0, macOS 27.0, macCatalyst 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension PermissionKit::PermissionFlow : Swift::Hashable {}

