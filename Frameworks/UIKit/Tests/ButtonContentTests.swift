import Foundation
import UIKit

// A button's title label, image view, subtitle label and symbol configurations, and the fonts of
// a configuration's sizes. The values were observed on the system's UIKit on Mac Catalyst 27.0.

func runButtonContentTests() {
    let system = UIButton(type: .system)
    check(system.titleLabel != nil && system.titleLabel?.font.pointSize == 15 && system.titleLabel?.superview === system,
          "a system button's title label")
    check(system.imageView != nil && system.imageView?.superview === system && system.imageView?.image == nil, "its image view")
    check(system.subtitleLabel == nil, "no subtitle label without a configuration")
    check(!system.isHeld && !system.isHovered, "not held or hovered")
    let custom = UIButton(type: .custom)
    check(custom.titleLabel?.font.pointSize == 18 && custom.titleLabel?.text == nil, "a custom button's title label")

    system.setTitle("Hello", for: .normal)
    system.layoutIfNeeded()
    check(system.titleLabel?.text == "Hello" && system.titleLabel?.isHidden == false, "the label shows the title after layout")
    let before = system.intrinsicContentSize
    system.titleLabel?.font = .systemFont(ofSize: 30)
    check(system.intrinsicContentSize.height > before.height && system.intrinsicContentSize.width > before.width,
          "the label's font sizes the button")
    system.setTitle("Other", for: .normal)
    check(system.titleLabel?.font.pointSize == 30, "a new title keeps the label's font")

    let star = UIImage()
    custom.setImage(star, for: .normal)
    custom.layoutIfNeeded()
    check(custom.imageView?.image === star, "the image view shows the image")
    custom.setTitle("A", for: .normal)
    custom.setTitleShadowColor(.red, for: .normal)
    custom.layoutIfNeeded()
    check(custom.titleLabel?.shadowColor == UIColor.red, "the label takes the title shadow color")

    check(custom.currentPreferredSymbolConfiguration != nil && custom.preferredSymbolConfigurationForImage(in: .normal) != nil,
          "an unspecified symbol configuration when none is set")
    let large = UIImage.SymbolConfiguration(pointSize: 20)
    custom.setPreferredSymbolConfiguration(large, forImageIn: .normal)
    check(custom.preferredSymbolConfigurationForImage(in: .normal) === large && custom.currentPreferredSymbolConfiguration === large,
          "a normal symbol configuration")
    check(custom.preferredSymbolConfigurationForImage(in: .highlighted) === large, "other states take the normal one")

    var configuration = UIButton.Configuration.filled()
    configuration.title = "Title"
    configuration.subtitle = "Sub"
    for (size, title, subtitle) in [(UIButton.Configuration.Size.mini, 15.0, 12.0), (.small, 15, 12), (.medium, 17, 13), (.large, 17, 13)] {
        configuration.buttonSize = size
        let button = UIButton(configuration: configuration)
        button.layoutIfNeeded()
        check(button.titleLabel?.font.pointSize == CGFloat(title) && button.subtitleLabel?.font.pointSize == CGFloat(subtitle)
              && button.titleLabel?.text == "Title" && button.subtitleLabel?.text == "Sub", "the fonts of a configuration's size \(size)")
        check((button.subtitleLabel?.frame.minY ?? 0) > (button.titleLabel?.frame.maxY ?? 0), "the subtitle under the title")
    }
    var plain = UIButton.Configuration.plain()
    plain.title = "T"
    let titled = UIButton(configuration: plain)
    check(titled.subtitleLabel != nil, "a configured button has a subtitle label")
    let width = titled.intrinsicContentSize.width
    plain.showsActivityIndicator = true
    check(UIButton(configuration: plain).intrinsicContentSize.width == width + 20, "an activity indicator takes 20 points")
    plain.showsActivityIndicator = false
    plain.indicator = .popup
    check(UIButton(configuration: plain).intrinsicContentSize.width == width + 16, "a pop-up mark takes 16 points")
}
