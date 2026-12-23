import Foundation
import UIKit

// The system's color transformers. The values were observed on the system's UIKit on Mac Catalyst 27.0
// by passing colors through them.

private func components(_ color: UIColor) -> [CGFloat] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha].map { ($0 * 1000).rounded() / 1000 }
}

func runColorTransformerTests() {
    let gray = UIConfigurationColorTransformer.grayscale
    check(components(gray(.red)) == [0.498, 0.498, 0.498, 1], "red in gray: \(components(gray(.red)))")
    check(components(gray(.green)) == [0.862, 0.862, 0.862, 1] || components(gray(.green)) == [0.863, 0.863, 0.863, 1],
          "green in gray: \(components(gray(.green)))")
    check(components(gray(.blue)) == [0.298, 0.298, 0.298, 1], "blue in gray: \(components(gray(.blue)))")
    check(components(gray(UIColor(white: 0.3, alpha: 1))) == [0.584, 0.584, 0.584, 1], "a gray is lighter")
    check(components(gray(UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5))) == [0.644, 0.644, 0.644, 0.5], "alpha is kept")
    check(components(gray(.white)) == [1, 1, 1, 1] && components(gray(.black)) == [0, 0, 0, 1], "white and black stay")
    let tint = UIConfigurationColorTransformer.preferredTint
    check(components(tint(.red)) == components(.red) && components(tint(UIColor(white: 0.3, alpha: 0.2))) == components(UIColor(white: 0.3, alpha: 0.2)),
          "the preferred tint is the color given")
    let mono = UIConfigurationColorTransformer.monochromeTint
    check(components(mono(.red)) == [0, 0, 0, 0.498] && components(mono(.white)) == [0, 0, 0, 0.498], "monochrome is translucent black")
}
