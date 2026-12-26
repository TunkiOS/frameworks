import Foundation
import QuartzCore
import UIKit

// Blur, vibrancy and corner configurations as they are drawn. The colors were
// recorded on Mac Catalyst 27.0 by rendering the same views over one color
// with CARenderer; the radii by reading their layers.

private let side: CGFloat = 200

@MainActor private func drawn(_ view: UIView) -> UIImage {
    view.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
        _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
}

private func alike(_ a: [Int], _ b: [Int], _ tolerance: Int = 4) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

@MainActor private func ground(_ color: UIColor, dark: Bool = false) -> UIView {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: side, height: side))
    view.overrideUserInterfaceStyle = dark ? .dark : .light
    view.backgroundColor = color
    return view
}

@MainActor private func effect(_ effect: UIVisualEffect?, in superview: UIView, _ frame: CGRect? = nil) -> UIVisualEffectView {
    let view = UIVisualEffectView(effect: effect)
    view.frame = frame ?? superview.bounds
    superview.addSubview(view)
    return view
}

@MainActor func runEffectDrawingTests() {
    runBlurDrawingTests()
    runVibrancyDrawingTests()
    runMovingEffectTests()
    runEffectsInMaskTests()
    if #available(iOS 26.0, macCatalyst 26.0, *) { runCornerConfigurationTests() }
}

@MainActor private func runBlurDrawingTests() {
    let red = UIColor.red, blue = UIColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1)
    for (style, overRed, overBlue) in [(UIBlurEffect.Style.extraLight, [249, 198, 198], [198, 225, 249]), (.light, [255, 77, 77], [77, 172, 255]),
                                       (.dark, [89, 20, 20], [20, 57, 89]), (.systemThinMaterialLight, [249, 81, 80], [103, 183, 249]),
                                       (.systemMaterialLight, [241, 148, 148], [148, 203, 241]), (.systemChromeMaterialLight, [253, 202, 202], [213, 228, 243]),
                                       (.systemMaterialDark, [126, 28, 28], [28, 80, 126]), (.systemThickMaterialDark, [104, 32, 32], [32, 70, 104])] {
        for (color, levels) in [(red, overRed), (blue, overBlue)] {
            let view = ground(color)
            _ = effect(UIBlurEffect(style: style), in: view)
            let got = pixel(drawn(view), 100, 100)
            check(alike(got, levels), "a blur of style \(style.rawValue) shows what is behind it: \(got), not \(levels)")
        }
    }

    // Some styles follow the interface, also when it changes in a window.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: side, height: side))
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    let view = ground(red), adapting = effect(UIBlurEffect(style: .systemMaterial), in: view)
    window.addSubview(view)
    var got = pixel(drawn(view), 100, 100)
    check(alike(got, [241, 148, 148]), "a material is light in a light interface: \(got)")
    view.overrideUserInterfaceStyle = .dark
    got = pixel(drawn(view), 100, 100)
    check(alike(got, [126, 28, 28]), "and dark in a dark one: \(got)")
    adapting.effect = UIBlurEffect(style: .regular)
    got = pixel(drawn(view), 100, 100)
    check(alike(got, [89, 20, 20]), "as is the regular style: \(got)")
    adapting.effect = nil
    check(pixel(drawn(view), 100, 100) == [255, 0, 0, 255], "no effect shows what is behind as it is")

    // The blur mixes what is around, and content lies over it.
    let halves = ground(.white), lower = UIView(frame: CGRect(x: 0, y: 100, width: 200, height: 100))
    lower.backgroundColor = .black
    halves.addSubview(lower)
    let blurred = effect(UIBlurEffect(style: .light), in: halves, CGRect(x: 50, y: 50, width: 100, height: 100))
    let content = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    content.backgroundColor = .green
    blurred.contentView.addSubview(content)
    var image = drawn(halves)
    let at = [60, 90, 99, 110, 140].map { pixel(image, 100, $0)[0] }
    check(zip(at, at.dropFirst()).allSatisfy { $0 > $1 } && abs(at[2] - 168) < 8, "an edge behind a blur is soft: \(at)")
    check(pixel(image, 20, 99)[0] == 255 && pixel(image, 20, 101)[0] == 0, "but not beside it")
    check(pixel(image, 55, 55) == [0, 255, 0, 255], "the content is not blurred")
    blurred.alpha = 0.5
    let half = pixel(drawn(halves), 100, 140)[0]
    check(abs(half - at[4] / 2) < 4, "a view half transparent lets the unblurred through: \(half)")
    blurred.alpha = 1
    blurred.layer.cornerRadius = 50
    check(pixel(drawn(halves), 146, 146)[0] > 40, "a corner radius alone leaves the blur's corners")
    blurred.clipsToBounds = true
    image = drawn(halves)
    check(pixel(image, 146, 146)[0] == 0 && pixel(image, 100, 140)[0] > 40, "clipping cuts them")
    let picture = drawn(blurred)
    check(picture.size == CGSize(width: 100, height: 100), "a view can be drawn without what is behind it")
}

