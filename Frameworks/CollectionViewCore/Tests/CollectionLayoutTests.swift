import Foundation
import CoreGraphics
import CollectionViewCore

// The parts a compositional layout is described with, as the system's on macOS 27.0 and Mac Catalyst 27.0.

private func insets(_ top: CGFloat, _ leading: CGFloat, _ bottom: CGFloat, _ trailing: CGFloat) -> NSDirectionalEdgeInsets {
    NSDirectionalEdgeInsets(top: top, leading: leading, bottom: bottom, trailing: trailing)
}

func runCollectionLayoutTests() {
    runDimensionAndSpacingTests()
    runItemTests()
    runGroupTests()
    runSupplementaryItemTests()
    runSectionTests()
}

private func runDimensionAndSpacingTests() {
    let absolute = NSCollectionLayoutDimension.absolute(10), estimated = NSCollectionLayoutDimension.estimated(44)
    let wide = NSCollectionLayoutDimension.fractionalWidth(0.5), tall = NSCollectionLayoutDimension.fractionalHeight(0.25)
    let uniform = NSCollectionLayoutDimension.uniformAcrossSiblings(estimate: 30)
    check(absolute.isAbsolute && !absolute.isEstimated && !absolute.isFractionalWidth && !absolute.isFractionalHeight && absolute.dimension == 10, "an absolute dimension")
    check(estimated.isEstimated && !estimated.isAbsolute && !estimated.isUniformAcrossSiblings && estimated.dimension == 44, "an estimated dimension")
    check(wide.isFractionalWidth && !wide.isFractionalHeight && wide.dimension == 0.5 && tall.isFractionalHeight && !tall.isFractionalWidth && tall.dimension == 0.25,
          "fractional dimensions")
    check(uniform.isUniformAcrossSiblings && uniform.isEstimated && !uniform.isAbsolute && uniform.dimension == 30, "an estimate siblings share is an estimate too")
    check(absolute.isEqual(NSCollectionLayoutDimension.absolute(10)) && !absolute.isEqual(NSCollectionLayoutDimension.absolute(11)), "dimensions are equal by their number")
    check(!absolute.isEqual(NSCollectionLayoutDimension.estimated(10)) && !NSCollectionLayoutDimension.fractionalWidth(1).isEqual(NSCollectionLayoutDimension.fractionalHeight(1))
            && !uniform.isEqual(NSCollectionLayoutDimension.estimated(30)), "dimensions of different kinds are not equal")
    let copied = absolute.copy() as? NSCollectionLayoutDimension
    check(copied !== absolute && copied?.isEqual(absolute) == true, "a dimension's copy is another, equal dimension")

    let size = NSCollectionLayoutSize(widthDimension: absolute, heightDimension: wide)
    check(size.widthDimension === absolute && size.heightDimension === wide, "a size keeps the dimensions it is given")
    check(size.isEqual(NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .fractionalWidth(0.5)))
            && !size.isEqual(NSCollectionLayoutSize(widthDimension: wide, heightDimension: absolute)), "sizes are equal by their dimensions")
    let sizeCopy = size.copy() as? NSCollectionLayoutSize
    check(sizeCopy !== size && sizeCopy?.isEqual(size) == true, "a size's copy is another, equal size")

    let fixed = NSCollectionLayoutSpacing.fixed(4), flexible = NSCollectionLayoutSpacing.flexible(4)
    check(fixed.isFixed && !fixed.isFlexible && flexible.isFlexible && !flexible.isFixed && fixed.spacing == 4 && flexible.spacing == 4, "fixed and flexible spacing")
    check(fixed.isEqual(NSCollectionLayoutSpacing.fixed(4)) && !fixed.isEqual(flexible) && !fixed.isEqual(NSCollectionLayoutSpacing.fixed(5)), "spacing is equal by amount and kind")
    check((fixed.copy() as? NSCollectionLayoutSpacing) !== fixed && (fixed.copy() as? NSCollectionLayoutSpacing)?.isEqual(fixed) == true, "a spacing's copy is another, equal spacing")

    let edges = NSCollectionLayoutEdgeSpacing(leading: fixed, top: nil, trailing: flexible, bottom: nil)
    check(edges.leading === fixed && edges.top == nil && edges.trailing === flexible && edges.bottom == nil, "edge spacing keeps its sides, nil ones too")
    check(edges.isEqual(NSCollectionLayoutEdgeSpacing(leading: .fixed(4), top: nil, trailing: .flexible(4), bottom: nil))
            && !edges.isEqual(NSCollectionLayoutEdgeSpacing(leading: .fixed(4), top: .fixed(0), trailing: .flexible(4), bottom: nil)), "edge spacing is equal by its sides")
    check((edges.copy() as? NSCollectionLayoutEdgeSpacing) !== edges, "edge spacing's copy is another object")

    let corner = NSCollectionLayoutAnchor(edges: 3)
    let moved = NSCollectionLayoutAnchor(edges: 1, fractionalOffset: CGPoint(x: 0.5, y: -0.5))
    check(corner.edges == 3 && corner.offset == .zero && corner.isAbsoluteOffset && !corner.isFractionalOffset, "an anchor on edges has no offset, in points")
    check(moved.edges == 1 && moved.offset == CGPoint(x: 0.5, y: -0.5) && moved.isFractionalOffset && !moved.isAbsoluteOffset, "an anchor with a fractional offset")
    check(corner.isEqual(NSCollectionLayoutAnchor(edges: 3, absoluteOffset: .zero)) && !corner.isEqual(NSCollectionLayoutAnchor(edges: 3, fractionalOffset: .zero))
            && !corner.isEqual(NSCollectionLayoutAnchor(edges: 1)), "anchors are equal by edges, offset and the offset's kind")
    check((corner.copy() as? NSCollectionLayoutAnchor) !== corner, "an anchor's copy is another object")
}

