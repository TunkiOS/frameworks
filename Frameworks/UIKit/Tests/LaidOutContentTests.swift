import Foundation
import ImageIO
import UIKit
import UniformTypeIdentifiers

// Views that autoresize, what a stack does with room it has left over, text that wraps in the width it gets, and glyphs put into
// text. Every expected line was written by the same code over the system's UIKit on Mac Catalyst 27.0.

@MainActor func resizedLines(_ window: UIWindow) -> [String] {
    let left = UIView.AutoresizingMask.flexibleLeftMargin, width = UIView.AutoresizingMask.flexibleWidth, right = UIView.AutoresizingMask.flexibleRightMargin
    var lines: [String] = []
    for (x, length, whole) in [(10, 40, 80), (20, 40, 70), (10.3, 40.2, 80), (0, 30, 100)] as [(CGFloat, CGFloat, CGFloat)] {
        for (name, mask) in [("W", width), ("L", left), ("LR", [left, right]), ("LW", [left, width]), ("WR", [width, right]), ("LWR", [left, width, right])]
            as [(String, UIView.AutoresizingMask)] {
            let outer = UIView(frame: CGRect(x: 0, y: 0, width: whole, height: 50)), inner = UIView(frame: CGRect(x: x, y: 0, width: length, height: 10))
            window.rootViewController!.view.addSubview(outer)
            inner.autoresizingMask = mask
            outer.addSubview(inner)
            var line = "\(figure(x)) \(figure(length)) \(figure(whole)) \(name):"
            for change in [1, 2, 3, 7, -5, 0.3, 0] as [CGFloat] {
                outer.bounds.size.width = whole + change
                line += " " + span(inner.frame)
            }
            lines.append(line)
            outer.removeFromSuperview()
        }
    }
    return lines
}

/// A view that is turned, or otherwise transformed, as its superview changes its size again and again.
@MainActor func turnedLines(_ window: UIWindow) -> [String] {
    let margins: UIView.AutoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
    let size: UIView.AutoresizingMask = [.flexibleWidth, .flexibleHeight]
    var lines: [String] = []
    for (name, transform) in [("turned", CGAffineTransform(rotationAngle: .pi / 6)), ("turned back", CGAffineTransform(rotationAngle: -.pi / 6)),
                              ("upright", CGAffineTransform(rotationAngle: .pi / 2)), ("mirrored", CGAffineTransform(scaleX: -1, y: 1)),
                              ("scaled", CGAffineTransform(scaleX: 2, y: 0.5)), ("moved", CGAffineTransform(translationX: 20, y: 7.5))] {
        for (masked, mask) in [("margins", margins), ("size", size), ("all", margins.union(size))] {
            for anchor in [CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0, y: 1)] {
                let outer = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), inner = UIView(frame: CGRect(x: 50, y: 70, width: 100, height: 60))
                window.rootViewController!.view.addSubview(outer)
                inner.layer.anchorPoint = anchor
                inner.transform = transform
                inner.autoresizingMask = mask
                outer.addSubview(inner)
                var line = "\(name) \(masked) \(figure(anchor.x)):"
                for (width, height) in [(241, 217), (282, 234), (300, 260), (324, 268), (200, 200)] as [(CGFloat, CGFloat)] {
                    outer.frame.size = CGSize(width: width, height: height)
                    line += " \(figure(inner.bounds.width))x\(figure(inner.bounds.height)) at \(figure(inner.center.x)) \(figure(inner.center.y))"
                }
                lines.append(line)
                outer.removeFromSuperview()
            }
        }
    }
    return lines
}

/// Views of a size of their own.
final class StackedView: UIView {
    var size = CGSize.zero
    override var intrinsicContentSize: CGSize { size }
}

