import Foundation
import CoreGraphics

// The large content viewer on screen: while a finger is held on an item, its image and title large in the middle of
// the window. It works where the traits have one of the accessibility text sizes.

/// The long press of a large content interaction, which takes touches at the accessibility text sizes only.
final class LargeContentRecognizer: UILongPressGestureRecognizer {
    private weak var interaction: UILargeContentViewerInteraction?
    private var display: LargeContentDisplay?

    init(_ interaction: UILargeContentViewerInteraction) {
        self.interaction = interaction
        super.init(target: nil, action: nil)
        addTarget(self, action: #selector(followFinger))
    }

    override func shouldReceive(_ event: UIEvent) -> Bool {
        (view?.traitCollection.preferredContentSizeCategory).map(__UIContentSizeCategoryIsAccessibilityCategory) ?? false
    }

    /// Shows the item under the finger, and another when the finger goes on to it; tells the delegate where it ended.
    @objc private func followFinger() {
        guard let interaction, let view, let window = view.window else { return close() }
        let point = location(in: view), item = interaction._compatItem(at: point)
        switch state {
        case .began, .changed:
            guard let item else { return close() }
            if display == nil {
                let made = LargeContentDisplay(frame: window.bounds)
                window.addSubview(made)
                display = made
            }
            display?.show(item)
        case .ended:
            close()
            interaction.delegate?.largeContentViewerInteraction?(interaction, didEndOn: item, at: point)
        default: close()
        }
    }

    private func close() {
        display?.removeFromSuperview()
        display = nil
    }
}

/// A card in the middle of the window with an item's image over its title.
private final class LargeContentDisplay: UIView {
    private let card = UIView(), picture = UIImageView(), title = UILabel()
    private weak var item: AnyObject?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 16
        title.numberOfLines = 0
        title.textAlignment = .center
        title.font = .systemFont(ofSize: 30)
        picture.tintColor = .label
        for view in [picture, title] { card.addSubview(view) }
        addSubview(card)
    }

    required init?(coder: NSCoder) { nil }

    func show(_ shown: any UILargeContentViewerItem) {
        guard item !== shown else { return }
        item = shown
        picture.image = shown.largeContentImage
        title.text = shown.largeContentTitle
        let side: CGFloat = 200, edge: CGFloat = 20, insets = shown.largeContentImageInsets
        // An image the program lets grow fills the card's width.
        var imageSize = picture.image?.size ?? .zero
        if shown.scalesLargeContentImage, imageSize.width > 0, imageSize.height > 0 {
            let scale = (side - 2 * edge) / max(imageSize.width, imageSize.height)
            imageSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        }
        let textSize = title.sizeThatFits(CGSize(width: side - 2 * edge, height: .greatestFiniteMagnitude))
        var y = edge
        if picture.image != nil {
            picture.frame = CGRect(x: (side - imageSize.width) / 2 + (insets.left - insets.right) / 2, y: y + insets.top,
                                   width: imageSize.width, height: imageSize.height)
            y = picture.frame.maxY + insets.bottom + (textSize.height > 0 ? 12 : 0)
        }
        title.frame = CGRect(x: edge, y: y, width: side - 2 * edge, height: textSize.height)
        let height = max(side, title.frame.maxY + edge)
        card.frame = CGRect(x: bounds.midX - side / 2, y: bounds.midY - height / 2, width: side, height: height)
    }
}
