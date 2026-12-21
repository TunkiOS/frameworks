import Foundation

/// The one token standing for the latest data, which contexts here always read.
private let currentToken = NSQueryGenerationToken(coder: NSCoder())!

@objc @implementation
extension NSQueryGenerationToken {
    /// The token that asks a context to read the latest data.
    @objc(currentQueryGenerationToken)
    class var current: NSQueryGenerationToken { currentToken }

    /// Tokens are encoded securely.
    @objc(supportsSecureCoding)
    class var supportsSecureCoding: Bool { true }

    /// Tokens cannot change, so a copy is the token itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    /// A token has nothing to encode.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
    }

    /// Reads a token, which stands for the latest data.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
    }
}