@MainActor func stackLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (name, hugging) in [("the same", [(250, 250), (250, 250), (250, 250)]), ("last across", [(251, 250), (251, 250), (250, 250)]),
                            ("middle across", [(251, 250), (250, 250), (251, 250)]), ("last down", [(250, 251), (250, 251), (250, 250)]),
                            ("another each way", [(251, 251), (251, 250), (250, 251)])] as [(String, [(Float, Float)])] {
        for axis in [NSLayoutConstraint.Axis.horizontal, .vertical] {
            let stack = UIStackView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
            stack.axis = axis
            for (index, size) in [CGSize(width: 30, height: 20), CGSize(width: 40, height: 25), CGSize(width: 50, height: 30)].enumerated() {
                let view = StackedView()
                view.size = size
                view.setContentHuggingPriority(UILayoutPriority(hugging[index].0), for: .horizontal)
                view.setContentHuggingPriority(UILayoutPriority(hugging[index].1), for: .vertical)
                stack.addArrangedSubview(view)
            }
            window.rootViewController!.view.addSubview(stack)
            var line = "\(name) \(axis.rawValue):"
            for turn in 0..<3 {
                if turn > 0 { stack.axis = stack.axis == .horizontal ? .vertical : .horizontal }
                stack.layoutIfNeeded()
                line += turn > 0 ? ", " : " "
                line += stack.arrangedSubviews.map { figure(stack.axis == .horizontal ? $0.frame.width : $0.frame.height) }.joined(separator: " ")
            }
            lines.append(line)
            stack.removeFromSuperview()
        }
    }
    return lines
}

@MainActor func scrollAxisLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (name, behavior) in [("automatic", UIScrollView.ContentInsetAdjustmentBehavior.automatic), ("scrollable axes", .scrollableAxes), ("never", .never), ("always", .always)] {
        for (content, bounces) in [(CGSize(width: 100, height: 100), false), (CGSize(width: 100, height: 1000), false), (CGSize(width: 1000, height: 100), false), (CGSize(width: 100, height: 100), true)] {
            let scroll = UIScrollView()
            scroll.contentInsetAdjustmentBehavior = behavior
            scroll.contentSize = content
            (scroll.alwaysBounceVertical, scroll.alwaysBounceHorizontal) = (bounces, bounces)
            let host = placed(scroll, in: window, width: 400, left: 20, right: 40)
            host.additionalSafeAreaInsets = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
            host.view.layoutIfNeeded()
            let inset = scroll.adjustedContentInset
            lines.append("\(name) \(figure(content.width)) by \(figure(content.height)) \(bounces): \(figure(inset.top)) \(figure(inset.left)) \(figure(inset.bottom)) \(figure(inset.right)) at \(figure(scroll.contentOffset.x)) \(figure(scroll.contentOffset.y))")
            takeAway(host)
        }
    }
    for (name, direction) in [("down", UICollectionView.ScrollDirection.vertical), ("across", .horizontal)] {
        let configuration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.scrollDirection = direction
        let size = NSCollectionLayoutSize(widthDimension: .absolute(50), heightDimension: .absolute(50))
        let section = NSCollectionLayoutSection(group: .horizontal(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
        for own in [false, true] {
            let source = PlaceItems(), view = itemsView(UICollectionViewCompositionalLayout(section: section, configuration: configuration), source)
            source.sections = [[0, 1]]
            if own { view.alwaysBounceVertical = false }
            let host = placed(view, in: window, width: 400)
            lines.append("items \(name) \(own): \(view.alwaysBounceHorizontal) \(view.alwaysBounceVertical)")
            takeAway(host)
        }
    }
    return lines
}

@MainActor func wrappedLines(_ window: UIWindow) -> [String] {
    let text = "A longer caption that needs two lines at least in a narrow column"
    func label(_ text: String, _ lines: Int = 0, _ size: CGFloat = 17) -> UILabel {
        let label = UILabel()
        (label.text, label.numberOfLines, label.font) = (text, lines, UIFont(name: "Helvetica", size: size))
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    func fix(_ view: UIView, in box: UIView, margin: CGFloat = 0) {
        view.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(view)
        NSLayoutConstraint.activate([view.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: margin),
                                     view.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -margin), view.topAnchor.constraint(equalTo: box.topAnchor)])
    }
    var lines: [String] = []
    func line(_ name: String, _ width: CGFloat, _ make: (UIView) -> [UIView]) {
        let box = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 400)), views = make(box)
        window.rootViewController!.view.addSubview(box)
        box.layoutIfNeeded()
        lines.append("\(name) \(figure(width)): " + views.map { "\(span($0.frame)) by \(figure($0.frame.height))" }.joined(separator: ", "))
        box.removeFromSuperview()
    }
    for width in [120, 200, 390] as [CGFloat] {
        line("label", width) { box in let view = label(text); fix(view, in: box, margin: 8); return [view] }
        line("two lines", width) { box in let view = label(text + " " + text, 2); fix(view, in: box); return [view] }
        line("one line", width) { box in let view = label(text, 1); fix(view, in: box); return [view] }
        line("preferred width", width) { box in
            let view = label(text)
            view.preferredMaxLayoutWidth = 100
            fix(view, in: box)
            return [view]
        }
        line("given height", width) { box in
            let view = label(text)
            fix(view, in: box)
            view.heightAnchor.constraint(equalToConstant: 30).isActive = true
            return [view]
        }
        line("stack", width) { box in
            let views = [label(text), label(text, 0, 13)], stack = UIStackView(arrangedSubviews: views)
            (stack.axis, stack.spacing) = (.vertical, 4)
            fix(stack, in: box)
            return [stack] + views
        }
        line("text view", width) { box in
            let view = UITextView()
            (view.isScrollEnabled, view.font, view.text) = (false, UIFont(name: "Helvetica", size: 17), text)
            fix(view, in: box)
            return [view]
        }
    }
    let box = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 400)), view = label("Hi"), below = label("Below")
    fix(view, in: box)
    box.addSubview(below)
    NSLayoutConstraint.activate([below.topAnchor.constraint(equalTo: view.bottomAnchor), below.leadingAnchor.constraint(equalTo: box.leadingAnchor)])
    window.rootViewController!.view.addSubview(box)
    for (name, change) in [("first", {}), ("longer", { view.text = text }), ("one line", { view.numberOfLines = 1 }), ("two lines", { view.numberOfLines = 2 }), ("empty", { view.text = "" })]
        as [(String, () -> Void)] {
        change()
        box.layoutIfNeeded()
        lines.append("changed \(name): \(figure(view.frame.height)) then \(figure(below.frame.minY))")
    }
    box.removeFromSuperview()
    return lines
}

