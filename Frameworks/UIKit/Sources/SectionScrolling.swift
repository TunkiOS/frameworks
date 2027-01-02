import UIKitPrivate
import Foundation
import CoreGraphics

// Sections of a compositional layout that scroll across it. Each has a scroll view of its own, in which the section's items are at
// the frames the layout gives them.

/// The scroll view of one section, and how far it is scrolled.
final class SectionScroller: NSObject, UIScrollViewDelegate {
    let view = UIScrollView()
    private weak var list: UICollectionView?
    private(set) var room: SectionScrollRoom
    private(set) var frame = CGRect.zero
    private let vertical: Bool
    private var settling = false
    private var dragStart: CGFloat = 0

    init(_ list: UICollectionView, _ room: SectionScrollRoom, vertical: Bool) {
        (self.list, self.room, self.vertical) = (list, room, vertical)
        super.init()
        view.clipsToBounds = false
        view.showsHorizontalScrollIndicator = false
        view.showsVerticalScrollIndicator = false
        view.contentInsetAdjustmentBehavior = .never
        view.delegate = self
    }

    /// Where the part on show begins, along the direction the section scrolls in.
    var offset: CGFloat { vertical ? view.contentOffset.x : view.contentOffset.y }

    /// How far the section is scrolled, as its handler is told.
    var distance: CGFloat { offset - room.start }

    /// The frame something at a frame of the layout's is seen at.
    func seen(_ frame: CGRect) -> CGRect { frame.offsetBy(dx: vertical ? -distance : 0, dy: vertical ? 0 : -distance) }

    /// The place in the layout of a point of the list, when it is beside or on the section's items.
    func place(of point: CGPoint) -> CGPoint? {
        guard vertical ? point.y >= frame.minY && point.y < frame.maxY : point.x >= frame.minX && point.x < frame.maxX else { return nil }
        return CGPoint(x: point.x + (vertical ? distance : 0), y: point.y + (vertical ? 0 : distance))
    }

    /// Follows the section as the layout places it, keeping how far it is scrolled.
    func follow(_ room: SectionScrollRoom, frame: CGRect, isNew: Bool) {
        guard isNew || room != self.room || frame != self.frame else { return }
        let distance = isNew ? 0 : distance
        settling = true
        defer { settling = false }
        (self.room, self.frame) = (room, frame)
        view.frame = frame
        // The insets make the offsets those of the layout: the content view's origin is the layout's.
        let range = room.range, end = room.contentLength
        view.contentSize = vertical ? CGSize(width: end, height: frame.height) : CGSize(width: frame.width, height: end)
        view.contentInset = vertical
            ? UIEdgeInsets(top: -frame.minY, left: -range.lowerBound, bottom: frame.minY, right: range.upperBound + room.length - end)
            : UIEdgeInsets(top: -range.lowerBound, left: -frame.minX, bottom: range.upperBound + room.length - end, right: frame.minX)
        if view.scroll.phase == .idle { move(to: room.settled(room.start + distance), animated: false) }
    }

    func apply(_ properties: UICollectionLayoutSectionOrthogonalScrollingProperties) {
        view.decelerationRate = properties.decelerationRate == .fast ? .fast : .normal
        view.bounces = properties.bounce != .never
        if vertical { view.alwaysBounceHorizontal = properties.bounce == .always } else { view.alwaysBounceVertical = properties.bounce == .always }
    }

    func move(to offset: CGFloat, animated: Bool) {
        view.setContentOffset(vertical ? CGPoint(x: offset, y: frame.minY) : CGPoint(x: frame.minX, y: offset), animated: animated)
    }