private func runItemTests() {
    let size = NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .absolute(10))
    let item = NSCollectionLayoutItem(layoutSize: size)
    check(item.layoutSize !== size && item.layoutSize.isEqual(size) && item.layoutSize === item.layoutSize && item.supplementaryItems.isEmpty && item.contentInsets.top == 0 && item.contentInsets.trailing == 0, "a new item has a copy of the size it is made with")
    let spacing = item.edgeSpacing
    check(spacing != nil && spacing?.leading?.isFixed == true && spacing?.leading?.spacing == 0 && spacing?.top?.spacing == 0 && spacing?.trailing?.spacing == 0
            && spacing?.bottom?.isFixed == true && item.edgeSpacing === spacing, "a new item's edge spacing is fixed at zero on every side")
    item.edgeSpacing = nil
    check(item.edgeSpacing == nil, "edge spacing can be set to nil")
    let given = NSCollectionLayoutEdgeSpacing(leading: .fixed(4), top: nil, trailing: nil, bottom: nil)
    item.edgeSpacing = given
    check(item.edgeSpacing !== given && item.edgeSpacing?.isEqual(given) == true, "an item keeps a copy of the edge spacing it is given")

    let other = NSCollectionLayoutItem(layoutSize: size)
    check(!item.isEqual(other), "items with different edge spacing are not equal")
    other.edgeSpacing = given
    check(item.isEqual(other) && other.isEqual(item), "items made apart with the same values are equal")
    let copied = item.copy() as! NSCollectionLayoutItem
    check(copied !== item && copied.isEqual(item) && copied.layoutSize !== item.layoutSize && copied.layoutSize.isEqual(item.layoutSize),
          "an item's copy is another, equal item with a size of its own")
    copied.contentInsets = insets(1, 2, 3, 4)
    check(!copied.isEqual(item) && copied.contentInsets.leading == 2 && copied.contentInsets.bottom == 3 && item.contentInsets.leading == 0, "a copy changes alone")

    let custom = NSCollectionLayoutGroupCustomItem(frame: CGRect(x: 1, y: 2, width: 3, height: 4))
    let raised = NSCollectionLayoutGroupCustomItem(frame: CGRect(x: 1, y: 2, width: 3, height: 4), zIndex: 5)
    check(custom.frame == CGRect(x: 1, y: 2, width: 3, height: 4) && custom.zIndex == 0 && raised.zIndex == 5, "custom items keep a frame and an order, 0 by default")
    check((custom.copy() as? NSCollectionLayoutGroupCustomItem) !== custom, "a custom item's copy is another object")
}

