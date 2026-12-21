import Foundation

// Targets of the initializing entry points defined in Constants.m for the two convenience
// initializers that take Swift arrays: they bridge the array and hand the allocated object to the
// Objective-C designated initializer.

@_silgen_name("CDLightweightStageInitialize")
private func lightweightStageInitialize(_ object: __owned NSLightweightMigrationStage, _ checksums: NSArray) -> NSLightweightMigrationStage

@_silgen_name("CDStagedManagerInitialize")
private func stagedManagerInitialize(_ object: __owned NSStagedMigrationManager, _ stages: NSArray) -> NSStagedMigrationManager

@_silgen_name("CDLightweightStageInitializing")
func lightweightStageInitializing(_ checksums: [String], _ object: __owned NSLightweightMigrationStage) -> NSLightweightMigrationStage {
    lightweightStageInitialize(object, checksums as NSArray)
}

@_silgen_name("CDStagedManagerInitializing")
func stagedManagerInitializing(_ stages: [NSMigrationStage], _ object: __owned NSStagedMigrationManager) -> NSStagedMigrationManager {
    stagedManagerInitialize(object, stages as NSArray)
}