    /// Scrolls to an offset that is one to stop at already.
    func scroll(to offset: CGFloat, animated: Bool) {
        settling = true
        move(to: offset, animated: animated)
        settling = false
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // An offset a program sets is moved to where the section stops.
        if !settling, view.scroll.phase == .idle, !view.isTracking {
            settling = true
            move(to: room.settled(offset), animated: false)
            settling = false
        }
        list?.setNeedsLayout()
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) { dragStart = offset }

    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        let target = targetContentOffset.pointee
        let end = room.end(ofDragFrom: dragStart, at: offset, glidingTo: vertical ? target.x : target.y, velocity: vertical ? velocity.x : velocity.y)
        if vertical { targetContentOffset.pointee.x = end } else { targetContentOffset.pointee.y = end }
    }
}

extension UICollectionView {
    /// The scroll view a section's items are in, or the collection view.
    @nonobjc func host(ofSection section: Int) -> UIView { collection.scrollers[section]?.view ?? self }

    /// The view a supplementary view is in: what belongs to an item scrolls with it, and headers and footers do not.
    @nonobjc func host(of key: SupplementaryKey) -> UIView {
        guard key.indexPath.count == 2, collection.scrollers[key.indexPath[0]] != nil, belongsToItem(key) else { return self }
        return host(ofSection: key.indexPath[0])
    }

    @nonobjc private func belongsToItem(_ key: SupplementaryKey) -> Bool {
        guard let solution = (collectionViewLayout as? UICollectionViewCompositionalLayout)?.compositional.solution,
              solution.sections.indices.contains(key.indexPath[0]) else { return false }
        return solution.sections[key.indexPath[0]].supplementaries.contains { $0.kind == key.kind && $0.index == key.indexPath[1] }
    }

    /// The point of the layout at a point of the view, which is another one in a section that is scrolled.
    @nonobjc func layoutPoint(at point: CGPoint) -> CGPoint {
        collection.scrollers.values.lazy.compactMap { $0.place(of: point) }.first ?? point
    }

    /// Has a scroll view for each section that scrolls by itself, where the layout puts the section.
    @nonobjc private func followSections(_ record: CompositionalRecord) {
        let sections = record.solution.sections
        for (section, scroller) in collection.scrollers where !sections.indices.contains(section) || sections[section].scrollRoom == nil {
            leave(scroller, ofSection: section)
        }
        for (section, placed) in sections.enumerated() where collection.scrollers[section] != nil || placed.scrollFrame.intersects(bounds) {
            follow(section, of: record)
        }
    }

    /// Has a scroll view for a section, where the layout puts it, if the section scrolls by itself.
    @nonobjc private func follow(_ section: Int, of record: CompositionalRecord) {
        let placed = record.solution.sections[section]
        guard let room = placed.scrollRoom else { return }
        let known = collection.scrollers[section], scroller = known ?? SectionScroller(self, room, vertical: record.vertical)
        if known == nil {
            collection.scrollers[section] = scroller
            addSubview(scroller.view)
        }
        if let properties = record.descriptions[section]?.orthogonalScrollingProperties { scroller.apply(properties) }
        scroller.follow(room, frame: placed.scrollFrame, isNew: known == nil)
    }

    /// Puts what is in a section's scroll view back in the collection view, which has the section scroll no more.
    @nonobjc private func leave(_ scroller: SectionScroller, ofSection section: Int) {
        collection.scrollers[section] = nil
        for view in scroller.view.subviews where view is UICollectionReusableView { addSubview(view) }
        scroller.view.removeFromSuperview()
    }

    /// Has no section scroll by itself, until a layout asks for it.
    ///
    /// QUIRK: the sections of another layout begin at their start, even where that is a compositional layout whose sections
    /// scroll the same way; observed on Mac Catalyst 27.0, pinned by runSectionLayoutChangeTests.
    @nonobjc func leaveSections() {
        for (section, scroller) in collection.scrollers { leave(scroller, ofSection: section) }
    }

