import UIKitPrivate
import Foundation
import CoreGraphics

// The Objective-C side of cells' configurations. The Swift side is `Overlay/CellConfiguration.swift`;
// both keep their values in the cell's `ConfigurationRecord`.

/// A background configuration given in Objective-C, as Swift keeps it.
func backgroundValue(_ object: __UIBackgroundConfiguration?) -> UIBackgroundConfiguration? {
    guard let object else { return nil }
    var value = UIBackgroundConfiguration.clear()
    value._object = object.copy() as! __UIBackgroundConfiguration
    value._programSetBackgroundColor = true
    value._programSetCornerRadius = true
    return value
}

/// A background configuration kept in Swift, as Objective-C sees it.
func backgroundObject(_ value: UIBackgroundConfiguration?) -> __UIBackgroundConfiguration? {
    value.map { $0._object.copy() as! __UIBackgroundConfiguration }
}

@objc(UICollectionViewCellConfiguration) @implementation
extension UICollectionViewCell {
    /// The current state as an Objective-C object.
    @objc(configurationState) var __configurationState: __UICellConfigurationState { configurationState._bridgeToObjectiveC() }

    /// Asks for an update before the next layout.
    @objc func setNeedsUpdateConfiguration() { setNeedsUpdate() }

    /// Updates the content and background from the values last set and calls the handler.
    @objc(updateConfigurationUsingState:) func __updateConfiguration(using state: __UICellConfigurationState) {
        runDefaultUpdate(UICellConfigurationState._unconditionallyBridgeFromObjectiveC(state), state)
    }

    /// The update handler as Objective-C sees it.
    @objc(configurationUpdateHandler) var __configurationUpdateHandler: ((UICollectionViewCell, __UICellConfigurationState) -> Void)? {
        get { configurationRecord.handlerObject as? (UICollectionViewCell, __UICellConfigurationState) -> Void }
        set {
            configurationRecord.handlerObject = newValue
            configurationRecord.handler = newValue.map { block in
                { view, _, objcState in block(view as! UICollectionViewCell, objcState as! __UICellConfigurationState) }
            }
            setNeedsUpdate()
        }
    }

    /// The content as Objective-C sees it.
    @objc(contentConfiguration) var __contentConfiguration: (any __UIContentConfiguration)? {
        get { configurationRecord.content?.objcValue }
        set { setContent(StoredContent.from(objc: newValue)) }
    }

    /// Whether the content follows the state; true by default.
    @objc var automaticallyUpdatesContentConfiguration: Bool {
        get { configurationRecord.automaticContent }
        set { configurationRecord.automaticContent = newValue }
    }

    /// A clear background; a list cell's is a list cell background.
    @objc(defaultBackgroundConfiguration) func __defaultBackgroundConfiguration() -> __UIBackgroundConfiguration {
        backgroundObject(defaultBackgroundConfiguration())!
    }

    /// The background as Objective-C sees it.
    @objc(backgroundConfiguration) var __backgroundConfiguration: __UIBackgroundConfiguration? {
        get { backgroundObject(configurationRecord.background) }
        set { backgroundConfiguration = backgroundValue(newValue) }
    }

    /// Whether the background follows the state; true by default.
    @objc var automaticallyUpdatesBackgroundConfiguration: Bool {
        get { configurationRecord.automaticBackground }
        set { configurationRecord.automaticBackground = newValue }
    }
}

@objc(UITableViewCellConfiguration) @implementation
extension UITableViewCell {
    /// The current state as an Objective-C object.
    @objc(configurationState) var __configurationState: __UICellConfigurationState { configurationState._bridgeToObjectiveC() }

    /// Asks for an update before the next layout.
    @objc func setNeedsUpdateConfiguration() { setNeedsUpdate() }

    /// Updates the content and background from the values last set and calls the handler.
    @objc(updateConfigurationUsingState:) func __updateConfiguration(using state: __UICellConfigurationState) {
        runDefaultUpdate(UICellConfigurationState._unconditionallyBridgeFromObjectiveC(state), state)
    }

    /// The update handler as Objective-C sees it.
    @objc(configurationUpdateHandler) var __configurationUpdateHandler: ((UITableViewCell, __UICellConfigurationState) -> Void)? {
        get { configurationRecord.handlerObject as? (UITableViewCell, __UICellConfigurationState) -> Void }
        set {
            configurationRecord.handlerObject = newValue
            configurationRecord.handler = newValue.map { block in
                { view, _, objcState in block(view as! UITableViewCell, objcState as! __UICellConfigurationState) }
            }
            setNeedsUpdate()
        }
    }

    /// The list content a cell of this style starts from.
    @objc(defaultContentConfiguration) func __defaultContentConfiguration() -> __UIListContentConfiguration {
        __UIListContentConfiguration.make(defaultContentConfiguration())
    }

