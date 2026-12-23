import Foundation
import Symbols
import UIKit

// The Swift overlay of views, view controllers, traits, corners, images and
// presentation, as observed through the system's UIKit on Mac Catalyst 27.0.
// The same file runs against the system's UIKit to check the expectations.

private struct OverlayCountTrait: UITraitDefinition {
    static let defaultValue = 0
}

private struct OverlayNameTrait: UITraitDefinition {
    static let defaultValue: String? = nil
}

private struct OverlayFlagTrait: UITraitDefinition {
    static let defaultValue = false
}

private struct OverlayScaleTrait: UITraitDefinition {
    static let defaultValue = 1.0
}

/// A trait collection's description without its address.
private func traitText(_ traits: UITraitCollection) -> String {
    let text = traits.description
    guard let start = text.range(of: "; ") else { return text }
    return String(text[start.upperBound...].dropLast())
}

@MainActor func runTraitCollectionOverlayTests() {
    let counted = UITraitCollection(OverlayCountTrait.self, value: 3)
    check(counted[OverlayCountTrait.self] == 3, "a Swift trait reads back")
    check(UITraitCollection()[OverlayCountTrait.self] == 0, "an unset Swift trait reads its default")
    check(traitText(counted) == "OverlayCountTrait = 3", "a Swift trait is described by its type's name: \(traitText(counted))")
    check(traitText(UITraitCollection(OverlayCountTrait.self, value: 0)) == "", "setting a Swift trait to its default leaves it out")

    let named = UITraitCollection(OverlayNameTrait.self, value: "x")
    check(named[OverlayNameTrait.self] == "x", "an optional Swift trait reads back")
    check(traitText(named) == "OverlayNameTrait = Optional(x)", "an optional string is described as optional: \(traitText(named))")
    check(traitText(UITraitCollection(OverlayFlagTrait.self, value: true)) == "OverlayFlagTrait = 1", "a Boolean trait is described as a number")
    check(traitText(UITraitCollection(OverlayScaleTrait.self, value: 2.25)) == "OverlayScaleTrait = 2.25", "a Double trait is described as it is")

    let both = UITraitCollection(userInterfaceStyle: .dark).replacing(OverlayCountTrait.self, value: 4)
    check(both.userInterfaceStyle == .dark && both[OverlayCountTrait.self] == 4, "replacing keeps the other traits")
    check(traitText(both) == "UserInterfaceStyle = Dark, OverlayCountTrait = 4", "Swift traits follow the system's: \(traitText(both))")
    check(UITraitCollection(UITraitUserInterfaceStyle.self, value: .light).userInterfaceStyle == .light, "a single system trait by key path")
    check(UITraitCollection().replacing(UITraitHorizontalSizeClass.self, value: .compact).horizontalSizeClass == .compact, "replacing a system trait by key path")

    let changed = both.changedTraits(from: UITraitCollection(userInterfaceStyle: .dark))
    check(changed.contains { $0 == OverlayCountTrait.self }, "changed traits include Swift traits")
    check(!both.changedTraits(from: both).contains { $0 == OverlayCountTrait.self }, "an equal collection changes no Swift trait")
}