@MainActor func imageGlyphLines(_ window: UIWindow) -> [String] {
    func content(_ sides: [Int]) -> Data {
        let data = NSMutableData(), named = [kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFDocumentName: "dot-1", kCGImagePropertyTIFFImageDescription: "a red dot"]] as CFDictionary
        guard let destination = CGImageDestinationCreateWithData(data, NSAdaptiveImageGlyph.contentType.identifier as CFString, sides.count, nil) else { return Data() }
        for side in sides {
            let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            CGImageDestinationAddImage(destination, context.makeImage()!, named)
        }
        return CGImageDestinationFinalize(destination) ? data as Data : Data()
    }
    let glyph = NSAdaptiveImageGlyph(imageContent: content([320, 160, 96, 64, 40]))
    var lines = ["glyph: \(glyph.contentIdentifier), \(glyph.contentDescription), \(glyph.imageContent.isEmpty)"]
    for supports in [false, true] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.text = "Hello world"
        view.supportsAdaptiveImageGlyph = supports
        window.rootViewController!.view.addSubview(view)
        _ = view.becomeFirstResponder()
        let range = view.textRange(from: view.beginningOfDocument, to: view.position(from: view.beginningOfDocument, offset: 5)!)!
        (view as any UITextInput).insert?(glyph, replacementRange: range)
        let scalars = (view.text ?? "").unicodeScalars.map { $0.value < 128 ? String($0) : String($0.value, radix: 16) }.joined()
        let inserted = (view.text ?? "").isEmpty ? nil : view.attributedText.attribute(.adaptiveImageGlyph, at: 0, effectiveRange: nil) as? NSAdaptiveImageGlyph
        lines.append("text view \(supports): \(scalars) \(view.selectedRange) \(inserted?.contentIdentifier ?? "-")")
        view.removeFromSuperview()
    }
    return lines
}

