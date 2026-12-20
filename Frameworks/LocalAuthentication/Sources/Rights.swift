import Foundation
import LocalAuthenticationPrivate

@objc @implementation
extension LARight {
    @nonobjc fileprivate final var model = RightModel()

    public override init() { super.init() }

    @objc(initWithRequirement:)
    public init(requirement: LAAuthenticationRequirement) {
        super.init()
        model = RightModel(requirement: requirement.kind)
    }

    var state: LARight.State { LARight.State(rawValue: model.phase.rawValue) ?? .unknown }
    var tag: Int {
        get { model.tag }
        set { model.tag = newValue }
    }

    @objc(authorizeWithLocalizedReason:completion:)
    func authorize(localizedReason: String, completion handler: @escaping (Error?) -> Void) {
        model.authorize { handler($0?.nsError) }
    }
    @objc(checkCanAuthorizeWithCompletion:)
    func checkCanAuthorize(completion handler: @escaping (Error?) -> Void) {
        model.checkCanAuthorize { handler($0?.nsError) }
    }
    @objc(deauthorizeWithCompletion:)
    func deauthorize(completion handler: @escaping () -> Void) {
        model.deauthorize { handler() }
    }

    @nonobjc final var rightModel: RightModel {
        get { model }
        set { model = newValue }
    }
}

@objc @implementation
extension LAPersistedRight {
    @nonobjc fileprivate final var saved: PersistedRightModel?
    @nonobjc fileprivate final var keyObject: LAPrivateKey?
    @nonobjc fileprivate final var secretObject: LASecret?

    @nonobjc final var identifierValue: String { saved?.identifier ?? "" }
    var key: LAPrivateKey { keyObject! }
    var secret: LASecret { secretObject! }

    @nonobjc static func make(from saved: PersistedRightModel) -> LAPersistedRight {
        let made = LocalAuthentication.make(LAPersistedRight.self)
        made.saved = saved
        made.rightModel = saved.right
        made.keyObject = LAPrivateKey.make(for: saved)
        made.secretObject = LASecret.make(for: saved)
        return made
    }
}

@objc @implementation
extension LASecret {
    @nonobjc fileprivate final var saved: PersistedRightModel?

    @objc(loadDataWithCompletion:)
    func loadData(completion handler: @escaping (Data?, Error?) -> Void) {
        guard let saved else { handler(nil, AuthenticationFailure.authenticationFailed.error.nsError); return }
        saved.loadSecret { handler($0.map { Data($0) }, $1?.nsError) }
    }

    @nonobjc static func make(for saved: PersistedRightModel) -> LASecret {
        let made = LocalAuthentication.make(LASecret.self)
        made.saved = saved
        return made
    }
}
