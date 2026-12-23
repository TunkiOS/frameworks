//
//  SystemSegmentedControlStyle_PhoneTV.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: Complete
//  ID: D74FE142C3C5A6C2CEA4987A69AEBD75 (SwiftUI)

#if os(iOS) || os(visionOS)
import CSwiftUI
import Foundation
@_spi(Private)
@_spi(ForSwiftUIOnly)
import SwiftUICore
import UIKit

// MARK: - AnySegmentedControlStyle + Default

extension AnySegmentedControlStyle {
    static let `default` = Self(SystemSegmentedControlStyle())
}

// MARK: - SystemSegmentedControlStyle

private struct SystemSegmentedControlStyle: SegmentedControlStyle {
    func body(configuration: ResolvedSegmentedControl) -> Body {
        Body(configuration: configuration)
    }

    struct Body: View {
        var configuration: ResolvedSegmentedControl

        var body: some View {
            PlatformItemListReader(flags: AllPlatformItemListFlags.self) { list in
                let items = list.items.map(SystemSegmentItem.init(base:))
                SystemSegmentedControl(
                    items: items,
                    selectedIndex: configuration.selectedIndex
                )
            } source: {
                ForEach(configuration.segments) { segment in
                    let isDisabled = !segment[IsSelectionEnabledTraitKey.self]
                    let shortcut = segment[KeyboardShortcutPickerOptionTraitKey.self]
                    segment.transformPlatformItemList(AllPlatformItemListFlags.self) { list in
                        list.modify { item in
                            item.isEnabled = !isDisabled
                            item.keyboardShortcut = shortcut
                        }
                    }
                }
                .forcePlatformItem()
            }
        }
    }
}

// MARK: - SystemSegmentedControl

private struct SystemSegmentedControl: UIViewRepresentable {
    final class UISegmentedControl: UIKit.UISegmentedControl {}

    var items: [SystemSegmentItem]
    var selectedIndex: Binding<Int?>

    func makeUIView(context: Context) -> UISegmentedControl {
        let segments: [Any] = items.map { item in
            if let text = item.base.text {
                return text.string
            } else if let image = item.base.image {
                return image
            } else {
                return ""
            }
        }
        let control = UISegmentedControl(items: segments)
        control.addTarget(
            context.coordinator,
            action: #selector(SegmentedControlCoordinator.selectionChanged(_:)),
            for: .valueChanged
        )
        return control
    }

    func updateUIView(_ control: UISegmentedControl, context: Context) {
        let changes = context.coordinator.update(configuration: self)
        context.coordinator.apply(changes, to: control, in: context.transaction)
        control.selectedSegmentIndex = selectedIndex.wrappedValue ?? UISegmentedControl.noSegment
        if control.responds(to: #selector(setter: UIKit.UISegmentedControl.isSpringLoaded)) {
            control.isSpringLoaded = context.environment.springLoadingBehavior == .enabled
        }
    }

    func makeCoordinator() -> SegmentedControlCoordinator {
        SegmentedControlCoordinator(configuration: self)
    }

    func _overrideSizeThatFits(
        _ size: inout CGSize,
        in proposedSize: _ProposedSize,
        uiView: UISegmentedControl
    ) {
        if let width = proposedSize.width {
            size.width = width
        }
    }
}

// MARK: - SegmentedControlCoordinator

private final class SegmentedControlCoordinator: PlatformViewCoordinator {
    var configuration: SystemSegmentedControl

    init(configuration: SystemSegmentedControl) {
        self.configuration = configuration
    }

    func update(configuration newConfiguration: SystemSegmentedControl) -> CollectionDifference<SystemSegmentItem> {
        let difference = newConfiguration.items.difference(from: configuration.items)
        configuration = newConfiguration
        return difference
    }

    func apply(
        _ changes: CollectionDifference<SystemSegmentItem>,
        to control: SystemSegmentedControl.UISegmentedControl,
        in transaction: Transaction
    ) {
        let animated = transaction.animation != nil
        for case let .remove(index, _, _) in changes.removals.reversed() {
            control.removeSegment(at: index, animated: animated)
        }
        var insertedIndices = IndexSet()
        for case let .insert(index, item, _) in changes.insertions {
            insertedIndices.insert(index)
            if let text = item.base.text {
                control.insertSegment(withTitle: text.string, at: index, animated: animated)
            } else {
                control.insertSegment(with: item.base.image, at: index, animated: animated)
            }
            updateSegment(item, at: index, in: control)
        }
        for (index, item) in configuration.items.enumerated() where !insertedIndices.contains(index) {
            if let text = item.base.text {
                if control.titleForSegment(at: index) != text.string {
                    control.setTitle(text.string, forSegmentAt: index)
                }
            } else if let image = item.base.image {
                if control.imageForSegment(at: index) != image {
                    control.setImage(image, forSegmentAt: index)
                }
            } else {
                control.setImage(nil, forSegmentAt: index)
            }
            updateSegment(item, at: index, in: control)
        }
    }

    private func updateSegment(_ item: SystemSegmentItem, at index: Int, in control: UIKit.UISegmentedControl) {
        control.setEnabled(item.base.isEnabled, forSegmentAt: index)
        // UIKit providers can draw and select segments without implementing
        // the private per-segment accessibility accessor.
        if control.responds(to: #selector(UIKit.UISegmentedControl._accessibilitySegmentItem(at:))),
           let segment = control._accessibilitySegmentItem(at: UInt(index)) as? UIView {
            applyAccessibility(segment, item: item)
        }
    }

    private func applyAccessibility(_ element: PlatformAccessibilityElement, item: SystemSegmentItem) {
        if let identifier = item.accessibilityIdentifier {
            (element as? UIAccessibilityIdentification)?.accessibilityIdentifier = identifier
        }
        if let effectiveText = item.base.accessibilityEffectiveText {
            element.accessibilityAttributedLabel = effectiveText
        }
        if let hint = item.accessibilityHint {
            element.accessibilityHint = hint
        }
    }

    @objc func selectionChanged(_ sender: UIKit.UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        configuration.selectedIndex.wrappedValue = index == UISegmentedControl.noSegment ? nil : index
        sender.selectedSegmentIndex = configuration.selectedIndex.wrappedValue ?? UISegmentedControl.noSegment
    }
}
#endif