@MainActor func runAutoresizedPixelTests() {
    let window = placeWindow()
    checkPlaces(resizedLines(window), [
        "10 40 80 W: 10+41 10+42 10+43 10+47 10+35 10+40 10+40",
        "10 40 80 L: 11+40 12+40 13+40 17+40 5+40 10+40 10+40",
        "10 40 80 LR: 10+40 10.5+40 10.5+40 11.5+40 8.5+40 10+40 10+40",
        "10 40 80 LW: 10+41 10+42 10.5+42.5 11+46 9+36 10+40 10+40",
        "10 40 80 WR: 10+40.5 10+41 10+41.5 10+44 10+37 10+40 10+40",
        "10 40 80 LWR: 10+40.5 10+41 10+41.5 10.5+43.5 9+37.5 10+40 10+40",
        "20 40 70 W: 20+41 20+42 20+43 20+47 20+35 20+40 20+40",
        "20 40 70 L: 21+40 22+40 23+40 27+40 15+40 20+40 20+40",
        "20 40 70 LR: 20.5+40 21+40 22+40 24.5+40 16.5+40 20+40 20+40",
        "20 40 70 LW: 20+41 20.5+41.5 21+42 22+45 18+37 20+40 20+40",
        "20 40 70 WR: 20+40.5 20+41.5 20+42 20+45.5 20+36 20+40 20+40",
        "20 40 70 LWR: 20+40.5 20.5+41 20.5+42 22+44 18.5+37 20+40 20+40",
        "10.3 40.2 80 W: 10+41.5 10+42.5 10+43.5 10+47.5 10+35.5 10+40.5 10+40.5",
        "10.3 40.2 80 L: 11+40.5 12+40.5 13+40.5 17+40.5 5+40.5 10.5+40 10+40.5",
        "10.3 40.2 80 LR: 10.5+40 10.5+40.5 11+40 12+40 9+40 10+40.5 10+40.5",
        "10.3 40.2 80 LW: 10.5+41 10.5+42 10.5+43 11.5+46 9+36.5 10+40.5 10+40.5",
        "10.3 40.2 80 WR: 10+41 10+41.5 10+42 10+44.5 10+37.5 10+40.5 10+40.5",
        "10.3 40.2 80 LWR: 10+41 10.5+41 10.5+41.5 11+43.5 9.5+37.5 10+40.5 10+40.5",
        "0 30 100 W: 0+31 0+32 0+33 0+37 0+25 0+30 0+30",
        "0 30 100 L: 1+30 2+30 3+30 7+30 -5+30 0+30 0+30",
        "0 30 100 LR: 71+30 72+30 73+30 77+30 65+30 70+30 70+30",
        "0 30 100 LW: 0+31 0+32 0+33 0+37 0+25 0+30 0+30",
        "0 30 100 WR: 0+30 0+30.5 0+30.5 0+32 0+28.5 0+30 0+30",
        "0 30 100 LWR: 0+30 0+30.5 0+30.5 0+32 0+28.5 0+30 0+30",
    ])
    window.isHidden = true
}

