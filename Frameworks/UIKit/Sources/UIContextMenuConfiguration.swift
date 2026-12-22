import Foundation

@objc @implementation
extension UIContextMenuConfiguration {
    @nonobjc final let configurationRecord = ContextMenuConfigurationRecord()

    /// Makes a configuration; a nil identifier becomes a new UUID.
    @objc(initWithCompatIdentifier:previewProvider:actionProvider:)
    init(_compatIdentifier identifier: (any NSCopying)?, previewProvider: UIContextMenuContentPreviewProvider?, actionProvider: UIContextMenuActionProvider?) {
        configurationRecord.identifier = identifier ?? NSUUID()
        configurationRecord.previewProvider = previewProvider
        configurationRecord.actionProvider = actionProvider
        super.init()
    }

    /// A configuration with a new identifier and no providers.
    @objc convenience override init() {
        self.init(_compatIdentifier: nil, previewProvider: nil, actionProvider: nil)
    }

    /// The configuration's name.
    @objc var identifier: any NSCopying { configurationRecord.identifier }

    /// The other items the menu acts on; none at first.
    @objc var secondaryItemIdentifiers: Set<AnyHashable> {
        get { configurationRecord.secondaryItems }
        set { configurationRecord.secondaryItems = newValue }
    }

    /// QUIRK: the badge count starts at NSIntegerMax, meaning no badge;
    /// observed on Mac Catalyst 27.0 through
    /// -[UIContextMenuConfiguration badgeCount], pinned by runMenuTests.
    @objc var badgeCount: Int {
        get { configurationRecord.badgeCount }
        set { configurationRecord.badgeCount = newValue }
    }

    /// The order of the menu's elements; automatic at first.
    @objc var preferredMenuElementOrder: UIContextMenuConfiguration.ElementOrder {
        get { configurationRecord.order }
        set { configurationRecord.order = newValue }
    }

    /// Whether typing picks an element; on at first.
    @objc var allowsTypeSelect: Bool {
        get { configurationRecord.typeSelect }
        set { configurationRecord.typeSelect = newValue }
    }
}

/// A configuration's values, in an object of their own.
final class ContextMenuConfigurationRecord {
    var identifier: any NSCopying = NSUUID()
    var previewProvider: UIContextMenuContentPreviewProvider?
    var actionProvider: UIContextMenuActionProvider?
    var secondaryItems: Set<AnyHashable> = []
    var badgeCount = Int.max
    var order: UIContextMenuConfiguration.ElementOrder = .automatic
    var typeSelect = true
}
