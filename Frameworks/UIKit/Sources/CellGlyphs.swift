import Foundation
import CoreGraphics

/// The marks cells, swipe actions and the kinds of buttons draw: disclosure indicators, checkmarks, the round editing
/// controls, and the circles with an i or a plus and the cross of buttons.
/// They are drawn here from plain shapes, as template images that take their view's tint.
enum CellGlyph {
    case disclosure, outlineDisclosure, checkmark, detail, delete, insert, unselected, selected, reorder, add, close

    /// The size of the mark, as measured on Mac Catalyst 27.0.
    var size: CGSize {
        switch self {
        case .disclosure: return CGSize(width: 10.5, height: 14)
        case .outlineDisclosure: return CGSize(width: 14, height: 14)
        case .checkmark: return CGSize(width: 19, height: 18)
        case .reorder: return CGSize(width: 27, height: 15)
        case .close: return CGSize(width: 22, height: 21)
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

    /// The disclosure indicator, which points at the end of the line.
    @MainActor static func disclosureImage(mirrored: Bool) -> UIImage {
        let image = CellGlyph.disclosure.image
        guard mirrored else { return image }
        if let made = madeMirrored { return made }
        let size = CellGlyph.disclosure.size
        let made = UIGraphicsImageRenderer(size: size).image {
            $0.cgContext.translateBy(x: size.width, y: 0)
            $0.cgContext.scaleBy(x: -1, y: 1)
            CellGlyph.disclosure.draw(in: $0.cgContext)
        }.withRenderingMode(.alwaysTemplate)
        madeMirrored = made
        return made
    }
    @MainActor private static var madeMirrored: UIImage?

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
        case .add:
            context.setLineWidth(1.5)
            context.strokeEllipse(in: CGRect(x: 3.75, y: 3.75, width: 18.5, height: 18.5))
            stroke([CGPoint(x: 8.5, y: 13), CGPoint(x: 17.5, y: 13)], width: 1.5)
            stroke([CGPoint(x: 13, y: 8.5), CGPoint(x: 13, y: 17.5)], width: 1.5)
        case .close:
            stroke([CGPoint(x: 4, y: 3.5), CGPoint(x: 18, y: 17.5)], width: 2)
            stroke([CGPoint(x: 18, y: 3.5), CGPoint(x: 4, y: 17.5)], width: 2)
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

extension UIButton.ButtonType {
    /// The picture a button of the kind has while it is given none, or nil for a kind without one.
    ///
    /// QUIRK: every kind but the custom and the system one has a symbol, in the body style's large scale, for every state,
    /// also once its image is set to nil: an i in a circle, a plus in a circle, or a cross, 26 by 26 points and 22 by 21.
    /// Observed through currentImage on Mac Catalyst 27.0, pinned by runButtonKindPictureTests. The system's symbols are not part
    /// of this library, so a drawing of the same size stands for them.
    @MainActor var image: UIImage? {
        let glyph: CellGlyph
        switch self {
        case .detailDisclosure, .infoLight, .infoDark: glyph = .detail
        case .contactAdd: glyph = .add
        case .close: glyph = .close
        default: return nil
        }
        let closes = glyph == .close
        return glyph.image.withAlignmentRectInsets(UIEdgeInsets(top: closes ? 0 : 2.5, left: 0, bottom: closes ? 1 : 3.5, right: 0))
            .withBaselineOffset(fromBottom: closes ? 4.5 : 7)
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
