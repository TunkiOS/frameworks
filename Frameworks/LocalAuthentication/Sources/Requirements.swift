import Foundation
import LocalAuthenticationPrivate

private func requirement(_ kind: RightRequirement) -> LAAuthenticationRequirement {
    let made = LAAuthenticationRequirement()
    made.setKind(kind)
    return made
}

@objc @implementation
extension LAAuthenticationRequirement {
    @nonobjc fileprivate final var kindRaw = 0

    @objc(defaultRequirement)
    class var `default`: LAAuthenticationRequirement { requirement(.standard) }
    @objc(biometryRequirement)
    class var biometry: LAAuthenticationRequirement { requirement(.biometry) }
    @objc(biometryCurrentSetRequirement)
    class var biometryCurrentSet: LAAuthenticationRequirement { requirement(.biometryCurrentSet) }

    @objc(biometryRequirementWithFallback:)
    class func biometry(fallback: LABiometryFallbackRequirement) -> Self {
        let made = (Self.self as NSObject.Type).init() as! Self
        made.kindRaw = (fallback.isPasscode ? RightRequirement.biometryWithPasscodeFallback : RightRequirement.biometryWithDefaultFallback).rawValue
        return made
    }

    @nonobjc final var kind: RightRequirement { RightRequirement(rawValue: kindRaw) ?? .standard }
    @nonobjc final func setKind(_ kind: RightRequirement) { kindRaw = kind.rawValue }
}

@objc @implementation
extension LABiometryFallbackRequirement {
    @nonobjc fileprivate final var passcode = false

    @objc(defaultRequirement)
    class var `default`: LABiometryFallbackRequirement { LABiometryFallbackRequirement() }
    @objc(devicePasscodeRequirement)
    class var devicePasscode: LABiometryFallbackRequirement {
        let made = LABiometryFallbackRequirement()
        made.passcode = true
        return made
    }

    @nonobjc final var isPasscode: Bool { passcode }
}