@MainActor func runViewOverlayTests() {
    if #available(iOS 26.0, *) { runCornerOverlayTests() }

    // Invalidating.
    final class Watched: UIView {
        var log: [String] = []
        @Invalidating(.layout, .display) var weight = 1
        @Invalidating(.constraints) var stretch = 0
        override func setNeedsLayout() { log.append("layout"); super.setNeedsLayout() }
        override func setNeedsDisplay() { log.append("display"); super.setNeedsDisplay() }
        override func setNeedsUpdateConstraints() { log.append("constraints"); super.setNeedsUpdateConstraints() }
    }
    let watched = Watched()
    watched.log = []
    watched.weight = 2
    check(watched.log == ["layout", "display"], "invalidations run in order: \(watched.log)")
    watched.log = []
    watched.weight = 2
    check(watched.log.isEmpty, "an unchanged value invalidates nothing")
    watched.stretch = 1
    check(watched.log == ["constraints"] && watched.stretch == 1, "the constraints invalidation")

    // Spring animations off a window set the values at once.
    let animated = UIView()
    nonisolated(unsafe) var finished: Bool?
    UIView.animate(springDuration: 0.2, bounce: 0.3) { animated.alpha = 0.5 } completion: { finished = $0 }
    check(animated.alpha == 0.5, "a spring animation sets its values")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
    check(finished != nil, "the completion runs")

    // Configuration states.
    var state = UIViewConfigurationState(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    state.isDisabled = true
    state.isFocused = true
    let stateText = state.description
    check(stateText.hasPrefix("<UIViewConfigurationState: 0x") && stateText.hasSuffix("; UserInterfaceStyle = Dark>; Disabled; Focused>"), "a view state's description: \(stateText)")
    check(state.debugDescription.hasSuffix("Disabled; Focused>") && Mirror(reflecting: state).children.isEmpty, "the debug description and an empty mirror")
    var cell = UICellConfigurationState(traitCollection: UITraitCollection())
    cell.isSelected = true
    cell.isEditing = true
    cell.cellDragState = .lifting
    cell[UIConfigurationStateCustomKey("com.example.k")] = 5
    let cellText = cell.description
    check(cellText.contains("; >; Selected; Editing; cellDragState = Lifting; Custom = {"), "a cell state's description: \(cellText)")
    check(cellText.contains("\"com.example.k\" = 5;"), "custom states are listed")

}

@available(iOS 26.0, *)
@MainActor private func runCornerOverlayTests() {
    // Corner radii.
    check(String(describing: UICornerRadius.fixed(10)) == "UICornerRadius.fixed(radius: 10.0)", "a fixed radius's description")
    check(String(describing: UICornerRadius.containerConcentric()) == "UICornerRadius.containerConcentric(minimumRadius: 0.0)", "a concentric radius's description")
    let literal: UICornerRadius = 3
    check(literal == .fixed(3), "a literal is a fixed radius")
    check(UICornerRadius.containerConcentric() == .containerConcentric(minimum: 0) && UICornerRadius.containerConcentric(minimum: nil) == .containerConcentric(), "no minimum is a minimum of 0")
    check(UICornerRadius.fixed(0) == .fixed(-0.0), "zero radii are equal")
    let radiusChildren = Mirror(reflecting: UICornerRadius.fixed(10)).children.map { "\($0.label ?? "")=\($0.value)" }
    check(radiusChildren == ["representation=fixed(radius: 10.0)"], "a radius's mirror: \(radiusChildren)")

    // Corner configurations.
    check(UICornerConfiguration.capsule(maximumRadius: 20) == .corners(radius: 20), "a capsule with a maximum is fixed corners")
    check(UICornerConfiguration.corners(radius: 8) == .corners(topLeftRadius: 8, topRightRadius: 8, bottomLeftRadius: 8, bottomRightRadius: 8), "one radius for each corner")
    check(UICornerConfiguration.corners(radius: 8) != .uniformCorners(radius: 8), "uniform corners differ from equal corners")
    check(Set([UICornerConfiguration.corners(radius: 8), .uniformCorners(radius: 8)]).count == 2, "they hash apart")
    check(UICornerConfiguration.uniformEdges(topRadius: 4, bottomRadius: 4) != .corners(radius: 4), "uniform edges differ from corners")
    let uniformTop = Mirror(reflecting: UICornerConfiguration.uniformTopRadius(5)).children.first { $0.label == "uniformCorners" }
    check(uniformTop.map { "\($0.value)" } == "[__C.UIRectCorner(rawValue: 3)]", "uniform top groups the top corners: \(uniformTop.map { "\($0.value)" } ?? "none")")
    let description = String(describing: UICornerConfiguration.corners(topLeftRadius: 8, topRightRadius: nil, bottomLeftRadius: nil, bottomRightRadius: nil))
    check(description.hasPrefix("UICornerConfiguration(topLeftRadius: .fixed(radius: 8.0)") && description.contains(".unspecified"), "a configuration's description: \(description)")

    // A view's corners.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    view.cornerConfiguration = .corners(radius: 6)
    check(view.cornerConfiguration == .corners(radius: 6), "a view keeps its corner configuration")
    check(view.layer.cornerCurve == .continuous && view.layer.cornerRadius == 0 && !view.clipsToBounds, "a configuration makes the curve continuous only")
}

@MainActor func runViewControllerOverlayTests() {
    final class Loading: UIViewController {
        var steps: [String] = []
        @ViewLoading var label: UILabel
        override func loadView() { steps.append("load"); view = UIView() }
        override func viewDidLoad() { super.viewDidLoad(); steps.append("didLoad"); label = UILabel() }
    }
    let controller = Loading()
    check(!controller.isViewLoaded, "nothing is loaded at first")
    _ = controller.label
    check(controller.steps == ["load", "didLoad"], "reading a view-loading property loads the view: \(controller.steps)")
    let early = Loading()
    early.label = UILabel()
    check(!early.isViewLoaded, "setting a view-loading property does not load the view")

    if #available(iOS 18.0, *) {
        let presented = UIViewController()
        presented.preferredTransition = .crossDissolve
        check(presented.modalTransitionStyle == .crossDissolve, "the cross-dissolve transition sets the style")
        check(UIViewController.Transition.coverVertical is NSObject, "transitions are objects")
        let options = UIViewController.Transition.ZoomOptions()
        check(options.alignmentRectProvider != nil, "the alignment block is never nil")
        _ = UIViewController.Transition.zoom(sourceViewProvider: { _ in nil })
    }

    let unavailable = UIViewController()
    check(unavailable.contentUnavailableConfiguration == nil, "no content-unavailable configuration at first")
    var empty = UIContentUnavailableConfiguration.empty()
    empty.text = "Nothing"
    unavailable.contentUnavailableConfiguration = empty
    check((unavailable.contentUnavailableConfiguration as? UIContentUnavailableConfiguration)?.text == "Nothing", "the configuration reads back")
    check(unavailable.contentUnavailableConfigurationState.traitCollection == unavailable.traitCollection, "the state carries the traits")
}

