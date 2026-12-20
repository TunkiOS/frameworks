import Foundation
import LocalAuthenticationPrivate

@objc @implementation
extension LAEnvironment.Mechanism {
    @nonobjc fileprivate final var usable = false
    @nonobjc fileprivate final var name = ""
    @nonobjc fileprivate final var icon = ""

    var isUsable: Bool { usable }
    var localizedName: String { name }
    var iconSystemName: String { icon }

    @nonobjc final func describe(usable: Bool, name: String, icon: String) {
        self.usable = usable
        self.name = name
        self.icon = icon
    }
}

@objc @implementation
extension LAEnvironment.MechanismBiometry {
    @nonobjc fileprivate final var kind = LABiometryType.none
    @nonobjc fileprivate final var enrolled = false
    @nonobjc fileprivate final var lockedOut = false
    @nonobjc fileprivate final var digest = Data()

    var biometryType: LABiometryType { kind }
    var isEnrolled: Bool { enrolled }
    var isLockedOut: Bool { lockedOut }
    var stateHash: Data { digest }
    var builtInSensorInaccessible: Bool { false }

    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LAEnvironment.MechanismBiometry {
        let made = LocalAuthentication.make(LAEnvironment.MechanismBiometry.self)
        made.kind = LABiometryType(rawValue: snapshot.biometryType) ?? .none
        made.enrolled = snapshot.biometryEnrolled
        made.lockedOut = snapshot.biometryLockedOut
        made.digest = snapshot.biometryStateHash.map { Data($0) } ?? Data()
        made.describe(usable: snapshot.biometryEnrolled && !snapshot.biometryLockedOut, name: "Biometry", icon: "touchid")
        return made
    }
}

@objc @implementation
extension LAEnvironment.MechanismCompanion {
    @nonobjc fileprivate final var kindRaw = 1
    @nonobjc fileprivate final var digest: Data?

    var type: LACompanionType { LACompanionType(rawValue: kindRaw)! }
    var stateHash: Data? { digest }

    @nonobjc static func make(type: Int) -> LAEnvironment.MechanismCompanion {
        let made = LocalAuthentication.make(LAEnvironment.MechanismCompanion.self)
        made.kindRaw = type
        made.digest = Data([UInt8(truncatingIfNeeded: type)])
        made.describe(usable: true, name: "Companion", icon: "applewatch")
        return made
    }
}

@objc @implementation
extension LAEnvironment.MechanismUserPassword {
    @nonobjc fileprivate final var passcodeSet = false

    var isSet: Bool { passcodeSet }

    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LAEnvironment.MechanismUserPassword {
        let made = LocalAuthentication.make(LAEnvironment.MechanismUserPassword.self)
        made.passcodeSet = snapshot.passcodeIsSet
        made.describe(usable: snapshot.passcodeIsSet, name: "Passcode", icon: "lock")
        return made
    }
}

@objc @implementation
extension LAEnvironment.State {
    @nonobjc fileprivate final var biometryPart: LAEnvironment.MechanismBiometry?
    @nonobjc fileprivate final var passwordPart: LAEnvironment.MechanismUserPassword?
    @nonobjc fileprivate final var companionParts: [LAEnvironment.MechanismCompanion] = []

    var biometry: LAEnvironment.MechanismBiometry? { biometryPart }
    var userPassword: LAEnvironment.MechanismUserPassword? { passwordPart }
    var companions: [LAEnvironment.MechanismCompanion] { companionParts }
    var allMechanisms: [LAEnvironment.Mechanism] {
        var all: [LAEnvironment.Mechanism] = []
        if let biometryPart { all.append(biometryPart) }
        if let passwordPart { all.append(passwordPart) }
        return all + companionParts
    }

    @nonobjc final func fill(_ snapshot: EnvironmentSnapshot) {
        biometryPart = snapshot.biometryType == 0 ? nil : LAEnvironment.MechanismBiometry.make(from: snapshot)
        passwordPart = LAEnvironment.MechanismUserPassword.make(from: snapshot)
        companionParts = snapshot.companionTypes.map { LAEnvironment.MechanismCompanion.make(type: $0) }
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }
}

private let currentEnvironment: LAEnvironment = make(LAEnvironment.self)

@objc @implementation
extension LAEnvironment {
    @nonobjc fileprivate final var tokens: [ObjectIdentifier: Int] = [:]

    class var currentUser: LAEnvironment { currentEnvironment }
    var state: LAEnvironment.State { LAEnvironment.State.make(from: sharedEnvironment.snapshot) }

    @objc(addObserver:)
    func addObserver(_ observer: any LAEnvironment.Observer) {
        let id = ObjectIdentifier(observer)
        guard tokens[id] == nil else { return }
        tokens[id] = sharedEnvironment.addObserver { [weak self, weak observer] old in
            guard let self, let observer else { return }
            observer.environment?(self, stateDidChangeFromOldState: LAEnvironment.State.make(from: old))
        }
    }

    @objc(removeObserver:)
    func removeObserver(_ observer: any LAEnvironment.Observer) {
        if let token = tokens.removeValue(forKey: ObjectIdentifier(observer)) {
            sharedEnvironment.removeObserver(token)
        }
    }
}