@MainActor private func runVibrancyDrawingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: side, height: side))
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    /// White content on the left half of a vibrant view over a blur.
    func shown(_ color: UIColor, _ blur: UIBlurEffect.Style, _ style: UIVibrancyEffectStyle?, dark: Bool = false) -> UIImage {
        let view = ground(color, dark: dark), blurred = UIBlurEffect(style: blur), under = effect(blurred, in: view)
        let vibrant = effect(style.map { UIVibrancyEffect(blurEffect: blurred, style: $0) } ?? UIVibrancyEffect(blurEffect: blurred), in: under.contentView, view.bounds)
        let content = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
        content.backgroundColor = .white
        vibrant.contentView.addSubview(content)
        window.addSubview(view)
        defer { view.removeFromSuperview() }
        return drawn(view)
    }
    let sand = UIColor(red: 0.9, green: 0.6, blue: 0.3, alpha: 1)
    for (blur, style, overRed, overSand) in [(UIBlurEffect.Style.extraLight, UIVibrancyEffectStyle?.none, [231, 28, 28], [230, 142, 32]),
                                             (.light, nil, [255, 0, 0], [254, 125, 0]), (.dark, nil, [247, 55, 55], [247, 163, 64]),
                                             (.systemMaterialDark, .label, [255, 255, 255], [255, 255, 255]),
                                             (.systemMaterialDark, .secondaryLabel, [255, 121, 121], [234, 167, 87]),
                                             (.systemMaterialDark, .fill, [255, 105, 105], [237, 159, 66]),
                                             (.systemMaterialDark, .separator, [232, 65, 65], [200, 124, 34]),
                                             (.systemThinMaterialDark, .tertiaryFill, [208, 44, 44], [201, 130, 49]),
                                             (.systemChromeMaterialDark, .fill, [173, 134, 134], [163, 152, 140])] {
        for (color, levels) in [(UIColor.red, overRed), (sand, overSand)] {
            let got = pixel(shown(color, blur, style), 50, 100)
            check(alike(got, levels, 6), "vibrancy \(style?.rawValue ?? -1) over \(blur.rawValue): \(got), not \(levels)")
        }
    }
    let beside = pixel(shown(.red, .systemMaterialDark, .fill), 150, 100)
    check(alike(beside, [126, 28, 28]), "nothing of it shows beside the content: \(beside)")
    let dark = pixel(shown(.red, .systemMaterial, .secondaryLabel, dark: true), 50, 100)
    check(alike(dark, [255, 121, 121], 6), "vibrancy follows the interface: \(dark)")

    let view = UIVisualEffectView(effect: UIVibrancyEffect(blurEffect: UIBlurEffect(style: .light)))
    check(view.contentView.tintColor.isEqual(UIColor(white: 1, alpha: 1)), "vibrant content is tinted white")
    view.effect = UIVibrancyEffect(blurEffect: UIBlurEffect(style: .systemMaterialLight), style: .label)
    check(view.contentView.tintColor.isEqual(UIColor(white: 0, alpha: 0.96)), "and labels over a light material almost black")
    view.effect = nil
    check(view.contentView.tintColor.isEqual(UIView().tintColor), "a view without the effect tints as others do")
}

/// Effect views drawn while an animation moves them, or a view that they are in.
@MainActor private func runMovingEffectTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: side, height: side))
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    for style in [UIBlurEffect.Style.light, .dark] {
        for (movesSuperview, isVibrant) in [(false, false), (true, false), (false, true), (true, true)] {
            let view = ground(.red), holder = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
            view.addSubview(holder)
            let blur = UIBlurEffect(style: style), moved = effect(blur, in: holder)
            if isVibrant {
                let content = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 20))
                content.backgroundColor = .white
                effect(UIVibrancyEffect(blurEffect: blur), in: moved.contentView, holder.bounds).contentView.addSubview(content)
            }
            window.addSubview(view)
            view.layoutIfNeeded()
            let target: UIView = movesSuperview ? holder : moved
            UIView.animate(withDuration: 5, delay: 0, options: .curveLinear) { target.frame.origin.x = 120 }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
            let image = drawn(view), levels = style == .light ? [255, 77, 77] : [89, 20, 20]
            let shown = (0..<200).filter { alike(pixel(image, $0, 60), levels) }
            let name = "\(movesSuperview ? "the superview of " : "")an effect view of style \(style.rawValue)\(isVibrant ? " with vibrancy" : "")"
            check(abs(shown.count - 80) <= 2 && shown.last.map { $0 - shown[0] + 1 } == shown.count, "\(name) shows whole while it moves: \(shown.count)")
            check((shown.first ?? 0) > 0 && (shown.last ?? 199) < 199, "and on its way: from \(shown.first ?? -1)")
            view.removeFromSuperview()
        }
    }
}

