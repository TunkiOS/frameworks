import Foundation
import QTKitPrivate

/// The samples a track is made of.
@objc @implementation
extension QTMedia {
    @nonobjc fileprivate final var model: MovieTrack?
    @nonobjc fileprivate final weak var owner: QTTrack?

    @nonobjc convenience init(_ model: MovieTrack, of track: QTTrack) {
        self.init()
        (self.model, owner) = (model, track)
    }

    /// The track the media is in.
    func track() -> QTTrack? { owner }

    /// Every attribute with a value.
    func mediaAttributes() -> [AnyHashable: Any] {
        var attributes: [AnyHashable: Any] = [:]
        for key in [QTMediaCreationTimeAttribute, QTMediaDurationAttribute, QTMediaModificationTimeAttribute, QTMediaSampleCountAttribute,
                    QTMediaQualityAttribute, QTMediaTimeScaleAttribute, QTMediaTypeAttribute] { attributes[key] = attribute(forKey: key) }
        return attributes
    }

    /// Sets attributes. Those that can't be set are passed over.
    func setMediaAttributes(_ attributes: [AnyHashable: Any]?) {
        for (key, value) in attributes ?? [:] { if let key = key as? String { setAttribute(value, forKey: key) } }
    }

    /// The value of an attribute, or nil for one the media doesn't have.
    @objc(attributeForKey:)
    func attribute(forKey attributeKey: String) -> Any? {
        guard let model else { return nil }
        switch attributeKey {
        case QTMediaCreationTimeAttribute: return model.mediaCreation
        case QTMediaDurationAttribute: return NSValue(qtTime: QTTime(model.mediaDuration))
        case QTMediaModificationTimeAttribute: return model.mediaModification
        case QTMediaSampleCountAttribute: return NSNumber(value: model.sampleCount)
        case QTMediaQualityAttribute: return NSNumber(value: Int16(clamping: model.quality))
        case QTMediaTimeScaleAttribute: return NSNumber(value: model.mediaScale)
        case QTMediaTypeAttribute: return model.mediaType
        default: return nil
        }
    }

    /// Sets the times the media was made and changed, or its quality. The others say what the
    /// samples are, and can't be set.
    @objc(setAttribute:forKey:)
    func setAttribute(_ value: Any?, forKey attributeKey: String) {
        switch attributeKey {
        case QTMediaCreationTimeAttribute: if let date = value as? Date { model?.mediaCreation = date }
        case QTMediaModificationTimeAttribute: if let date = value as? Date { model?.mediaModification = date }
        case QTMediaQualityAttribute: if let number = value as? NSNumber { model?.quality = number.intValue }
        default: break
        }
    }

    /// Whether the media can be seen, heard, stepped through and so on, by one of the
    /// `QTMediaCharacteristic` constants.
    @objc(hasCharacteristic:)
    func hasCharacteristic(_ characteristic: String) -> Bool { model?.has(characteristic: characteristic) ?? false }
}
