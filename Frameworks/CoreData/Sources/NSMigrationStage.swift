import Foundation

@objc @implementation
extension NSMigrationStage {
    @nonobjc final private var storedLabel: String?

    @objc(label)
    var label: String! {
        get { storedLabel ?? "" }
        set { storedLabel = newValue }
    }
}