@MainActor func runTurnedResizeTests() {
    let window = placeWindow()
    checkPlaces(turnedLines(window), [
        "turned margins 0.5: 151.642x29.652 at 120.25 108.25 177.623x14.652 at 140.75 116.75 189.747x7.652 at 149.75 129.75 196.675x3.652 at 161.75 133.75 200.139x1.652 at 99.75 99.75",
        "turned margins 0: 151.892x30.085 at 149 158 177.873x15.085 at 214 253.5 190.863x7.585 at 246 390 197.791x3.585 at 291 505 200.822x1.835 at 52 398",
        "turned size 0.5: 195.649x23.874 at 120.25 108.25 260.441x6.096 at 140.75 116.75 294.225x16.613 at 149.75 129.75 333.732x3.041 at 161.75 133.75 194.943x4.652 at 99.75 99.75",
        "turned size 0: 195.899x24.307 at 100 167 260.691x6.529 at 100 281.5 294.908x16.796 at 100 438 334.415x3.224 at 100 593.5 195.626x4.835 at 100 692.5",
        "turned all 0.5: 176.927x25.446 at 120.25 108.25 228.192x6.24 at 140.75 116.75 251.146x7.998 at 149.75 129.75 274.797x1.038 at 161.75 133.75 179.489x15.884 at 99.75 99.75",
        "turned all 0: 176.927x25.446 at 120.5 162.5 227.509x6.057 at 141 270.5 250.713x8.248 at 150 427 274.797x1.038 at 162 569.5 179.489x15.884 at 100 527.5",
        "turned back margins 0.5: 50.142x146.152 at 120.25 108.25 24.642x190.319 at 140.75 116.75 12.642x211.103 at 149.75 129.75 6.142x222.362 at 161.75 133.75 3.142x227.558 at 99.75 99.75",
        "turned back margins 0: 50.325x146.835 at 104 99.5 24.892x189.886 at 41 85.5 12.575x212.22 at -60 44 6.142x222.362 at -187.5 27 3.325x228.241 at -120.5 186",
        "turned back size 0.5: 77.149x181.374 at 120.25 108.25 65.156x284.146 at 140.75 116.75 35.244x371.955 at 149.75 129.75 34.529x421.194 at 161.75 133.75 56.358x330.615 at 99.75 99.75",
        "turned back size 0: 76.899x181.807 at 70 117 65.406x283.713 at -21 134 35.244x371.955 at -163 160 34.279x421.627 at -349 168 55.675x330.432 at -560 100",
        "turned back all 0.5: 66.427x165.946 at 120.25 108.25 47.211x247.228 at 140.75 116.75 18.871x316.314 at 149.75 129.75 16.996x347.562 at 161.75 133.75 14.358x257.869 at 99.75 99.75",
        "turned back all 0: 66.177x166.379 at 84 108.5 46.961x247.661 at 1 117 19.304x316.564 at -130.5 130 17.429x347.812 at -312 134 14.608x258.302 at -300 100",
        "upright margins 0.5: 100x60 at 120.5 108.5 100x60 at 141 117 100x60 at 150 130 100x60 at 162 134 100x60 at 100 100",
        "upright margins 0: 100x60 at 129 217 100x60 at 158.5 348.5 100x60 at 171 516 100x60 at 188.5 641.5 100x60 at 100 482",
        "upright size 0.5: 117x101 at 120.5 108.5 134x142 at 141 117 160x160 at 150 130 168x184 at 162 134 100x60 at 100 100",
        "upright size 0: 117x101 at 100 217 134x142 at 100 351 160x160 at 100 511 168x184 at 100 679 100x60 at 100 779",
        "upright all 0.5: 108.5x72.5 at 120.25 108.25 117x84.5 at 140.75 117 130x90 at 150 130 134x97.5 at 161.75 134 100x60 at 100 100",
        "upright all 0: 108.5x72 at 120.5 217 117x84.5 at 141 351 130x90 at 150 520 134x97 at 162 670 100x60 at 100 600",
        "mirrored margins 0.5: 100x60 at 120.5 108.5 100x60 at 141 117 100x60 at 150 130 100x60 at 162 134 100x60 at 100 100",
        "mirrored margins 0: 100x60 at 141 104.5 100x60 at 52.5 109.5 100x60 at -52 117 100x60 at -170 119 100x60 at -121 100",
        "mirrored size 0.5: 141x77 at 120.5 108.5 182x94 at 141 117 200x120 at 150 130 224x128 at 162 134 100x60 at 100 100",
        "mirrored size 0: 141x77 at 0 117 182x94 at -141 134 200x120 at -323 160 224x128 at -523 168 100x60 at -747 100",
        "mirrored all 0.5: 120.5x65.5 at 120.25 108.25 141x70.5 at 141 116.75 150x78 at 150 130 162x80.5 at 162 133.75 100x60 at 100 100",
        "mirrored all 0: 120.5x65.5 at 0 108.5 141x70.5 at -141 117 150x78 at -300 130 162x80.5 at -486 134 100x60 at -400 100",
        "scaled margins 0.5: 100x60 at 120.5 108.5 100x60 at 141 117 100x60 at 150 130 100x60 at 162 134 100x60 at 100 100",
        "scaled margins 0: 100x60 at 20.5 107 100x60 at 41 114 100x60 at 50 124.5 100x60 at 62 128 100x60 at 0 100",
        "scaled size 0.5: 120.5x94 at 120.5 108.5 141x128 at 141 117 150x180 at 150 130 162x196 at 162 134 100x60 at 100 100",
        "scaled size 0: 120.5x94 at 100 117 141x128 at 100 134 150x180 at 100 160 162x196 at 100 168 100x60 at 100 100",
        "scaled all 0.5: 120.5x65 at 120.5 108.25 141x71 at 141 116.75 150x78 at 150 130 162x81 at 162 133.75 100x60 at 100 100",
        "scaled all 0: 120.5x66 at 120.5 108.5 141x71 at 141 117 150x78 at 150 130 162x81 at 162 134 100x60 at 100 100",
        "moved margins 0.5: 100x60 at 128.5 109 100x60 at 157 118.5 100x60 at 170 133 100x60 at 186.5 137.5 100x60 at 100 100",
        "moved margins 0: 100x60 at 149 105.5 100x60 at 198 111.5 100x60 at 220 120 100x60 at 248.5 123 100x60 at 100 100",
        "moved size 0.5: 141x77 at 120.5 108.5 182x94 at 141 117 200x120 at 150 130 224x128 at 162 134 100x60 at 100 100",
        "moved size 0: 141x77 at 100 117 182x94 at 100 134 200x120 at 100 160 224x128 at 100 168 100x60 at 100 100",
        "moved all 0.5: 120.5x65 at 124.25 109 141x70 at 149 118 150x78 at 160 132 162x80.5 at 174 136.25 100x60 at 100 100",
        "moved all 0: 120.5x65 at 124.5 109 141x70 at 149 118 150x78 at 160 132 162x80.5 at 174 136.5 100x60 at 100 100",
    ])
    window.isHidden = true
}

