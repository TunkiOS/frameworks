import Foundation
import CoreGraphics

/// The marks cells and swipe actions draw: disclosure indicators, checkmarks and the round editing controls.
/// They are drawn here from plain shapes, as template images that take their view's tint.
enum CellGlyph {
    case disclosure, outlineDisclosure, checkmark, detail, delete, insert, unselected, selected, reorder

    /// The size of the mark, as measured on Mac Catalyst 27.0.
    var size: CGSize {
        switch self {
        case .disclosure: return CGSize(width: 10.5, height: 14)
        case .outlineDisclosure: return CGSize(width: 14, height: 14)
        case .checkmark: return CGSize(width: 19, height: 18)
        case .reorder: return CGSize(width: 27, height: 15)
        default: return CGSize(width: 26, height: 26)
        }
    }

    @MainActor private static var made: [CellGlyph: UIImage] = [:]

    /// The mark as a template image.
    @MainActor var image: UIImage {
        if let image = Self.made[self] { return image }
        let image = UIGraphicsImageRenderer(size: size).image { draw(in: $0.cgContext) }.withRenderingMode(.alwaysTemplate)
        Self.made[self] = image
        return image
    }

    private func draw(in context: CGContext) {
        let width = size.width, height = size.height
        context.setLineCap(.round)
        context.setLineJoin(.round)
        func stroke(_ points: [CGPoint], width: CGFloat) {
            context.setLineWidth(width)
            context.addLines(between: points)
            context.strokePath()
        }
        func disc() { context.fillEllipse(in: CGRect(x: 3, y: 3, width: 20, height: 20)) }
        func cutOut(_ lines: [[CGPoint]]) {
            context.setBlendMode(.clear)
            for line in lines { stroke(line, width: 2) }
            context.setBlendMode(.normal)
        }
        let across = [CGPoint(x: 8, y: 13), CGPoint(x: 18, y: 13)]
        switch self {
        case .disclosure:
            stroke([CGPoint(x: 3, y: 2), CGPoint(x: 8, y: 7), CGPoint(x: 3, y: 12)], width: 2)
        case .outlineDisclosure:
            stroke([CGPoint(x: 5, y: 2.5), CGPoint(x: 9.5, y: 7), CGPoint(x: 5, y: 11.5)], width: 2)
        case .checkmark:
            stroke([CGPoint(x: 3, y: 10), CGPoint(x: 7.5, y: 15), CGPoint(x: 16, y: 3)], width: 2)
        case .detail:
            context.setLineWidth(1.5)
            context.strokeEllipse(in: CGRect(x: 3.75, y: 3.75, width: 18.5, height: 18.5))
            context.fillEllipse(in: CGRect(x: 11.75, y: 7.5, width: 2.5, height: 2.5))
            stroke([CGPoint(x: 13, y: 12), CGPoint(x: 13, y: 18)], width: 2)
        case .delete:
            disc()
            cutOut([across])
        case .insert:
            disc()
            cutOut([across, [CGPoint(x: 13, y: 8), CGPoint(x: 13, y: 18)]])
        case .unselected:
            context.setLineWidth(1.5)
            context.strokeEllipse(in: CGRect(x: 3.75, y: 3.75, width: 18.5, height: 18.5))
        case .selected:
            disc()
            cutOut([[CGPoint(x: 8.5, y: 13.5), CGPoint(x: 11.5, y: 17), CGPoint(x: 17.5, y: 9.5)]])
        case .reorder:
            for y in [3, height / 2, height - 3] { stroke([CGPoint(x: 3, y: y), CGPoint(x: width - 3, y: y)], width: 1.5) }
        }
    }
}

/// A mark in a cell that can be tapped: a detail button, an editing control or a reorder control.
final class CellControl: UIControl {
    let glyphView = UIImageView(frame: .zero)
    /// What a tap runs.
    var action: (() -> Void)?

    init(_ glyph: CellGlyph) {
        super.init(frame: CGRect(origin: .zero, size: glyph.size))
        glyphView.image = glyph.image
        glyphView.isUserInteractionEnabled = false
        addSubview(glyphView)
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }

    /// Shows another mark.
    func show(_ glyph: CellGlyph, tint: UIColor?) {
        glyphView.image = glyph.image
        glyphView.tintColor = tint
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = glyphView.image?.size ?? .zero
        glyphView.frame = CGRect(x: ((bounds.width - size.width) / 2).rounded(.up), y: ((bounds.height - size.height) / 2).rounded(.up),
                                 width: size.width, height: size.height)
    }

    @objc private func tapped() { action?() }
}
