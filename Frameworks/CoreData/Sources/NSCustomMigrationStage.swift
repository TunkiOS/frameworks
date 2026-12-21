import Foundation

@objc @implementation
extension NSCustomMigrationStage {
    @nonobjc final private var storedCurrent: NSManagedObjectModelReference?
    @nonobjc final private var storedNext: NSManagedObjectModelReference?
    @nonobjc final private var storedWill: ((NSStagedMigrationManager, NSCustomMigrationStage, NSErrorPointer) -> Bool)?
    @nonobjc final private var storedDid: ((NSStagedMigrationManager, NSCustomMigrationStage, NSErrorPointer) -> Bool)?

    /// The model the stage migrates from.
    @objc(currentModel)
    var currentModel: NSManagedObjectModelReference { storedCurrent! }

    /// The model the stage migrates to.
    @objc(nextModel)
    var nextModel: NSManagedObjectModelReference { storedNext! }

    /// The block run before the stage migrates.
    @objc(willMigrateHandler)
    var __willMigrateHandler: ((NSStagedMigrationManager, NSCustomMigrationStage, NSErrorPointer) -> Bool)? {
        get { storedWill }
        set { storedWill = newValue }
    }

    /// The block run after the stage migrates.
    @objc(didMigrateHandler)
    var __didMigrateHandler: ((NSStagedMigrationManager, NSCustomMigrationStage, NSErrorPointer) -> Bool)? {
        get { storedDid }
        set { storedDid = newValue }
    }

    /// Makes a custom stage migrating between the two models.
    @objc(initWithCurrentModelReference:nextModelReference:)
    init(__currentModelReference currentModel: NSManagedObjectModelReference, nextModelReference nextModel: NSManagedObjectModelReference) {
        storedCurrent = currentModel
        storedNext = nextModel
        super.init()
    }
}