private func runGroupTests() {
    let size = NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .absolute(10))
    let first = NSCollectionLayoutItem(layoutSize: size), second = NSCollectionLayoutItem(layoutSize: size)
    second.contentInsets = insets(1, 1, 1, 1)
    let row = NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [first, second])
    check(row.subitems.count == 2 && row.subitems[0] !== first && row.subitems[0].isEqual(first) && row.subitems[1].isEqual(second) && row.subitems[0] === row.subitems[0],
          "a group holds copies of the items it is made with")
    check(row.interItemSpacing?.isFixed == true && row.interItemSpacing?.spacing == 0 && row.supplementaryItems.isEmpty && row.edgeSpacing?.leading?.spacing == 0,
          "a new group's spacing between items is fixed at zero")
    row.interItemSpacing = nil
    check(row.interItemSpacing == nil, "the spacing between items can be set to nil")
    row.interItemSpacing = .fixed(0)

    let column = NSCollectionLayoutGroup.vertical(layoutSize: size, subitems: [first, second])
    let counted = NSCollectionLayoutGroup.horizontal(layoutSize: size, subitem: first, count: 3)
    let repeated = NSCollectionLayoutGroup.horizontal(layoutSize: size, repeatingSubitem: first, count: 3)
    check(counted.subitems.count == 1 && counted.subitems[0] !== first && repeated.subitems.count == 1 && repeated.subitems[0] !== first,
          "a group of a counted item holds one copy of it")
    check(row.isEqual(NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [first, second])) && !row.isEqual(column)
            && !counted.isEqual(NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [first])), "groups are equal by arrangement, count and items")
    check(first.isEqual(NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [first])), "an item finds a group of its size equal to it")
    let copied = counted.copy() as! NSCollectionLayoutGroup
    check(copied !== counted && copied.isEqual(counted) && copied.subitems[0] !== counted.subitems[0], "a group's copy is another, equal group with items of its own")

    let badge = NSCollectionLayoutSupplementaryItem(layoutSize: size, elementKind: "badge", containerAnchor: NSCollectionLayoutAnchor(edges: 3))
    row.supplementaryItems = [badge]
    check(row.supplementaryItems.count == 1 && row.supplementaryItems.first === badge, "a group's supplementary items can be set")

    let frame = NSCollectionLayoutGroupCustomItem(frame: CGRect(x: 0, y: 0, width: 5, height: 5))
    let custom = NSCollectionLayoutGroup.custom(layoutSize: size) { _ in [frame] }
    check(custom.subitems.isEmpty, "a custom group has no subitems")
    check(!row.visualDescription().isEmpty, "a group describes itself in text")

    guard testsThisRepository else { return }
    func values(_ group: NSCollectionLayoutGroup) -> [Int] { [group._compatArrangement, group._compatCount, group._compatCountKind] }
    check(values(row) == [0, 0, 0] && values(column) == [1, 0, 0] && values(counted) == [0, 3, 1] && values(repeated) == [0, 3, 2] && values(custom) == [2, 0, 0],
          "a group tells the layouts its arrangement, its count and what the count means")
    check(custom._compatItemProvider?(NSNull()).first === frame && row._compatItemProvider == nil, "a custom group tells the layouts its block")
    check(values(copied) == [0, 3, 1], "a group's copy keeps the arrangement and count")
}

private func runSupplementaryItemTests() {
    let size = NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .absolute(10))
    let corner = NSCollectionLayoutAnchor(edges: 3), middle = NSCollectionLayoutAnchor(edges: 1, fractionalOffset: CGPoint(x: 0.5, y: 0))
    let badge = NSCollectionLayoutSupplementaryItem(layoutSize: size, elementKind: "badge", containerAnchor: corner)
    check(badge.zIndex == 1 && badge.elementKind == "badge" && badge.containerAnchor === corner && badge.itemAnchor == nil && badge.layoutSize.isEqual(size),
          "a supplementary item is ordered at 1, above its item, with the anchor it is given")
    let both = NSCollectionLayoutSupplementaryItem(layoutSize: size, elementKind: "badge", containerAnchor: corner, itemAnchor: middle)
    check(both.itemAnchor === middle && !both.isEqual(badge), "a supplementary item keeps its own anchor")
    let owner = NSCollectionLayoutItem(layoutSize: size, supplementaryItems: [badge])
    check(owner.supplementaryItems.count == 1 && owner.supplementaryItems.first === badge, "an item keeps the supplementary items it is given")
    both.zIndex = 9
    let copied = both.copy() as! NSCollectionLayoutSupplementaryItem
    check(copied !== both && copied.zIndex == 9 && copied.elementKind == "badge" && copied.itemAnchor?.isEqual(middle) == true && copied.isEqual(both),
          "a supplementary item's copy keeps its order, kind and anchors")

    let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "header", alignment: 1)
    check(header.extendsBoundary && !header.pinToVisibleBounds && header.alignment == 1 && header.offset == .zero && header.zIndex == 1 && header.elementKind == "header",
          "a boundary item extends its section, is not pinned and has no offset")
    check(header.containerAnchor == nil && header.itemAnchor == nil, "a boundary item has no anchors")
    let footer = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "footer", alignment: 6, absoluteOffset: CGPoint(x: 3, y: 4))
    footer.pinToVisibleBounds = true
    footer.extendsBoundary = false
    footer.zIndex = 7
    let footerCopy = footer.copy() as! NSCollectionLayoutBoundarySupplementaryItem
    check(footerCopy !== footer && footerCopy.alignment == 6 && footerCopy.offset == CGPoint(x: 3, y: 4) && footerCopy.pinToVisibleBounds && !footerCopy.extendsBoundary
            && footerCopy.zIndex == 7 && footerCopy.elementKind == "footer", "a boundary item's copy keeps everything")
    check(!header.isEqual(NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "header", alignment: 5))
            && !header.isEqual(NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "footer", alignment: 1))
            && header.isEqual(NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "header", alignment: 1)),
          "boundary items are equal by kind and alignment")
    let plain = NSCollectionLayoutItem(layoutSize: size)
    check(plain.isEqual(header) && !header.isEqual(plain), "an item finds a boundary item of its size equal, which does not find the item equal")

    let background = NSCollectionLayoutDecorationItem.background(elementKind: "background")
    check(background.zIndex == 0 && background.elementKind == "background" && background.layoutSize.widthDimension.isFractionalWidth
            && background.layoutSize.widthDimension.dimension == 1 && background.layoutSize.heightDimension.isFractionalHeight
            && background.layoutSize.heightDimension.dimension == 1, "a background is ordered at 0 and fills its section")
    check(background.edgeSpacing == nil && background.supplementaryItems.isEmpty, "a background keeps no edge spacing")
    let backgroundCopy = background.copy() as! NSCollectionLayoutDecorationItem
    backgroundCopy.zIndex = 4
    check(backgroundCopy.elementKind == "background" && !backgroundCopy.isEqual(background), "backgrounds ordered differently are not equal")
}

