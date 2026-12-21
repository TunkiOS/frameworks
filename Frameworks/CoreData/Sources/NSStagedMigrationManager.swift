import Foundation

@objc @implementation
extension NSStagedMigrationManager {
    @nonobjc final private var storedStages: [NSMigrationStage] = []
    @nonobjc final private weak var storedContainer: NSPersistentContainer?

    /// The stages the manager runs, in order.
    @objc(stages)
    var stages: [NSMigrationStage] { storedStages }

    /// The container whose stores are being migrated; set only while a migration runs.
    @objc(container)
    var container: NSPersistentContainer? { storedContainer }

    /// Creates a manager that runs the given stages in order.
    @objc(initWithMigrationStages:)
    init(__migrationStages stages: [NSMigrationStage]) {
        storedStages = stages
        super.init()
    }
}
