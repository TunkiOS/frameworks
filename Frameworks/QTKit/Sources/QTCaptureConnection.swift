import Foundation
import QTKitPrivate

/// A stream of media between a session and one of its inputs or outputs.
@objc @implementation
extension QTCaptureConnection {
    @nonobjc final var model: CaptureConnection?
    @nonobjc fileprivate final weak var storedOwner: AnyObject?

    /// The attributes that a connection for sound has, and those of them that can be set.
    @nonobjc fileprivate static let editable: Set<String> = [
        QTCaptureConnectionAudioMasterVolumeAttribute, QTCaptureConnectionAudioVolumesAttribute, QTCaptureConnectionEnabledAudioChannelsAttribute
    ]
    @nonobjc fileprivate static let all = editable.union([
        QTCaptureConnectionAudioAveragePowerLevelsAttribute, QTCaptureConnectionAudioPeakHoldLevelsAttribute
    ])

    @nonobjc convenience init(_ model: CaptureConnection, owner: AnyObject) {
        self.init()
        (self.model, storedOwner) = (model, owner)
        // On the main thread, where programs show formats.
        model.announce = { [weak self] _, change in
            onMainThread {
                guard let self else { return change() }
                let center = NotificationCenter.default
                self.willChangeValue(forKey: "formatDescription")
                center.post(name: .QTCaptureConnectionFormatDescriptionWillChange, object: self)
                change()
                self.didChangeValue(forKey: "formatDescription")
                center.post(name: .QTCaptureConnectionFormatDescriptionDidChange, object: self)
            }
        }
    }

    /// The input or the output the connection is of.
    func owner() -> Any { storedOwner ?? NSNull() }

    func mediaType() -> String? { model?.media.rawValue }

    /// The format of what goes through. Nil if it isn't known yet.
    func formatDescription() -> QTFormatDescription? { model?.format?.formatDescription.map { QTFormatDescription($0) } }

    /// Whether media goes through. It does at first.
    func isEnabled() -> Bool { model?.isEnabled ?? false }

    func setEnabled(_ enabled: Bool) { model?.isEnabled = enabled }

    // MARK: Attributes

    @nonobjc fileprivate final var supported: Set<String> { model?.media == .sound ? Self.all : [] }

    /// All the attributes with their values. Only connections for sound have any.
    func connectionAttributes() -> [AnyHashable: Any] {
        supported.reduce(into: [:]) { $0[$1] = attribute(forKey: $1) }
    }

    /// Sets several at once. If one of them can't be set, none is, and an exception is raised.
    func setConnectionAttributes(_ connectionAttributes: [AnyHashable: Any]) {
        let values = connectionAttributes.compactMap { key, value in (key as? String).map { ($0, value) } }
        guard canSet(values.map(\.0)) else { return }
        for (key, value) in values { set(value, key) }
    }

    /// Whether an attribute can't be set. One there isn't can't be either.
    @objc(attributeIsReadOnly:)
    func attributeIsReadOnly(_ attributeKey: String) -> Bool {
        CaptureAttributes.isReadOnly(attributeKey, editable: supported.intersection(Self.editable))
    }

    @objc(attributeForKey:)
    func attribute(forKey attributeKey: String) -> Any? {
        guard let model, supported.contains(attributeKey) else { return nil }
        switch attributeKey {
        case QTCaptureConnectionAudioAveragePowerLevelsAttribute: return model.levels.average.map { NSNumber(value: Float($0)) }
        case QTCaptureConnectionAudioPeakHoldLevelsAttribute: return model.levels.peak.map { NSNumber(value: Float($0)) }
        case QTCaptureConnectionAudioMasterVolumeAttribute: return NSNumber(value: Float(model.mix.masterVolume))
        case QTCaptureConnectionAudioVolumesAttribute: return model.mix.volumes.map { NSNumber(value: Float($0)) }
        case QTCaptureConnectionEnabledAudioChannelsAttribute: return NSIndexSet(indexSet: IndexSet(model.mix.enabled))
        default: return nil
        }
    }

    /// Sets an attribute. An exception is raised for one that is read-only or that there isn't.
    @objc(setAttribute:forKey:)
    func setAttribute(_ attribute: Any?, forKey key: String) {
        if canSet([key]) { set(attribute, key) }
    }

    /// Lets key-value coding read the attributes by their keys.
    @objc(valueForUndefinedKey:)
    public override func value(forUndefinedKey key: String) -> Any? {
        supported.contains(key) ? attribute(forKey: key) : super.value(forUndefinedKey: key)
    }

    /// Observers of attributes are told when one is set, not once more because that was by its key.
    @objc(automaticallyNotifiesObserversForKey:)
    public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        !all.contains(key) && super.automaticallyNotifiesObservers(forKey: key)
    }

    @objc(setValue:forUndefinedKey:)
    public override func setValue(_ value: Any?, forUndefinedKey key: String) {
        if supported.contains(key) { setAttribute(value, forKey: key) } else { super.setValue(value, forUndefinedKey: key) }
    }
}

extension QTCaptureConnection {
    @nonobjc fileprivate final func canSet(_ keys: [String]) -> Bool {
        do { try CaptureAttributes.check(keys, supported: supported, editable: Self.editable) } catch {
            refuseArgument(error.text)
            return false
        }
        return true
    }

    @nonobjc fileprivate final func set(_ value: Any?, _ key: String) {
        guard let model else { return }
        var mix = model.mix
        func volume(_ number: NSNumber) -> Double { number.doubleValue.isFinite ? max(number.doubleValue, 0) : 0 }
        switch key {
        case QTCaptureConnectionAudioMasterVolumeAttribute:
            guard let number = value as? NSNumber else { return refuseArgument("The master volume must be a number") }
            mix.masterVolume = volume(number)
        case QTCaptureConnectionAudioVolumesAttribute:
            // Channels without one stay as loud as they are.
            guard let numbers = value as? [NSNumber] else { return refuseArgument("The volumes must be an array of numbers") }
            for (index, number) in numbers.enumerated().prefix(mix.volumes.count) { mix.volumes[index] = volume(number) }
        default:
            guard let channels = value as? NSIndexSet else { return refuseArgument("The enabled channels must be an index set") }
            mix.enabled = Set((channels as IndexSet).filter { $0 < mix.volumes.count })
        }
        let center = NotificationCenter.default, info = [QTCaptureConnectionChangedAttributeKey: key]
        willChangeValue(forKey: key)
        center.post(name: .QTCaptureConnectionAttributeWillChange, object: self, userInfo: info)
        model.mix = mix
        didChangeValue(forKey: key)
        center.post(name: .QTCaptureConnectionAttributeDidChange, object: self, userInfo: info)
    }
}
