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
        title.font = .preferredFont(forTextStyle: style == .value2 ? .footnote : .body)
        title.adjustsFontForContentSizeCategory = true
        title.textColor = style == .value2 ? tintColor : .label
        if style == .value2 { title.textAlignment = .right }
        cell.contentView.addSubview(title)
        cell.textLabel = title
        if style != .default {
            let detail = UILabel(frame: .zero)
            detail.backgroundColor = .clear
            detail.adjustsFontForContentSizeCategory = true
            switch style {
            case .value1:
                detail.font = .preferredFont(forTextStyle: .body)
                detail.textColor = .secondaryLabel
                detail.textAlignment = .right
            case .value2:
                detail.font = .preferredFont(forTextStyle: .footnote)
                detail.textColor = .label
            default:
                detail.font = .preferredFont(forTextStyle: .subheadline)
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
            detailSize: detailText.isEmpty ? nil : cell.detailTextLabel?.sizeThatFits(unlimited),
            titlePointSize: title.font?.pointSize ?? 17,
            baselines: (title.font?.ascender ?? 0, cell.detailTextLabel?.font?.ascender ?? 0), textStart: margins.textStart, indentation: indentation)
        title.frame = directed(frames.title, in: content.bounds)
        if let detail = cell.detailTextLabel { detail.frame = frames.detail.map { directed($0, in: content.bounds) } ?? .zero }
        if let frame = frames.image { cell.imageView?.frame = directed(frame, in: content.bounds) }
    }

    /// The space before and after the image and labels in the content view, which are its margins, and where the separator
    /// has the text begin, or nil where the separator goes by the image.
    @nonobjc var labelMargins: (leading: CGFloat, trailing: CGFloat, textStart: CGFloat?) {
        let margins = sideMargins(of: cell.contentView), table = cell.placement?.table
        let isGiven = table.map { givenSeparatorInset(in: $0) != nil } ?? cell.separatorInsetIsSet
        guard isGiven || shownImageSize == nil else { return (margins.left, margins.right, nil) }
        // The line is measured from the cell's edge, and the text from that of the content, which the safe area and editing may
        // move in.
        var moved: CGFloat = 0
        if cell.placement?.contentIsIndented == true {
            moved = directed(cell.contentView.frame, in: restingBounds).minX
        } else if let free = table?.contentSafeArea {
            moved = runsRightToLeft ? free.right : free.left
        }
        return (margins.left, margins.right, separatorEnds.left - moved)
    }

    /// How far the indentation moves the text.
    @nonobjc var indentation: CGFloat { CGFloat(cell.indentationLevel) * cell.indentationWidth }

    /// The size the cell's image is shown at, or nil without one.
    @nonobjc var shownImageSize: CGSize? {
        guard let image = cell.imageView?.image else { return nil }
        return CellLabelLayout.fittedImage(image.size, height: cell.contentView.bounds.height)
    }

    /// The height the image and labels need in a content view of a width.
    @nonobjc func fittingLabelHeight(width: CGFloat) -> CGFloat {
        guard let title = cell.textLabel else { return CellLabelLayout.minimumHeight + TableMetrics.separatorHeight - separatorRoom }
        let style = CellLabelLayout.Style(rawValue: cell.style.rawValue) ?? .default
        let margins = labelMargins
        let image = cell.imageView?.image?.size
        let room = CellLabelLayout.titleWidth(style: style, width: width, leadingMargin: margins.leading, trailingMargin: margins.trailing,
                                              imageWidth: image?.width, textStart: margins.textStart, indentation: indentation)
        let limit = CGSize(width: room, height: .greatestFiniteMagnitude)
        let detail = cell.detailTextLabel.flatMap { ($0.text ?? "").isEmpty ? nil : $0.sizeThatFits(limit).height }
        let font = title.font ?? .systemFont(ofSize: 17)
        return CellLabelLayout.fittingHeight(
            style: style, imageHeight: image?.height, titleLines: title.numberOfLines, titleHeight: (title.text ?? "").isEmpty ? 0 : title.sizeThatFits(limit).height,
            detailHeight: detail, lineSpacing: font.lineHeight + font.leading, separator: separatorRoom)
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
    /// The space before a header or footer's text; observed on Mac Catalyst 27.0, pinned by runHeaderLabelTests.
    @nonobjc static let textInset: CGFloat = 16

    /// Puts the labels made so far in the content view, each at its fitting size on one line, where the table's style has
    /// them.
    @nonobjc func layOutLabels() {
        guard headerFooter.textLabel != nil || headerFooter.detailTextLabel != nil else { return }
        let content = headerFooter.contentView!
        let unlimited = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        let text = headerFooter.textLabel, detail = headerFooter.detailTextLabel
        for label in [text, detail].compactMap({ $0 }) where label.superview !== content { content.addSubview(label) }
        let size = text?.sizeThatFits(unlimited) ?? .zero
        let shown = (detail?.text ?? "").isEmpty ? nil : detail?.sizeThatFits(unlimited)
        let tops = TableMetrics.labelTops(style: TableStyle(rawValue: headerFooter.tableStyle), section: headerFooter.section,
                                          header: headerFooter.isHeader, height: content.bounds.height, text: size.height, detail: shown?.height)
        // QUIRK: in a view that runs as its table does, the text starts at the table's margin on that side, or 16 points from
        // the table's edge (20 in a table wider than 402) where the margin is less, and never before its content; the safe
        // area does not count with the margin. In one that runs the other way, it starts
        // 16 points into the content, or 20 in a wide inset grouped table that has a margin there. Observed on Mac Catalyst
        // 27.0 in tables of every style, both directions, widths of 320 to 1000 and margins of 0 to 40, pinned by
        // runHeaderLabelTests, runMirroredHeaderTests, runHeaderLabelMarginTests and runHeaderSafeAreaTests.
        // Outside a table the text is 15 points in, and not at all where it runs from right to left.
        let mirrored = runsRightToLeft, inner = headerFooter.contentMargins, outer = headerFooter.tableMargins
        let contentMargin = mirrored ? inner.right : inner.left, side = TableMetrics.sideMargin(width: bounds.width)
        let leading: CGFloat
        if headerFooter.tableStyle < 0 {
            leading = mirrored ? 0 : 15
        } else if mirrored == headerFooter.tableIsMirrored {
            leading = max(side, contentMargin, mirrored ? outer.right : outer.left) - contentMargin
        } else {
            leading = headerFooter.tableStyle == UITableView.Style.insetGrouped.rawValue && contentMargin > 0 ? headerFooter.rowSideMargin : Self.textInset
        }
        let room = max(0, content.bounds.width - leading - Self.textInset)
        func frame(_ size: CGSize, _ top: CGFloat) -> CGRect {
            directed(CGRect(x: leading, y: top, width: min(size.width, room), height: size.height), in: content.bounds)
        }
        text?.frame = frame(size, tops.text)
        detail?.frame = tops.detail.map { frame(shown ?? .zero, $0) } ?? frame(.zero, content.bounds.height - Self.hiddenDetailInset)
    }

    /// How far over the bottom a detail label that is not shown stands.
    @nonobjc private static let hiddenDetailInset: CGFloat = 3.5
}