@MainActor func runStackRoomTests() {
    let window = placeWindow()
    checkPlaces(stackLines(window), [
        "the same 0: 210 40 50, 145 25 30, 210 40 50",
        "the same 1: 145 25 30, 210 40 50, 145 25 30",
        "last across 0: 30 40 230, 145 25 30, 30 40 230",
        "last across 1: 145 25 30, 30 40 230, 145 25 30",
        "middle across 0: 30 220 50, 145 25 30, 30 220 50",
        "middle across 1: 145 25 30, 30 220 50, 145 25 30",
        "last down 0: 210 40 50, 20 25 155, 210 40 50",
        "last down 1: 20 25 155, 210 40 50, 20 25 155",
        "another each way 0: 30 40 230, 20 150 30, 30 40 230",
        "another each way 1: 20 150 30, 30 40 230, 20 150 30",
    ])
    window.isHidden = true
}

@MainActor func runScrollableAxisTests() {
    let window = placeWindow()
    checkPlaces(scrollAxisLines(window), [
        "automatic 100 by 100 false: 0 0 0 0 at 0 0",
        "automatic 100 by 1000 false: 10 0 30 0 at 0 -10",
        "automatic 1000 by 100 false: 0 20 0 40 at -20 0",
        "automatic 100 by 100 true: 10 20 30 40 at -20 -10",
        "scrollable axes 100 by 100 false: 0 0 0 0 at 0 0",
        "scrollable axes 100 by 1000 false: 10 0 30 0 at 0 -10",
        "scrollable axes 1000 by 100 false: 0 20 0 40 at -20 0",
        "scrollable axes 100 by 100 true: 10 20 30 40 at -20 -10",
        "never 100 by 100 false: 0 0 0 0 at 0 0",
        "never 100 by 1000 false: 0 0 0 0 at 0 0",
        "never 1000 by 100 false: 0 0 0 0 at 0 0",
        "never 100 by 100 true: 0 0 0 0 at 0 0",
        "always 100 by 100 false: 10 20 30 40 at -20 -10",
        "always 100 by 1000 false: 10 20 30 40 at -20 -10",
        "always 1000 by 100 false: 10 20 30 40 at -20 -10",
        "always 100 by 100 true: 10 20 30 40 at -20 -10",
        "items down false: false true",
        "items down true: false false",
        "items across false: true false",
        "items across true: true false",
    ])
    window.isHidden = true
}

@MainActor func runWrappedTextLayoutTests() {
    let window = placeWindow()
    checkPlaces(wrappedLines(window), [
        "label 120: 8+104 by 120",
        "two lines 120: 0+120 by 40",
        "one line 120: 0+120 by 20",
        "preferred width 120: 0+120 by 120",
        "given height 120: 0+120 by 30",
        "stack 120: 0+120 by 168, 0+120 by 100, 0+120 by 64",
        "text view 120: 0+120 by 136",
        "label 200: 8+184 by 60",
        "two lines 200: 0+200 by 40",
        "one line 200: 0+200 by 20",
        "preferred width 200: 0+200 by 120",
        "given height 200: 0+200 by 30",
        "stack 200: 0+200 by 96, 0+200 by 60, 0+200 by 32",
        "text view 200: 0+200 by 76",
        "label 390: 8+374 by 40",
        "two lines 390: 0+390 by 40",
        "one line 390: 0+390 by 20",
        "preferred width 390: 0+390 by 120",
        "given height 390: 0+390 by 30",
        "stack 390: 0+390 by 60, 0+390 by 40, 0+390 by 16",
        "text view 390: 0+390 by 56",
        "changed first: 20 then 20",
        "changed longer: 60 then 60",
        "changed one line: 20 then 20",
        "changed two lines: 40 then 40",
        "changed empty: 0 then 0",
    ])
    window.isHidden = true
}

@MainActor func runImageGlyphTests() {
    let window = placeWindow()
    checkPlaces(imageGlyphLines(window), [
        "glyph: dot-1, a red dot, false",
        "text view false: Hello world {11, 0} -",
        "text view true: fffc world {1, 0} dot-1",
    ])
    window.isHidden = true
}
