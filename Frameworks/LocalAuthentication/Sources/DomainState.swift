import Foundation
import LocalAuthenticationPrivate

@objc @implementation
extension LADomainStateBiometry {
    @nonobjc fileprivate final var kind = LABiometryType.none
    @nonobjc fileprivate final var digest: Data?

    var biometryType: LABiometryType { kind }
    var stateHash: Data? { digest }

    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LADomainStateBiometry {
        let made = LocalAuthentication.make(LADomainStateBiometry.self)
        made.kind = LABiometryType(rawValue: snapshot.biometryType) ?? .none
        made.digest = snapshot.biometryStateHash.map { Data($0) }
        return made
    }
}

@objc @implementation
extension LADomainStateCompanion {
    @nonobjc fileprivate final var types = Set<NSNumber>()
    @nonobjc fileprivate final var digest: Data?

    @objc(availableCompanionTypes)
    var __availableCompanionTypes: Set<NSNumber> { types }
    var stateHash: Data? { digest }

    @objc(stateHashForCompanionType:)
    func stateHash(for companionType: LACompanionType) -> Data? {
        types.contains(NSNumber(value: companionType.rawValue)) ? digest : nil
    }

    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LADomainStateCompanion {
        let made = LocalAuthentication.make(LADomainStateCompanion.self)
        made.types = Set(snapshot.companionTypes.map { NSNumber(value: $0) })
        made.digest = snapshot.companionTypes.isEmpty ? nil : Data(snapshot.companionTypes.map { UInt8(truncatingIfNeeded: $0) })
        return made
    }
}

public extension LADomainStateCompanion {
    /// The companion kinds currently usable.
    var availableCompanionTypes: Set<LACompanionType> {
        Set(__availableCompanionTypes.compactMap { LACompanionType(rawValue: $0.intValue) })
    }
}

@objc @implementation
extension LADomainState {
    @nonobjc fileprivate final var biometryPart: LADomainStateBiometry?
    @nonobjc fileprivate final var companionPart: LADomainStateCompanion?
    @nonobjc fileprivate final var digest: Data?

    var biometry: LADomainStateBiometry { biometryPart! }
    var companion: LADomainStateCompanion { companionPart! }
    var stateHash: Data? { digest }

    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LADomainState {
        let made = LocalAuthentication.make(LADomainState.self)
        let biometry = LADomainStateBiometry.make(from: snapshot)
        let companion = LADomainStateCompanion.make(from: snapshot)
        made.biometryPart = biometry
        made.companionPart = companion
        let joined = (biometry.stateHash ?? Data()) + (companion.stateHash ?? Data())
        made.digest = joined.isEmpty ? nil : joined
        return made
    }
}
