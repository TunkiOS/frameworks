import Foundation
import ObjectiveC

@objc(UIKitAdditions) @implementation
extension NSItemProvider {
    /// Data for apps of the same team.
    @objc var teamData: Data? {
        get { itemProviderAdditions.teamData }
        set { itemProviderAdditions.teamData = newValue }
    }

    /// The size the item would like to be shown at.
    @objc var preferredPresentationSize: CGSize {
        get { itemProviderAdditions.size }
        set { itemProviderAdditions.size = newValue }
    }

    /// How the item would like to be shown.
    @objc var preferredPresentationStyle: UIPreferredPresentationStyle {
        get { itemProviderAdditions.style }
        set { itemProviderAdditions.style = newValue }
    }
}

/// The values UIKit keeps for an item provider.
final class ItemProviderAdditions {
    var teamData: Data?
    var size = CGSize.zero
    var style = UIPreferredPresentationStyle.unspecified
}

private nonisolated(unsafe) var itemProviderAdditionsKey: UInt8 = 0

extension NSItemProvider {
    /// The provider's UIKit values, made when first asked for.
    @nonobjc var itemProviderAdditions: ItemProviderAdditions {
        if let values = objc_getAssociatedObject(self, &itemProviderAdditionsKey) as? ItemProviderAdditions { return values }
        let values = ItemProviderAdditions()
        objc_setAssociatedObject(self, &itemProviderAdditionsKey, values, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return values
    }
}
