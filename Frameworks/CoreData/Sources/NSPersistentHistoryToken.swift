import Foundation

@objc @implementation
extension NSPersistentHistoryToken {
    @objc(supportsSecureCoding)
    class var supportsSecureCoding: Bool { fatalError("not implemented") }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        fatalError("not implemented")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        fatalError("not implemented")
    }
}
