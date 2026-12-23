// A slider's track configuration in Swift: a value type over the Objective-C
// configuration and its ticks. How ticks are spread and how a value fits the
// track were recorded from the system's UIKit on Mac Catalyst 27.0.
import Foundation
import UIKitPrivate

@available(iOS 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UISlider {
  /// The ticks of a slider's track, whether the value stops only at them, its neutral value and the
  /// part of the track the value may reach, as fractions of the track.
  public struct TrackConfiguration : Swift.Hashable {
    /// A mark on the track, at a fraction of it.
    public struct Tick : Swift.Hashable {
      /// Where the tick is along the track.
      public let position: Swift.Float
      /// A title for the tick.
      public var title: Swift.String?
      /// An image for the tick.
      public var image: UIImage?

      /// Makes a tick at a position.
      public init(position: Swift.Float, title: Swift.String? = nil, image: UIImage? = nil) {
        self.position = position
        self.title = title
        self.image = image
      }

      /// Ticks are equal when their positions, titles and images are.
      public static func == (a: UISlider.TrackConfiguration.Tick, b: UISlider.TrackConfiguration.Tick) -> Swift.Bool {
        a.position == b.position && a.title == b.title && a.image === b.image
      }

      /// Hashes the position and title.
      public func hash(into hasher: inout Swift.Hasher) {
        hasher.combine(position)
        hasher.combine(title)
      }
      /// The hash of the values.
      public var hashValue: Swift.Int {
        var hasher = Swift.Hasher()
        hash(into: &hasher)
        return hasher.finalize()
      }
    }

    /// Whether the value moves to the nearest tick.
    public var allowsTickValuesOnly: Swift.Bool
    /// The fraction the filled part of the track starts from.
    public var neutralValue: Swift.Float
    /// The fractions of the track the value is meant to stay within.
    public var enabledRange: Swift.ClosedRange<Swift.Float>
    /// The ticks, in order of position.
    public let ticks: [UISlider.TrackConfiguration.Tick]

    /// Makes a configuration with ticks, put in order of position.
    public init(allowsTickValuesOnly: Swift.Bool = true, neutralValue: Swift.Float = 0, enabledRange: Swift.ClosedRange<Swift.Float> = 0...1, ticks: [UISlider.TrackConfiguration.Tick]) {
      self.allowsTickValuesOnly = allowsTickValuesOnly
      self.neutralValue = neutralValue
      self.enabledRange = enabledRange
      self.ticks = SliderTrack.sortedIndices(of: ticks.map { $0.position }).map { ticks[$0] }
    }

    /// Makes a configuration with a number of ticks spread evenly; one tick sits in the middle.
    public init(allowsTickValuesOnly: Swift.Bool = true, neutralValue: Swift.Float = 0, enabledRange: Swift.ClosedRange<Swift.Float> = 0...1, numberOfTicks: Swift.Int) {
      self.init(allowsTickValuesOnly: allowsTickValuesOnly, neutralValue: neutralValue, enabledRange: enabledRange,
                ticks: SliderTrack.evenPositions(count: numberOfTicks).map { Tick(position: $0) })
    }

    /// Configurations are equal when all their values and ticks are.
    public static func == (a: UISlider.TrackConfiguration, b: UISlider.TrackConfiguration) -> Swift.Bool {
      a.allowsTickValuesOnly == b.allowsTickValuesOnly && a.neutralValue == b.neutralValue
        && a.enabledRange == b.enabledRange && a.ticks == b.ticks
    }

    /// Hashes every value and tick.
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(allowsTickValuesOnly)
      hasher.combine(neutralValue)
      hasher.combine(enabledRange.lowerBound)
      hasher.combine(enabledRange.upperBound)
      hasher.combine(ticks)
    }
    /// The hash of the values.
    public var hashValue: Swift.Int {
      var hasher = Swift.Hasher()
      hash(into: &hasher)
      return hasher.finalize()
    }

    /// The Objective-C configuration with the same values.
    func objectiveC() -> __UISliderTrackConfiguration {
      let configuration = __UISliderTrackConfiguration.configuration(ticks: ticks.map {
        __UISliderTick.tick(position: $0.position, title: $0.title, image: $0.image)
      })
      configuration.allowsTickValuesOnly = allowsTickValuesOnly
      configuration.neutralValue = neutralValue
      configuration.maximumEnabledValue = Swift.max(enabledRange.upperBound, configuration.minimumEnabledValue)
      configuration.minimumEnabledValue = enabledRange.lowerBound
      configuration.maximumEnabledValue = enabledRange.upperBound
      return configuration
    }

    /// The configuration with the values of an Objective-C one.
    init(_ configuration: __UISliderTrackConfiguration) {
      self.init(allowsTickValuesOnly: configuration.allowsTickValuesOnly, neutralValue: configuration.neutralValue,
                enabledRange: configuration.minimumEnabledValue...configuration.maximumEnabledValue,
                ticks: configuration.ticks.map { Tick(position: $0.position, title: $0.title, image: $0.image) })
    }
  }

  /// The ticks and limits of the track; nil for a plain track.
  @_Concurrency.MainActor @preconcurrency public var trackConfiguration: UISlider.TrackConfiguration? {
    get { __trackConfiguration.map(TrackConfiguration.init) }
    set { __trackConfiguration = newValue?.objectiveC() }
  }
}