    /// The elements on show: the layout's in the bounds, and of a section that scrolls by itself those it is scrolled to.
    ///
    /// QUIRK: the layout goes on giving the elements of such a section as if it was not scrolled, and the section's handler is told
    /// of those and of the ones on show; observed on Mac Catalyst 27.0, pinned by runSectionScrollingTests.
    @nonobjc func elementsOnShow() -> [UICollectionViewLayoutAttributes] {
        let layout = collectionViewLayout, elements = layout.layoutAttributesForElements(in: bounds) ?? []
        guard let record = (layout as? UICollectionViewCompositionalLayout)?.compositional else { return elements }
        followSections(record)
        guard !collection.scrollers.isEmpty else { return elements }
        func scrolls(_ attributes: UICollectionViewLayoutAttributes) -> Bool {
            switch attributes.representedElementCategory {
            case .cell: return true
            case .supplementaryView:
                return belongsToItem(SupplementaryKey(kind: attributes.representedElementKind ?? "", indexPath: attributes.indexPath))
            default: return false
            }
        }
        var shown = elements.filter { collection.scrollers[$0.indexPath.first ?? -1] == nil }
        for (section, scroller) in collection.scrollers.sorted(by: { $0.key < $1.key }) {
            var told = elements.filter { $0.indexPath.first == section }
            let placed = record.solution.sections[section]
            func add(_ frame: CGRect, _ same: (UICollectionViewLayoutAttributes) -> Bool, _ make: () -> UICollectionViewLayoutAttributes?) {
                guard scroller.seen(frame).intersects(bounds), !told.contains(where: same), let made = make() else { return }
                told.append(made)
            }
            for (item, frame) in placed.items.enumerated() {
                let path = IndexPath(indexes: [section, item])
                add(frame, { $0.representedElementCategory == .cell && $0.indexPath == path }) { layout.layoutAttributesForItem(at: path) }
            }
            for element in placed.supplementaries {
                let path = IndexPath(indexes: [section, element.index])
                add(element.frame, { $0.representedElementKind == element.kind && $0.representedElementCategory == .supplementaryView && $0.indexPath == path }) {
                    layout.layoutAttributesForSupplementaryView(ofKind: element.kind, at: path)
                }
            }
            shown += told.filter { !scrolls($0) || scroller.seen($0.frame).intersects(bounds) }
            if let handler = record.descriptions[section]?.visibleItemsInvalidationHandler, let environment = record.environment, !told.isEmpty {
                let offset = record.vertical ? CGPoint(x: scroller.distance, y: contentOffset.y) : CGPoint(x: contentOffset.x, y: scroller.distance)
                handler(told.map(CompositionalVisibleItem.init), offset, environment)
            }
        }
        return shown
    }

    /// Scrolls the section an item is in to the item, if it scrolls by itself.
    ///
    /// QUIRK: a position along the other direction leaves a section that scrolls continuously as it is, and others show the item;
    /// observed on Mac Catalyst 27.0, pinned by runSectionScrollingTests.
    @nonobjc func scrollSection(to indexPath: IndexPath, at position: UICollectionView.ScrollPosition, animated: Bool) {
        guard let frame = layoutAttributesForItem(at: indexPath)?.frame,
              let record = (collectionViewLayout as? UICollectionViewCompositionalLayout)?.compositional,
              record.solution.sections.indices.contains(indexPath[0]) else { return }
        // An animated scroll begins before a section far away is on show.
        if collection.scrollers[indexPath[0]] == nil { follow(indexPath[0], of: record) }
        guard let scroller = collection.scrollers[indexPath[0]] else { return }
        let vertical = record.vertical
        let starts: UICollectionView.ScrollPosition = vertical ? .left : .top, ends: UICollectionView.ScrollPosition = vertical ? .right : .bottom
        let center: UICollectionView.ScrollPosition = vertical ? .centeredHorizontally : .centeredVertically
        let place: SectionScrollRoom.Place = position.contains(starts) ? .start : position.contains(center) ? .center : position.contains(ends) ? .end : .nearest
        if place == .nearest, !position.isEmpty, scroller.room.behavior == .continuous { return }
        let offset = scroller.room.offset(showing: vertical ? frame.minX : frame.minY, vertical ? frame.maxX : frame.maxY, at: place, from: scroller.offset)
        scroller.scroll(to: offset, animated: animated)
    }
}
