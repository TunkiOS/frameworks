import Foundation
import CoreGraphics
import UIFoundation

func runStringDrawingContextTests() {
    let context = NSStringDrawingContext()
    check(context.minimumScaleFactor == 0 && context.actualScaleFactor == 0 && context.totalBounds == .zero, "a new context has no scales and no bounds")
    context.minimumScaleFactor = 0.5
    check(context.minimumScaleFactor == 0.5 && context.actualScaleFactor == 0, "the smallest scale is kept, and is not the scale used")
    guard testsThisRepository else { return }
    context._compatRecordScaleFactor(1, totalBounds: CGRect(x: 0, y: -3, width: 100, height: 14))
    check(context.actualScaleFactor == 1 && context.totalBounds == CGRect(x: 0, y: -3, width: 100, height: 14) && context.minimumScaleFactor == 0.5,
          "a measuring's scale and bounds are recorded")
}