    /// The content as Objective-C sees it.
    @objc(contentConfiguration) var __contentConfiguration: (any __UIContentConfiguration)? {
        get { configurationRecord.content?.objcValue }
        set { setTableContent(StoredContent.from(objc: newValue)) }
    }

    /// Whether the content follows the state; true by default.
    @objc var automaticallyUpdatesContentConfiguration: Bool {
        get { configurationRecord.automaticContent }
        set { configurationRecord.automaticContent = newValue }
    }

    /// A list cell background.
    @objc(defaultBackgroundConfiguration) func __defaultBackgroundConfiguration() -> __UIBackgroundConfiguration {
        backgroundObject(defaultBackgroundConfiguration())!
    }

    /// The background as Objective-C sees it.
    @objc(backgroundConfiguration) var __backgroundConfiguration: __UIBackgroundConfiguration? {
        get { backgroundObject(configurationRecord.background) }
        set { backgroundConfiguration = backgroundValue(newValue) }
    }

    /// Whether the background follows the state; true by default.
    @objc var automaticallyUpdatesBackgroundConfiguration: Bool {
        get { configurationRecord.automaticBackground }
        set { configurationRecord.automaticBackground = newValue }
    }
}

@objc(UITableViewHeaderFooterViewConfiguration) @implementation
extension UITableViewHeaderFooterView {
    /// The current state as an Objective-C object.
    @objc(configurationState) var __configurationState: __UIViewConfigurationState { configurationState._bridgeToObjectiveC() }

    /// Asks for an update before the next layout.
    @objc func setNeedsUpdateConfiguration() { setNeedsUpdate() }

    /// Updates the content and background from the values last set and calls the handler.
    @objc(updateConfigurationUsingState:) func __updateConfiguration(using state: __UIViewConfigurationState) {
        runDefaultUpdate(UIViewConfigurationState._unconditionallyBridgeFromObjectiveC(state), state)
    }

    /// The update handler as Objective-C sees it.
    @objc(configurationUpdateHandler) var __configurationUpdateHandler: ((UITableViewHeaderFooterView, __UIViewConfigurationState) -> Void)? {
        get { configurationRecord.handlerObject as? (UITableViewHeaderFooterView, __UIViewConfigurationState) -> Void }
        set {
            configurationRecord.handlerObject = newValue
            configurationRecord.handler = newValue.map { block in
                { view, _, objcState in block(view as! UITableViewHeaderFooterView, objcState) }
            }
            setNeedsUpdate()
        }
    }

    /// A header's list content.
    @objc(defaultContentConfiguration) func __defaultContentConfiguration() -> __UIListContentConfiguration {
        __UIListContentConfiguration.make(defaultContentConfiguration())
    }

    /// The content as Objective-C sees it.
    @objc(contentConfiguration) var __contentConfiguration: (any __UIContentConfiguration)? {
        get { configurationRecord.content?.objcValue }
        set { setHeaderFooterContent(StoredContent.from(objc: newValue)) }
    }

    /// Whether the content follows the state; true by default.
    @objc var automaticallyUpdatesContentConfiguration: Bool {
        get { configurationRecord.automaticContent }
        set { configurationRecord.automaticContent = newValue }
    }

    /// A list header background.
    @objc(defaultBackgroundConfiguration) func __defaultBackgroundConfiguration() -> __UIBackgroundConfiguration {
        backgroundObject(defaultBackgroundConfiguration())!
    }

    /// The background as Objective-C sees it.
    @objc(backgroundConfiguration) var __backgroundConfiguration: __UIBackgroundConfiguration? {
        get { backgroundObject(configurationRecord.background) }
        set { backgroundConfiguration = backgroundValue(newValue) }
    }

    /// Whether the background follows the state; true by default.
    @objc var automaticallyUpdatesBackgroundConfiguration: Bool {
        get { configurationRecord.automaticBackground }
        set { configurationRecord.automaticBackground = newValue }
    }
}

extension UICollectionViewCell: ConfigurationHost {
    var configurationRecord: ConfigurationRecord { collectionCell.configuration }
    var hostedContentView: UIView {
        get { collectionCell.contentView }
        set {
            collectionCell.contentView = newValue
            takeDirection(newValue)
        }
    }
    func hostState() -> (any UIConfigurationState, __UIViewConfigurationState) {
        let state = configurationState
        return (state, state._bridgeToObjectiveC())
    }

    /// Runs a waiting configuration update through the overridable update method.
    @nonobjc func updateConfigurationIfWaiting() {
        takeWaitingUpdate { updateConfiguration(using: configurationState) }
    }
}

extension UITableViewCell: ConfigurationHost {
    var configurationRecord: ConfigurationRecord { cell.configuration }
    var hostedContentView: UIView {
        get { cell.contentView }
        set {
            cell.contentView = newValue
            takeDirection(newValue)
        }
    }
    func hostState() -> (any UIConfigurationState, __UIViewConfigurationState) {
        let state = configurationState
        return (state, state._bridgeToObjectiveC())
    }

