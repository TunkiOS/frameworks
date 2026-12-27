// CloudKit's Swift API for subscriptions, notification info and shares:
// their identifiers and keys as Swift types, the share observer's blocks
// as Results, and sharing through Transferable and NSItemProvider.

import CoreTransferable
import Foundation
import UniformTypeIdentifiers

// MARK: - Subscriptions

extension CKSubscription {
    /// The type of this object's identifier.
    public typealias ID = String

    /// The subscription's identifier.
    public var subscriptionID: CKSubscription.ID {
        __subscriptionID
    }
}

extension CKSubscription: @unchecked Sendable {}

extension CKDatabaseSubscription {
    /// Creates a subscription to changes in a database.
    convenience public init(subscriptionID: CKSubscription.ID) {
        self.init(__subscriptionID: subscriptionID)
    }

    /// The record type.
    public var recordType: CKRecord.RecordType? {
        get { __recordType }
        set { __recordType = newValue }
    }
}

extension CKDatabaseSubscription: @unchecked Sendable {}

extension CKQuerySubscription {
    /// Creates a subscription to changes to the records a query matches.
    convenience public init(recordType: CKRecord.RecordType, predicate: NSPredicate, subscriptionID: CKSubscription.ID, options querySubscriptionOptions: CKQuerySubscription.Options = [.firesOnRecordCreation, .firesOnRecordUpdate, .firesOnRecordDeletion]) {
        self.init(__recordType: recordType, predicate: predicate, subscriptionID: subscriptionID, options: querySubscriptionOptions)
    }

    /// The record type.
    public var recordType: CKRecord.RecordType? {
        __recordType
    }
}

extension CKQuerySubscription: @unchecked Sendable {}

extension CKRecordZoneSubscription {
    /// Creates a subscription to changes in one record zone.
    convenience public init(zoneID: CKRecordZone.ID, subscriptionID: CKSubscription.ID) {
        self.init(__zoneID: zoneID, subscriptionID: subscriptionID)
    }

    /// The record type.
    public var recordType: CKRecord.RecordType? {
        get { __recordType }
        set { __recordType = newValue }
    }
}

extension CKRecordZoneSubscription: @unchecked Sendable {}

extension CKSubscription.NotificationInfo {
    /// The record field keys whose values fill the alert text's placeholders.
    public var alertLocalizationArgs: [CKRecord.FieldKey]? {
        get { __alertLocalizationArgs }
        set { __alertLocalizationArgs = newValue }
    }

    /// The record field keys whose values fill the title's placeholders.
    public var titleLocalizationArgs: [CKRecord.FieldKey]? {
        get { __titleLocalizationArgs }
        set { __titleLocalizationArgs = newValue }
    }

    /// The record field keys whose values fill the subtitle's placeholders.
    public var subtitleLocalizationArgs: [CKRecord.FieldKey]? {
        get { __subtitleLocalizationArgs }
        set { __subtitleLocalizationArgs = newValue }
    }

    /// The field keys to return; nil returns all of them.
    public var desiredKeys: [CKRecord.FieldKey]? {
        get { __desiredKeys }
        set { __desiredKeys = newValue }
    }

    /// Creates notification settings for the alert, badge, sound and silent-push options.
    convenience public init(alertBody: String? = nil, alertLocalizationKey: String? = nil, alertLocalizationArgs: [CKRecord.FieldKey] = [], title: String? = nil, titleLocalizationKey: String? = nil, titleLocalizationArgs: [CKRecord.FieldKey] = [], subtitle: String? = nil, subtitleLocalizationKey: String? = nil, subtitleLocalizationArgs: [CKRecord.FieldKey] = [], alertActionLocalizationKey: String? = nil, alertLaunchImage: String? = nil, soundName: String? = nil, desiredKeys: [CKRecord.FieldKey] = [], shouldBadge: Bool = false, shouldSendContentAvailable: Bool = false, shouldSendMutableContent: Bool = false, category: String? = nil, collapseIDKey: String? = nil) {
        self.init()
        self.alertBody = alertBody
        self.alertLocalizationKey = alertLocalizationKey
        self.alertLocalizationArgs = alertLocalizationArgs
        self.title = title
        self.titleLocalizationKey = titleLocalizationKey
        self.titleLocalizationArgs = titleLocalizationArgs
        self.subtitle = subtitle
        self.subtitleLocalizationKey = subtitleLocalizationKey
        self.subtitleLocalizationArgs = subtitleLocalizationArgs
        self.alertActionLocalizationKey = alertActionLocalizationKey
        self.alertLaunchImage = alertLaunchImage
        self.soundName = soundName
        self.desiredKeys = desiredKeys
        self.shouldBadge = shouldBadge
        self.shouldSendContentAvailable = shouldSendContentAvailable
        self.shouldSendMutableContent = shouldSendMutableContent
        self.category = category
        self.collapseIDKey = collapseIDKey
    }
}