@MainActor func runImageAndControlOverlayTests() {
    // Image reader.
    let configuration = UIImageReader.Configuration()
    check(configuration.prefersHighDynamicRange && !configuration.preparesImagesForDisplay && configuration.preferredThumbnailSize == .zero && configuration.pixelsPerInch == 0, "the default configuration")
    check(UIImageReader.default.configuration == configuration, "the default reader's configuration")
    var dense = configuration
    dense.pixelsPerInch = 144
    check(dense != configuration && UIImageReader(configuration: dense).configuration == dense, "a changed configuration")
    check(UIImageReader.default.image(data: Data([1, 2, 3])) == nil, "bad data reads as nil")
    check(UIImageReader.default.image(contentsOf: URL(fileURLWithPath: "/nonexistent/x.png")) == nil, "a missing file reads as nil")
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2)).image { _ in UIColor.red.setFill(); UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 2)) }
    if let png = picture.pngData() {
        var thumbnail = configuration
        thumbnail.preferredThumbnailSize = CGSize(width: 2, height: 2)
        let small = UIImageReader(configuration: thumbnail).image(data: png)
        check(small.map { $0.size.width * $0.scale == 2 && $0.size.height * $0.scale == 1 } == true, "a thumbnail keeps the shape: \(String(describing: small?.size))")
    }

    // Images.
    let plain = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }
    check(plain.baselineOffsetFromBottom == nil, "an image has no baseline at first")
    check(plain.withBaselineOffset(fromBottom: 3).baselineOffsetFromBottom == 3, "a baseline reads back")
    check(plain.withBaselineOffset(fromBottom: 0).baselineOffsetFromBottom == 0, "a zero baseline is kept")
    // Checked only where system symbol images resolve; ours has none yet.
    if UIImage(systemName: "speaker.wave.3") != nil {
        check(UIImage(systemName: "speaker.wave.3", variableValue: 0.5) != nil, "a variable symbol")
    }
    check(UIImage(systemName: "no.such.symbol.here", variableValue: 0.5) == nil && UIImage(named: "no-such-image", variableValue: 0.5) == nil, "missing images are nil")

    // Symbol effects are not drawn off a window.
    let imageView = UIImageView(image: UIImage(systemName: "star"))
    nonisolated(unsafe) var log: [String] = []
    imageView.addSymbolEffect(.bounce) { log.append("bounce \($0.isFinished)") }
    imageView.removeSymbolEffect(ofType: .pulse) { log.append("remove none \($0.isFinished) \($0.sender === imageView)") }
    imageView.addSymbolEffect(.pulse) { log.append("pulse1 \($0.isFinished) \($0.effect is PulseSymbolEffect)") }
    imageView.addSymbolEffect(.pulse) { log.append("pulse2 \($0.isFinished)") }
    imageView.addSymbolEffect(.variableColor) { log.append("variable \($0.isFinished)") }
    imageView.removeSymbolEffect(ofType: .bounce) { log.append("remove bounce \($0.isFinished)") }
    check(log.isEmpty, "completions wait for the main queue")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
    check(log == ["remove none false true", "remove bounce false", "pulse1 false true", "bounce false"], "a second pulse ends the first, and ended effects follow the removals: \(log)")
    log = []
    imageView.removeAllSymbolEffects()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
    check(log == ["pulse2 false", "variable false"], "removing every effect ends them in order: \(log)")
    log = []
    // Checked only where system symbol images resolve; ours has none yet.
    if let next = UIImage(systemName: "star.fill") {
        imageView.setSymbolImage(next, contentTransition: .replace) { _ in log.append("set") }
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        check(imageView.image == next && log.isEmpty, "a symbol transition shows the new image and runs no completion: \(log)")
    }

    if #available(iOS 26.0, *) {
        let replace = UISymbolContentTransition(.replace)
        check(replace.options == .default && replace.contentTransition is ReplaceSymbolEffect, "a transition keeps its effect and default options")
        let fast = UISymbolContentTransition(.automatic, options: .speed(2))
        check(fast.options == .speed(2) && fast.contentTransition is AutomaticSymbolEffect, "a transition keeps its options")
    }

    // Sheets.
    let sheet = UISheetPresentationController(presentedViewController: UIViewController(), presenting: nil)
    check(sheet.preferredCornerRadius == nil, "no preferred corner radius at first")
    sheet.preferredCornerRadius = 12
    check(sheet.preferredCornerRadius == 12, "a corner radius reads back")
    sheet.preferredCornerRadius = nil
    check(sheet.preferredCornerRadius == nil, "nil clears it")
    let custom = UISheetPresentationController.Detent.custom { _ in 100 }
    check(custom.identifier.rawValue.hasPrefix("com.apple.UIKit.dynamic."), "an unnamed detent gets a unique identifier: \(custom.identifier.rawValue)")

    // Controls.
    check(UIButton().pointerStyleProvider == nil, "no pointer style block at first")
    let button = UIButton()
    button.pointerStyleProvider = { _, _, _ in nil }
    check(button.pointerStyleProvider != nil, "a pointer style block is kept")
    let paste = UIPasteControl.Configuration()
    check(paste.cornerStyle == .medium, "a paste control's corners are medium at first")
    paste.cornerStyle = .capsule
    check(paste.cornerStyle == .capsule, "a corner style reads back")
    check(UIPasteConfiguration(forAccepting: String.self).acceptableTypeIdentifiers.contains("public.utf8-plain-text"), "a bridged type's identifiers")
    if #available(iOS 18.0, *) {
        let fonts = UIFontPickerViewController.Configuration()
        check(fonts.languageFilter == nil, "no language filter at first")
        fonts.languageFilter = #Predicate<[String]> { $0.contains("en") }
        check(fonts.languageFilter != nil, "a language filter is kept")
    }
    check(!UIVideoAtPathIsCompatibleWithSavedPhotosAlbum("/nonexistent/movie.mov"), "no video can be saved")
}
