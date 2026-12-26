import UIKitPrivate
import Foundation
import CoreGraphics

@objc(UITableViewCellLabels) @implementation
extension UITableViewCell {
    /// The title label, made with the cell and kept in its content view.
    @objc var textLabel: UILabel? { cell.textLabel }

    /// The detail label; nil in a cell of the default style.
    @objc var detailTextLabel: UILabel? { cell.detailTextLabel }

    /// The image view; nil in a cell of the value2 style. It is in the content view while it has an image.
    @objc var imageView: UIImageView? { cell.imageView }
}

extension UITableViewCell {
    /// Makes the labels and image view the cell's style has, as measured on Mac Catalyst 27.0:
    /// every style has a title; all but the default have a detail; all but value2 have an image view.
    @nonobjc func setUpLabels() {
        let style = cell.style
        let title = UILabel(frame: .zero)
        title.backgroundColor = .clear
        title.font = .systemFont(ofSize: style == .value2 ? 13 : 17)
        title.textColor = style == .value2 ? tintColor : .label
        if style == .value2 { title.textAlignment = .right }
        cell.contentView.addSubview(title)
        cell.textLabel = title
        if style != .default {
            let detail = UILabel(frame: .zero)
            detail.backgroundColor = .clear
            switch style {
            case .value1:
                detail.font = .systemFont(ofSize: 17)
                detail.textColor = .secondaryLabel
                detail.textAlignment = .right
            case .value2:
                detail.font = .systemFont(ofSize: 13)
                detail.textColor = .label
            default:
                detail.font = .systemFont(ofSize: 15)
                detail.textColor = .secondaryLabel
            }
            cell.contentView.addSubview(detail)
            cell.detailTextLabel = detail
        }
        if style != .value2 { cell.imageView = UIImageView(frame: .zero) }
    }

    /// Places the image view and labels in the content view by the style's rules.
    @nonobjc func layOutLabels() {
        guard let title = cell.textLabel else { return }
        let content = cell.contentView!
        let unlimited = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        let image = cell.imageView?.image
        if let imageView = cell.imageView {
            if image != nil {
                if imageView.superview !== content { content.addSubview(imageView) }
            } else if imageView.superview === content {
                imageView.removeFromSuperview()
            }
        }
        let detailText = cell.detailTextLabel?.text ?? ""
        let margins = labelMargins
        let frames = CellLabelLayout.frames(
            style: CellLabelLayout.Style(rawValue: cell.style.rawValue) ?? .default, in: content.bounds,
            leadingMargin: margins.leading, trailingMargin: margins.trailing, imageSize: image?.size,
            titleSize: title.sizeThatFits(unlimited),
            detailSize: detailText.isEmpty ? nil : cell.detailTextLabel?.sizeThatFits(unlimited))
        title.frame = frames.title
        if let detail = cell.detailTextLabel { detail.frame = frames.detail ?? .zero }
        if let frame = frames.image { cell.imageView?.frame = frame }
    }

    /// The space before and after the labels in the content view: its margins, or in a table the separator inset
    /// where that is deeper, and the indentation.
    @nonobjc var labelMargins: (leading: CGFloat, trailing: CGFloat) {
        let margins = cell.contentView.layoutMargins
        let leading = cell.placement == nil ? margins.left : max(margins.left, separatorEnds.left)
        return (leading + CGFloat(cell.indentationLevel) * cell.indentationWidth, margins.right)
    }

    /// The height the image and labels need in a content view of a width.
    @nonobjc func fittingLabelHeight(width: CGFloat) -> CGFloat {
        guard let title = cell.textLabel else { return CellLabelLayout.minimumHeight }
        let style = CellLabelLayout.Style(rawValue: cell.style.rawValue) ?? .default
        let margins = labelMargins
        let image = cell.imageView?.image?.size
        let room = CellLabelLayout.titleWidth(style: style, width: width, leadingMargin: margins.leading, trailingMargin: margins.trailing,
                                              imageWidth: image?.width)
        let limit = CGSize(width: room, height: .greatestFiniteMagnitude)
        let detail = cell.detailTextLabel.flatMap { ($0.text ?? "").isEmpty ? nil : $0.sizeThatFits(limit).height }
        let font = title.font ?? .systemFont(ofSize: 17)
        return CellLabelLayout.fittingHeight(
            style: style, imageHeight: image?.height, titleHeight: (title.text ?? "").isEmpty ? 0 : title.sizeThatFits(limit).height,
            detailHeight: detail, lineHeight: font.lineHeight.rounded(.up), bodyFont: font.pointSize == 17)
    }
}

@objc(UITableViewHeaderFooterViewLabels) @implementation
extension UITableViewHeaderFooterView {
    /// The text label, made on first use and put in the content view.
    @objc var textLabel: UILabel? {
        if let made = headerFooter.textLabel { return made }
        let made = UILabel(frame: .zero)
        made.backgroundColor = .clear
        made.font = .systemFont(ofSize: 17)
        made.textColor = .secondaryLabel
        headerFooter.textLabel = made
        setNeedsLayout()
        return made
    }

    /// The detail label, made on first use; it is put in the content view with the text label.
    @objc var detailTextLabel: UILabel? {
        if let made = headerFooter.detailTextLabel { return made }
        let made = UILabel(frame: .zero)
        made.backgroundColor = .clear
        made.font = .systemFont(ofSize: 17)
        made.textColor = .secondaryLabel
        headerFooter.detailTextLabel = made
        setNeedsLayout()
        return made
    }
}

extension UITableViewHeaderFooterView {
    /// The space before a header or footer's text; measured on Mac Catalyst 27.0.
    @nonobjc static let textInset: CGFloat = 15

    /// Puts the labels made so far in the content view, the text label at its fitting size, centred
    /// down the view.
    @nonobjc func layOutLabels() {
        guard headerFooter.textLabel != nil || headerFooter.detailTextLabel != nil else { return }
        let content = headerFooter.contentView!
        let unlimited = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        var below = content.bounds.minY
        if let text = headerFooter.textLabel {
            if text.superview !== content { content.addSubview(text) }
            let size = text.sizeThatFits(unlimited)
            let width = min(size.width, max(0, content.bounds.width - 2 * Self.textInset))
            text.frame = CGRect(x: Self.textInset, y: (content.bounds.height - size.height) / 2, width: width, height: size.height)
            below = text.frame.maxY
        }
        if let detail = headerFooter.detailTextLabel {
            if detail.superview !== content { content.addSubview(detail) }
            let size = detail.sizeThatFits(unlimited)
            let width = (detail.text ?? "").isEmpty ? 0 : min(size.width, max(0, content.bounds.width - 2 * Self.textInset))
            detail.frame = CGRect(x: Self.textInset, y: below, width: width, height: width == 0 ? 0 : size.height)
        }
    }
}