extension CKSubscription.NotificationInfo: @unchecked Sendable {}

// MARK: - Shares

extension CKShare {
    /// Keys of the fields CloudKit itself maintains.
    public enum SystemFieldKey {
        /// The key of a share's title field.
        public static let title: CKRecord.FieldKey = CKShareTitleKey
        /// The key of a share's thumbnail image data field.
        public static let thumbnailImageData: CKRecord.FieldKey = CKShareThumbnailImageDataKey
        /// The key of a share's type field.
        public static let shareType: CKRecord.FieldKey = CKShareTypeKey
    }
}

extension CKShare.SystemFieldKey: Sendable {}

extension CKShare: @unchecked Sendable {}

/// The record type of shares.
public let CKRecordTypeShare: String = __CKRecordTypeShare
/// The key of a share's title field.
public let CKShareTitleKey: String = __CKShareTitleKey
/// The key of a share's thumbnail image data field.
public let CKShareThumbnailImageDataKey: String = __CKShareThumbnailImageDataKey
/// The key of a share's type field.
public let CKShareTypeKey: String = __CKShareTypeKey

extension CKShare {
    /// The one-time URL for a participant to join the share, if it has one.
    @available(macOS 15.0, macCatalyst 18.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public func oneTimeURL(for participantID: CKShare.Participant.ID) -> URL? {
        __oneTimeURL(forParticipantID: participantID)
    }
}

extension CKShare.Metadata: @unchecked Sendable {}

extension CKShare.Participant {
    /// Another name for `CKShare.ParticipantAcceptanceStatus`.
    public typealias AcceptanceStatus = CKShare.ParticipantAcceptanceStatus
    /// Another name for `CKShare.ParticipantPermission`.
    public typealias Permission = CKShare.ParticipantPermission
    /// Another name for `CKShare.ParticipantRole`.
    public typealias Role = CKShare.ParticipantRole
    /// Another name for `CKShare.ParticipantType`.
    @available(macOS, introduced: 10.12, obsoleted: 26.0)
    @available(iOS, introduced: 10.0, obsoleted: 26.0)
    @available(tvOS, introduced: 10.0, obsoleted: 26.0)
    @available(watchOS, introduced: 3.0, obsoleted: 26.0)
    public typealias ParticipantType = CKShare.ParticipantType
}

extension CKShare.Participant {
    /// The type of this object's identifier.
    public typealias ID = String
}

extension CKShare.Participant {
    /// The participant's identifier.
    @available(macOS 12.0, macCatalyst 15.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    final public var participantID: CKShare.Participant.ID {
        __participantID
    }
}

extension CKShare.Participant: @unchecked Sendable {}

/// The older, underscore-separated name for `CKShare.ParticipantAcceptanceStatus`.
public typealias CKShare_Participant_AcceptanceStatus = CKShare.ParticipantAcceptanceStatus
/// The older, underscore-separated name for `CKShare.ParticipantPermission`.
public typealias CKShare_Participant_Permission = CKShare.ParticipantPermission
/// The older, underscore-separated name for `CKShare.ParticipantRole`.
public typealias CKShare_Participant_Role = CKShare.ParticipantRole
/// The older, underscore-separated name for `CKShare.ParticipantType`.
@available(macOS, introduced: 10.12, obsoleted: 26.0)
@available(iOS, introduced: 10.0, obsoleted: 26.0)
@available(tvOS, introduced: 10.0, obsoleted: 26.0)
@available(watchOS, introduced: 3.0, obsoleted: 26.0)
public typealias CKShare_Participant_ParticipantType = CKShare.ParticipantType

/// The data a share is handed over as: its URL's text.
@available(macOS 13.0, iOS 16.0, *)
private func shareData(_ share: CKShare) throws -> Data {
    guard let url = share.url else { throw CKError(.internalError) }
    return Data(url.absoluteString.utf8)
}

/// Shares an item through CloudKit when it is transferred (dragged or
/// shared): the share is made, or the existing one given, and handed over
/// as its URL.
@available(macOS 13.0, iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct CKShareTransferRepresentation<Item>: TransferRepresentation where Item: Transferable {
    private let exporter: @Sendable (Item) throws -> ExportedShare

    /// Creates the representation from a closure that makes the exported share for an item.
    public init(exporter: @escaping @Sendable (Item) throws -> ExportedShare) {
        self.exporter = exporter
    }

    /// The transfer representation of the share, exporting it as a URL.
    public var body: some TransferRepresentation {
        let exporter = self.exporter
        return DataRepresentation<Item>(exportedContentType: .url) { item in
            try await exporter(item).share()
        }
    }

    /// The share an item is transferred as.
    public struct ExportedShare: Transferable, Sendable {
        private let make: @Sendable () async throws -> CKShare
        let container: CKContainer
        let allowedSharingOptions: CKAllowedSharingOptions

        private init(container: CKContainer, allowedSharingOptions: CKAllowedSharingOptions, make: @escaping @Sendable () async throws -> CKShare) {
            self.container = container
            self.allowedSharingOptions = allowedSharingOptions
            self.make = make
        }

        func share() async throws -> Data {
            try shareData(await make())
        }

        /// An exported share made by running a handler when the item is transferred. The error,
        /// if any, is thrown.
        public static func prepareShare(container: CKContainer, allowedSharingOptions: CKAllowedSharingOptions = CKAllowedSharingOptions.standard, preparationHandler: @escaping @Sendable () async throws -> CKShare) -> ExportedShare {
            ExportedShare(container: container, allowedSharingOptions: allowedSharingOptions, make: preparationHandler)
        }

        /// An exported share that wraps a share which already exists.
        public static func existing(_ share: CKShare, container: CKContainer, allowedSharingOptions: CKAllowedSharingOptions = CKAllowedSharingOptions.standard) -> ExportedShare {
            ExportedShare(container: container, allowedSharingOptions: allowedSharingOptions, make: { share })
        }

        /// The transfer representation of an exported share, exporting it as a URL.
        public static var transferRepresentation: some TransferRepresentation {
            DataRepresentation<ExportedShare>(exportedContentType: .url) { exported in
                try await exported.share()
            }
        }
    }
}

@available(macOS 13.0, iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension NSItemProvider {
    /// Offers a share the handler makes when it is asked for. The
    /// Objective-C methods have these methods' Swift names, so they are
    /// called through their implementations.
    public func registerCKShare(container: CKContainer, allowedSharingOptions: CKAllowedSharingOptions = CKAllowedSharingOptions.standard, preparationHandler: @escaping @Sendable () async throws -> CKShare) {
        let handler: @convention(block) (@escaping @convention(block) (CKShare?, NSError?) -> Void) -> Void = { completion in
            nonisolated(unsafe) let completion = completion
            Task {
                do {
                    completion(try await preparationHandler(), nil)
                } catch {
                    completion(nil, error as NSError)
                }
            }
        }
        let selector = NSSelectorFromString("registerCKShareWithContainer:allowedSharingOptions:preparationHandler:")
        typealias Method = @convention(c) (NSItemProvider, Selector, CKContainer, CKAllowedSharingOptions, @convention(block) (@escaping @convention(block) (CKShare?, NSError?) -> Void) -> Void) -> Void
        unsafeBitCast(method(for: selector), to: Method.self)(self, selector, container, allowedSharingOptions, handler)
    }

    /// Registers a share, or one made on demand, as content the item provider can supply.
    public func registerCKShare(_ share: CKShare, container: CKContainer, allowedSharingOptions: CKAllowedSharingOptions = CKAllowedSharingOptions.standard) {
        let selector = NSSelectorFromString("registerCKShare:container:allowedSharingOptions:")
        typealias Method = @convention(c) (NSItemProvider, Selector, CKShare, CKContainer, CKAllowedSharingOptions) -> Void
        unsafeBitCast(method(for: selector), to: Method.self)(self, selector, share, container, allowedSharingOptions)
    }
}

// MARK: - The system sharing observer

@available(macOS 13.0, macCatalyst 16.0, iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension CKSystemSharingUIObserver {
    @preconcurrency public var systemSharingUIDidSaveShareBlock: (@Sendable (_ recordID: CKRecord.ID, _ saveResult: Result<CKShare, any Error>) -> Void)? {
        get { __systemSharingUIDidSaveShareBlock.map { block in { id, result in let (s, e) = parts(result); block(id, s, e) } } }
        set { __systemSharingUIDidSaveShareBlock = newValue.map { block in { id, share, error in block(id, result(share, error)) } } }
    }

    @preconcurrency public var systemSharingUIDidStopSharingBlock: (@Sendable (_ recordID: CKRecord.ID, _ deleteResult: Result<Void, any Error>) -> Void)? {
        get { __systemSharingUIDidStopSharingBlock.map { block in { id, result in block(id, parts(result).1) } } }
        set { __systemSharingUIDidStopSharingBlock = newValue.map { block in { id, error in block(id, result(error)) } } }
    }
}

@available(macOS 13.0, macCatalyst 16.0, iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension CKSystemSharingUIObserver: @unchecked Sendable {}