    /// Sets the content; the built-in labels and image view go with the old content view, as observed
    /// on Mac Catalyst 27.0.
    @nonobjc func setTableContent(_ content: StoredContent?) {
        setContent(content)
        cell.placement?.table?.contentChanged(in: self)
        cell.textLabel = nil
        cell.detailTextLabel = nil
        cell.imageView = nil
    }

    /// Runs a waiting configuration update through the overridable update method.
    @nonobjc func updateConfigurationIfWaiting() {
        takeWaitingUpdate { updateConfiguration(using: configurationState) }
    }
}

extension UITableViewHeaderFooterView: ConfigurationHost {
    var configurationRecord: ConfigurationRecord { headerFooter.configuration }
    var hostedContentView: UIView {
        get { headerFooter.contentView }
        set {
            headerFooter.contentView = newValue
            takeDirection(newValue)
        }
    }
    func hostState() -> (any UIConfigurationState, __UIViewConfigurationState) {
        let state = configurationState
        return (state, state._bridgeToObjectiveC())
    }

    /// Sets the content; the labels go with the old content view.
    @nonobjc func setHeaderFooterContent(_ content: StoredContent?) {
        setContent(content)
        headerFooter.textLabel = nil
        headerFooter.detailTextLabel = nil
    }

    /// Runs a waiting configuration update through the overridable update method.
    @nonobjc func updateConfigurationIfWaiting() {
        takeWaitingUpdate { updateConfiguration(using: configurationState) }
    }
}

@objc @implementation
extension UICollectionViewListCell {
    @nonobjc final let listCell = ListCellRecord()

    /// Makes a list cell at a frame with a list cell background.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpListCell()
    }

    /// Makes a list cell with a list cell background, and the archived indentation and accessories.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpListCell()
        decodeListCell(from: coder)
    }

    /// Writes the indentation and accessories after a cell's values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeListCell(to: coder)
    }

    /// A cell's list content.
    @objc(defaultContentConfiguration) func __defaultContentConfiguration() -> __UIListContentConfiguration {
        __UIListContentConfiguration.make(defaultContentConfiguration())
    }

    /// How many levels the content is indented.
    @objc var indentationLevel: Int {
        get { listCell.indentationLevel }
        set { listCell.indentationLevel = newValue; setNeedsLayout() }
    }

    /// The width of a level; 10 by default, as observed on Mac Catalyst 27.0.
    @objc var indentationWidth: CGFloat {
        get { listCell.indentationWidth }
        set { listCell.indentationWidth = newValue; listCell.setsIndentationWidth = true; setNeedsLayout() }
    }

    /// Whether accessories are indented with the content; true by default.
    @objc var indentsAccessories: Bool {
        get { listCell.indentsAccessories }
        set { listCell.indentsAccessories = newValue; setNeedsLayout() }
    }

    /// The accessories as Objective-C objects, in the order given.
    @objc(accessories) var __accessories: [__UICellAccessory] {
        get { listCell.objcAccessories }
        set {
            listCell.objcAccessories = newValue
            accessoriesChanged()
        }
    }

    /// A guide along the bottom edge, half a point high.
    @objc var separatorLayoutGuide: UILayoutGuide { listCell.separatorGuide }

    /// Places the accessories and the content between them, then the separator guide at the content's text.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        let content = layOutAccessories()
        contentView.frame = content
        let start = separatorStart(content: content)
        collectionCell.separatorStart = start
        let begins = max(start, directed(content, in: bounds).minX)
        listCell.separatorGuide._compatSetLayoutFrame(directed(CGRect(x: begins, y: bounds.height - 0.5, width: max(0, bounds.width - begins), height: 0.5),
                                                               in: bounds))
    }
}

extension UICollectionViewListCell {
    @nonobjc fileprivate func setUpListCell() {
        addLayoutGuide(listCell.separatorGuide)
        listCell.separatorGuide._compatSetLayoutFrame(CGRect(x: 0, y: bounds.height - 0.5, width: bounds.width, height: 0.5))
        // Observed on Mac Catalyst 27.0: a new list cell has a background configuration.
        setBackground(defaultBackgroundConfiguration())
    }
}

/// The state of a list cell.
final class ListCellRecord {
    var indentationLevel = 0
    var indentationWidth: CGFloat = 10
    var indentsAccessories = true
    var objcAccessories: [__UICellAccessory] = []
    /// Whether the program chose the width of a level.
    var setsIndentationWidth = false
    /// The level the item has in an outline, as last taken.
    var outlineLevel = 0
    var accessoryViews: [ObjectIdentifier: ListAccessoryView] = [:]
    var divider: UIView?
    var reorderHandler: ListReorderHandler?
    let separatorGuide = UILayoutGuide()
}