private func runSectionTests() {
    let size = NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .absolute(10))
    let group = NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)])
    let section = NSCollectionLayoutSection(group: group)
    check(section.contentInsets.top == 0 && section.contentInsets.leading == 0 && section.interGroupSpacing == 0 && section.orthogonalScrollingBehavior == 0
            && section.boundarySupplementaryItems.isEmpty && section.decorationItems.isEmpty && section.supplementariesFollowContentInsets
            && section.visibleItemsInvalidationHandler == nil, "a new section")
    check(section.contentInsetsReference == 0 && section.supplementaryContentInsetsReference == 0, "a new section's insets are measured from the system's choice")
    let scrolling = section.orthogonalScrollingProperties
    check(scrolling === section.orthogonalScrollingProperties && scrolling.decelerationRate == -1 && scrolling.bounce == 0,
          "a section has scrolling properties, with the automatic rate and bounce")
    let scrollingCopy = scrolling.copy() as! UICollectionLayoutSectionOrthogonalScrollingProperties
    check(scrollingCopy !== scrolling && scrollingCopy.isEqual(scrolling), "scrolling properties copy to another, equal object")

    check(section.isEqual(NSCollectionLayoutSection(group: group)), "sections made apart with the same group are equal")
    let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "header", alignment: 1)
    let background = NSCollectionLayoutDecorationItem.background(elementKind: "background")
    section.boundarySupplementaryItems = [header]
    section.decorationItems = [background]
    check(section.boundarySupplementaryItems.first === header && section.decorationItems.first !== background && section.decorationItems.first?.isEqual(background) == true,
          "a section keeps the boundary items it is given, and copies of the backgrounds")
    section.interGroupSpacing = 5
    section.contentInsets = insets(1, 2, 3, 4)
    section.orthogonalScrollingBehavior = 3
    section.supplementariesFollowContentInsets = false
    check(section.supplementaryContentInsetsReference == 0, "turning off following the content insets leaves the reference")
    section.supplementariesFollowContentInsets = true
    section.supplementaryContentInsetsReference = 0
    check(!section.supplementariesFollowContentInsets, "setting the reference, to what it was too, stops following the content insets")
    section.supplementaryContentInsetsReference = 2
    section.contentInsetsReference = 3
    check(!section.supplementariesFollowContentInsets, "setting the reference leaves whether the content insets are followed")
    check(!section.isEqual(NSCollectionLayoutSection(group: group)), "sections with different spacing are not equal")
    let copied = section.copy() as! NSCollectionLayoutSection
    check(copied !== section && copied.isEqual(section) && copied.interGroupSpacing == 5 && copied.contentInsets.bottom == 3 && copied.orthogonalScrollingBehavior == 3
            && copied.boundarySupplementaryItems.first === header && copied.decorationItems.first !== section.decorationItems.first && copied.decorationItems.first?.isEqual(background) == true && !copied.supplementariesFollowContentInsets
            && copied.supplementaryContentInsetsReference == 2 && copied.contentInsetsReference == 3, "a section's copy keeps everything")
    check(copied.orthogonalScrollingProperties !== scrolling, "a section's copy has scrolling properties of its own")
    copied.interGroupSpacing = 6
    check(section.interGroupSpacing == 5, "a section's copy changes alone")
    if testsThisRepository { check(section._compatGroup === group && copied._compatGroup === group, "a section tells the layouts its group") }
}
