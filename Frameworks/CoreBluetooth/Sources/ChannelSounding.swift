import Foundation

@objc @implementation
extension CBChannelSoundingSessionConfiguration {
    fileprivate var sessionRole = CBChannelSoundingSessionConfiguration.Role.initiator

    var role: CBChannelSoundingSessionConfiguration.Role { sessionRole }

    @objc(initWithRole:)
    init(role: CBChannelSoundingSessionConfiguration.Role) {
        super.init()
        sessionRole = role
    }
}

@objc @implementation
extension CBChannelSoundingProcedureResults {
    fileprivate var measured: Double = 0

    var distance: Double { measured }
}