/// Two effect views in a view with a mask, the first larger than what the mask lets through.
@MainActor private func runEffectsInMaskTests() {
    let view = ground(.red), upper = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100)), masked = UIView(frame: view.bounds)
    upper.backgroundColor = .blue
    view.addSubview(upper)
    view.addSubview(masked)
    let mask = CALayer()
    mask.frame = CGRect(x: 0, y: 0, width: 200, height: 120)
    mask.backgroundColor = UIColor.black.cgColor
    masked.layer.mask = mask
    _ = effect(UIBlurEffect(style: .light), in: masked)
    _ = effect(UIBlurEffect(style: .dark), in: masked, CGRect(x: 150, y: 0, width: 20, height: 200))
    let both = drawn(view)
    masked.layer.mask = nil
    let unmasked = drawn(view)
    for y in [10, 60, 85, 95, 105, 115] {
        let got = pixel(both, 160, y), whole = pixel(unmasked, 160, y)
        check(alike(got, whole, 6), "a second effect view in a masked view, at \(y): \(got), not \(whole)")
    }
    check(pixel(both, 160, 150) == [255, 0, 0, 255], "the mask cuts both")
}

@available(iOS 26.0, macCatalyst 26.0, *)
@MainActor private func runCornerConfigurationTests() {
    /// The radii of a view's layer: top left, top right, bottom left, bottom right.
    func radii(_ view: UIView) -> [CGFloat] {
        let four = view.layer.cornerRadii
        return [four.minXMinY.width, four.maxXMinY.width, four.minXMaxY.width, four.maxXMaxY.width]
    }
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    view.backgroundColor = .black
    view.cornerConfiguration = .corners(radius: 30)
    check(radii(view) == [30, 30, 30, 30] && view.layer.cornerRadius == 0, "a configuration gives the layer four radii: \(radii(view))")
    view.cornerConfiguration = .corners(radius: 80)
    check(radii(view) == [50, 50, 50, 50], "at most half the shorter side: \(radii(view))")
    view.cornerConfiguration = .capsule()
    check(radii(view) == [50, 50, 50, 50], "which a capsule has")
    view.frame.size.height = 60
    view.layoutIfNeeded()
    check(radii(view) == [30, 30, 30, 30], "also at another size, once laid out: \(radii(view))")
    view.frame.size.height = 100
    view.cornerConfiguration = .corners(topLeftRadius: 40, topRightRadius: nil, bottomLeftRadius: 10, bottomRightRadius: nil)
    check(radii(view) == [40, 0, 10, 0], "a corner not given is square: \(radii(view))")
    let image = drawn(view)
    check(pixel(image, 5, 5)[3] == 0 && pixel(image, 195, 5)[3] == 255 && pixel(image, 1, 98)[3] < 40 && pixel(image, 5, 95)[3] == 255 && pixel(image, 198, 98)[3] == 255,
          "the corners are drawn")

    // Concentric with the nearest superview that has a configuration.
    let outer = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), between = UIView(frame: outer.bounds)
    let inner = UIView(frame: CGRect(x: 10, y: 10, width: 180, height: 180))
    outer.addSubview(between)
    between.addSubview(inner)
    inner.cornerConfiguration = .corners(radius: .containerConcentric())
    outer.layer.cornerRadius = 30
    outer.layoutIfNeeded()
    check(radii(inner) == [0, 0, 0, 0], "a layer's radius makes no container: \(radii(inner))")
    outer.cornerConfiguration = .corners(radius: 30)
    outer.setNeedsLayout()
    outer.layoutIfNeeded()
    check(radii(inner) == [20, 20, 20, 20], "a concentric corner is that of the container less the distance: \(radii(inner))")
    inner.frame = CGRect(x: 5, y: 5, width: 60, height: 40)
    outer.layoutIfNeeded()
    check(radii(inner) == [20, 0, 0, 0], "a corner far from the container's is square: \(radii(inner))")
    inner.cornerConfiguration = .corners(radius: .containerConcentric(minimum: 6))
    outer.layoutIfNeeded()
    check(radii(inner) == [20, 6, 6, 6], "or has the minimum: \(radii(inner))")
    inner.cornerConfiguration = .uniformCorners(radius: .containerConcentric())
    outer.layoutIfNeeded()
    check(radii(inner) == [20, 20, 20, 20], "uniform corners have the largest: \(radii(inner))")
}
