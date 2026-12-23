import Foundation
import UIKit

// Slider track configurations and behavioral styles. The values were observed on the system's UIKit
// on Mac Catalyst 27.0 in the iPad idiom.

func runSliderTrackTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let five = UISlider.TrackConfiguration(numberOfTicks: 5)
    check(five.ticks.map { $0.position } == [0, 0.25, 0.5, 0.75, 1] && five.allowsTickValuesOnly && five.neutralValue == 0
          && five.enabledRange == 0...1, "five ticks from end to end")
    check(UISlider.TrackConfiguration(numberOfTicks: 1).ticks.map { $0.position } == [0.5], "one tick in the middle")
    check(UISlider.TrackConfiguration(numberOfTicks: 0).ticks.isEmpty && UISlider.TrackConfiguration(numberOfTicks: 2).ticks.map { $0.position } == [0, 1],
          "no ticks, and two at the ends")
    let sorted = UISlider.TrackConfiguration(ticks: [.init(position: 1.5), .init(position: -0.5), .init(position: 0.5, title: "a"), .init(position: 0.5)])
    check(sorted.ticks.map { $0.position } == [-0.5, 0.5, 0.5, 1.5], "ticks in order of position, any position kept")

    let objc = __UISliderTrackConfiguration.configuration(numberOfTicks: 4)
    check(objc.ticks.map { $0.position } == [0, Float(1) / 3, Float(2) / 3, 1] && objc.allowsTickValuesOnly
          && objc.minimumEnabledValue == 0 && objc.maximumEnabledValue == 1, "the Objective-C configuration")
    objc.minimumEnabledValue = 0.9
    check(objc.minimumEnabledValue == 0.9 && objc.maximumEnabledValue == 1, "a bottom of the enabled part")
    let copy = objc.copy() as! __UISliderTrackConfiguration
    check(copy !== objc && copy.minimumEnabledValue == 0.9 && copy.ticks.count == 4 && copy.ticks[0] !== objc.ticks[0], "a copy has copied ticks")
    let tick = __UISliderTick.tick(position: 0.5, title: "t", image: nil)
    let tickCopy = tick.copy() as! __UISliderTick
    check(tickCopy !== tick && tickCopy.position == 0.5 && tickCopy.title == "t", "a tick's copy")

    let slider = UISlider()
    check(slider.trackConfiguration == nil, "no configuration at first")
    slider.trackConfiguration = five
    check(slider.trackConfiguration == five, "a configuration is kept")
    slider.minimumValue = 0
    slider.maximumValue = 10
    slider.trackConfiguration = UISlider.TrackConfiguration(numberOfTicks: 3)
    slider.value = 3.3
    check(slider.value == 5, "the value moves to the nearest tick")
    slider.setValue(7.9, animated: false)
    check(slider.value == 10, "and up to the last one")
    slider.trackConfiguration = UISlider.TrackConfiguration(allowsTickValuesOnly: false, neutralValue: 0.5, enabledRange: 0.2...0.8, numberOfTicks: 3)
    slider.value = 9.5
    check(slider.value == 8, "the top of the enabled part holds the value back")
    slider.value = 1
    check(slider.value == 1, "the bottom does not")
    slider.value = 5
    check(slider.value == 5, "values between ticks are kept when ticks are not required")
    slider.trackConfiguration = UISlider.TrackConfiguration(enabledRange: 0.3...0.6, numberOfTicks: 11)
    slider.value = 2.9
    check(slider.value == 3, "the nearest tick")
    slider.value = 10
    check(slider.value == 6, "the nearest tick, within the enabled part")

    check(slider.behavioralStyle == .pad && slider.preferredBehavioralStyle == .automatic, "a slider's behavioral style")
    slider.preferredBehavioralStyle = .mac
    check(slider.preferredBehavioralStyle == .mac && slider.behavioralStyle == .pad, "the Mac style preferred, the iPad style had")
    let button = UIButton(type: .system)
    check(button.behavioralStyle == .pad && button.preferredBehavioralStyle == .automatic, "a button's behavioral style")
    button.preferredBehavioralStyle = .mac
    check(button.behavioralStyle == .pad, "the iPad style had")
}
