import UIKitPrivate
import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UISliderTick {
    @nonobjc final let tickRecord = SliderTickRecord()

    /// Makes a tick at a position, with a title and an image.
    @objc(initWithCompatPosition:title:image:) init(_compatPosition position: Float, title: String?, image: UIImage?) {
        tickRecord.position = position
        tickRecord.title = title
        tickRecord.image = image
        super.init()
    }

    /// Reads a tick from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        tickRecord.position = coder.decodeFloat(forKey: "position")
        tickRecord.title = coder.decodeObject(of: NSString.self, forKey: "title") as String?
        tickRecord.image = coder.decodeObject(of: UIImage.self, forKey: "image")
        super.init()
    }

    /// Writes the tick's position, title and image.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(tickRecord.position, forKey: "position")
        coder.encode(tickRecord.title, forKey: "title")
        if let image = tickRecord.image, image.conforms(to: NSCoding.self) { coder.encode(image, forKey: "image") }
    }

    /// A tick with the same position, title and image.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        __UISliderTick(_compatPosition: tickRecord.position, title: tickRecord.title, image: tickRecord.image)
    }

    /// Where the tick is along the track.
    @objc var position: Float { tickRecord.position }

    /// The tick's title.
    @objc var title: String? {
        get { tickRecord.title }
        set { tickRecord.title = newValue }
    }

    /// The tick's image.
    @objc var image: UIImage? {
        get { tickRecord.image }
        set { tickRecord.image = newValue }
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UISliderTrackConfiguration {
    @nonobjc final let trackRecord = SliderTrackRecord()

    /// Makes a configuration with ticks, put in order of position.
    @objc(initWithCompatTicks:) init(_compatTicks ticks: [__UISliderTick]) {
        let order = SliderTrack.sortedIndices(of: ticks.map { $0.position })
        trackRecord.ticks = order.map { ticks[$0] }
        super.init()
    }

    /// Reads a configuration from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let ticks = coder.decodeObject(forKey: "ticks") as? [__UISliderTick] ?? []
        trackRecord.ticks = SliderTrack.sortedIndices(of: ticks.map { $0.position }).map { ticks[$0] }
        trackRecord.allowsTickValuesOnly = coder.containsValue(forKey: "allowsTickValuesOnly") ? coder.decodeBool(forKey: "allowsTickValuesOnly") : true
        trackRecord.neutralValue = coder.decodeFloat(forKey: "neutralValue")
        trackRecord.minimumEnabledValue = coder.decodeFloat(forKey: "minimumEnabledValue")
        trackRecord.maximumEnabledValue = coder.containsValue(forKey: "maximumEnabledValue") ? coder.decodeFloat(forKey: "maximumEnabledValue") : 1
        super.init()
    }

    /// Writes the configuration's values and ticks.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(trackRecord.ticks as NSArray, forKey: "ticks")
        coder.encode(trackRecord.allowsTickValuesOnly, forKey: "allowsTickValuesOnly")
        coder.encode(trackRecord.neutralValue, forKey: "neutralValue")
        coder.encode(trackRecord.minimumEnabledValue, forKey: "minimumEnabledValue")
        coder.encode(trackRecord.maximumEnabledValue, forKey: "maximumEnabledValue")
    }

    /// A configuration with the same values and copies of the ticks.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UISliderTrackConfiguration(_compatTicks: trackRecord.ticks.map { $0.copy() as! __UISliderTick })
        copy.trackRecord.allowsTickValuesOnly = trackRecord.allowsTickValuesOnly
        copy.trackRecord.neutralValue = trackRecord.neutralValue
        copy.trackRecord.minimumEnabledValue = trackRecord.minimumEnabledValue
        copy.trackRecord.maximumEnabledValue = trackRecord.maximumEnabledValue
        return copy
    }

    /// Whether the value moves to the nearest tick.
    @objc var allowsTickValuesOnly: Bool {
        get { trackRecord.allowsTickValuesOnly }
        set { trackRecord.allowsTickValuesOnly = newValue }
    }

    /// The fraction the filled part starts from.
    @objc var neutralValue: Float {
        get { trackRecord.neutralValue }
        set { trackRecord.neutralValue = newValue }
    }

    /// The bottom of the enabled part of the track.
    /// QUIRK: a bottom above the top stops the program; observed on Mac Catalyst 27.0.
    @objc var minimumEnabledValue: Float {
        get { trackRecord.minimumEnabledValue }
        set {
            precondition(SliderTrack.isValidRange(minimum: newValue, maximum: trackRecord.maximumEnabledValue),
                         "minimumEnabledValue must not be above maximumEnabledValue")
            trackRecord.minimumEnabledValue = newValue
        }
    }

    /// The top of the enabled part of the track.
    /// QUIRK: a top below the bottom stops the program; observed on Mac Catalyst 27.0.
    @objc var maximumEnabledValue: Float {
        get { trackRecord.maximumEnabledValue }
        set {
            precondition(SliderTrack.isValidRange(minimum: trackRecord.minimumEnabledValue, maximum: newValue),
                         "maximumEnabledValue must not be below minimumEnabledValue")
            trackRecord.maximumEnabledValue = newValue
        }
    }

    /// The ticks, in order of position.
    @objc var ticks: [__UISliderTick] { trackRecord.ticks }
}

@available(iOS 26.0, macCatalyst 26.0, *)
extension __UISliderTrackConfiguration {
    /// The configuration's rules, for fitting a value to it.
    @nonobjc var track: SliderTrack {
        SliderTrack(allowsTickValuesOnly: trackRecord.allowsTickValuesOnly, neutralValue: trackRecord.neutralValue,
                    minimumEnabledValue: trackRecord.minimumEnabledValue, maximumEnabledValue: trackRecord.maximumEnabledValue,
                    tickPositions: trackRecord.ticks.map(\.position))
    }
}

/// A slider tick's values, in an object of their own.
final class SliderTickRecord {
    var position: Float = 0
    var title: String?
    var image: UIImage?
}

/// A track configuration's values, in an object of their own.
@available(iOS 26.0, macCatalyst 26.0, *)
final class SliderTrackRecord {
    var ticks: [__UISliderTick] = []
    var allowsTickValuesOnly = true
    var neutralValue: Float = 0
    var minimumEnabledValue: Float = 0
    var maximumEnabledValue: Float = 1
}
