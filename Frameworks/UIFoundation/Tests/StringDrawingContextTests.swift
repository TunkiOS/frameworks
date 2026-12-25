import Foundation
import CoreGraphics
import UIFoundation

func runStringDrawingContextTests() {
    let context = NSStringDrawingContext()
    check(context.minimumScaleFactor == 0 && context.actualScaleFactor == 0 && context.totalBounds == .zero, "a new context has no scales and no bounds")
    context.minimumScaleFactor = 0.5
    check(context.minimumScaleFactor == 0.5 && context.actualScaleFactor == 0, "the smallest scale is kept, and is not the scale used")
    // Measuring is AppKit's and UIKit's: the system's is linked when the system's classes are tested, and
    // neither is loaded when this repository's are, where what a measuring writes is written directly.
    let measure = NSSelectorFromString("boundingRectWithSize:options:context:")
    let text = NSAttributedString(string: "Hello world")
    if !testsThisRepository, text.responds(to: measure) {
        typealias Measure = @convention(c) (AnyObject, Selector, CGSize, Int, AnyObject?) -> CGRect
        let usesLineFragmentOrigin = 1
        let rect = unsafeBitCast(text.method(for: measure), to: Measure.self)(text, measure, CGSize(width: 1000, height: 1000), usesLineFragmentOrigin, context)
        check(rect.width > 0 && rect.height > 0, "the text has a size: \(rect)")
        check(context.actualScaleFactor == 1 && context.totalBounds == rect && context.minimumScaleFactor == 0.5,
              "a measuring that shrank nothing records the scale 1 and its bounds: \(context.actualScaleFactor), \(context.totalBounds)")
    } else if testsThisRepository {
        context._compatRecordScaleFactor(1, totalBounds: CGRect(x: 0, y: -3, width: 100, height: 14))
        check(context.actualScaleFactor == 1 && context.totalBounds == CGRect(x: 0, y: -3, width: 100, height: 14) && context.minimumScaleFactor == 0.5,
              "a measuring's scale and bounds are recorded")
    } else {
        check(false, "the system's attributed strings can be measured")
    }
}
