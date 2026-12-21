import Foundation

@objc @implementation
extension NSLightweightMigrationStage {
    @nonobjc final private var storedChecksums: [String] = []

    /// The checksums of the model versions the stage migrates between.
    @objc(versionChecksums)
    var versionChecksums: [String] { storedChecksums }

    @objc(initWithVersionChecksums:)
    /// Makes a lightweight stage covering the model versions with the checksums.
    init(__versionChecksums versionChecksums: [String]) {
        storedChecksums = versionChecksums
        super.init()
    }
}
