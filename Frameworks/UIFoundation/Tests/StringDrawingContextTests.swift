import Foundation
import CoreGraphics
import UIFoundation
import ObjectiveC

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

/// The properties the system's class has below its public interface, as SwiftUICore uses them: listed by
/// name through the Objective-C runtime on macOS 27.0 and Mac Catalyst 27.0, with each one's type encoding.
func runStringDrawingContextRequestTests() {
    let properties: [(name: String, type: String)] = [
        ("wrapsForTruncationMode", "B"), ("wantsBaselineOffset", "B"), ("wantsScaledLineHeight", "B"),
        ("wantsScaledBaselineOffset", "B"), ("wantsNumberOfLineFragments", "B"), ("cachesLayout", "B"),
        ("hasTruncatedRanges", "B"), ("maximumNumberOfLines", "Q"), ("activeRenderers", "Q"),
        ("numberOfLineFragments", "Q"), ("baselineOffset", "d"), ("firstBaselineOffset", "d"),
        ("scaledLineHeight", "d"), ("scaledBaselineOffset", "d"), ("layout", "@"), ("linkTextAttributesProvider", "@?"),
    ]
    /// A type encoding without the offsets a compiler writes into it.
    func types(_ selector: String) -> String? {
        guard let method = class_getInstanceMethod(NSStringDrawingContext.self, NSSelectorFromString(selector)),
              let encoding = method_getTypeEncoding(method) else { return nil }
        return String(cString: encoding).filter { !$0.isNumber }
    }
    for property in properties {
        let setter = "set" + property.name.prefix(1).uppercased() + property.name.dropFirst() + ":"
        check(types(property.name) == property.type + "@:", "\(property.name) is read as \(property.type): \(types(property.name) ?? "no method")")
        check(types(setter) == "v@:" + property.type, "\(setter) takes \(property.type): \(types(setter) ?? "no method")")
    }

    let context = NSStringDrawingContext()
    check(!context.wrapsForTruncationMode && !context.wantsBaselineOffset && !context.wantsScaledLineHeight
          && !context.wantsScaledBaselineOffset && !context.wantsNumberOfLineFragments && !context.cachesLayout
          && !context.hasTruncatedRanges, "a new context asks for nothing and has cut nothing short")
    check(context.maximumNumberOfLines == 0 && context.activeRenderers == 0 && context.numberOfLineFragments == 0,
          "a new context has no line limit, no renderers and no lines")
    check(context.baselineOffset == 0 && context.firstBaselineOffset == 0 && context.scaledLineHeight == 0
          && context.scaledBaselineOffset == 0, "a new context has no baselines and no scaled line height")
    check(context.layout == nil && context.linkTextAttributesProvider == nil, "a new context has no layout and no block for links")

    context.wrapsForTruncationMode = true
    context.wantsBaselineOffset = true
    context.wantsScaledLineHeight = true
    context.wantsScaledBaselineOffset = true
    context.wantsNumberOfLineFragments = true
    context.cachesLayout = true
    context.hasTruncatedRanges = true
    check(context.wrapsForTruncationMode && context.wantsBaselineOffset && context.wantsScaledLineHeight
          && context.wantsScaledBaselineOffset && context.wantsNumberOfLineFragments && context.cachesLayout
          && context.hasTruncatedRanges, "each switch is kept once set")
    context.wantsBaselineOffset = false
    check(!context.wantsBaselineOffset && context.wrapsForTruncationMode && context.wantsScaledLineHeight,
          "a switch is turned off alone")
    context.maximumNumberOfLines = 3
    context.activeRenderers = 8
    context.numberOfLineFragments = 2
    check(context.maximumNumberOfLines == 3 && context.activeRenderers == 8 && context.numberOfLineFragments == 2,
          "the line limit, the renderers and the line count are kept")
    context.baselineOffset = 25
    context.firstBaselineOffset = 11
    context.scaledLineHeight = 7.5
    context.scaledBaselineOffset = 5.5
    check(context.baselineOffset == 25 && context.firstBaselineOffset == 11 && context.scaledLineHeight == 7.5
          && context.scaledBaselineOffset == 5.5, "the baselines and the scaled line height are kept")
    let kept = NSObject()
    context.layout = kept
    check(context.layout as AnyObject? === kept, "the layout is kept as the object it was given")
    context.layout = nil
    check(context.layout == nil, "the layout is let go")
    var calls = 0
    context.linkTextAttributesProvider = { calls += 1 }
    context.linkTextAttributesProvider?()
    check(calls == 1, "the block for links is kept and handed back")
    context.linkTextAttributesProvider = nil
    check(context.linkTextAttributesProvider == nil, "the block for links is let go")
    check(context.minimumScaleFactor == 0 && context.actualScaleFactor == 0 && context.totalBounds == .zero,
          "none of these changes the scales or the bounds")
}
