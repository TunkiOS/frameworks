import Foundation

@objc @implementation
extension CLFloor {
    @nonobjc fileprivate final var number: Int

    var level: Int { number }

    public override init() {
        number = 0
        super.init()
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        number = coder.decodeInteger(forKey: Key.level)
        super.init()
    }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) { coder.encode(level, forKey: Key.level) }

    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any { CLFloor.numbered(level) }

    public class var supportsSecureCoding: Bool { true }
}

extension CLFloor {
    static func numbered(_ level: Int) -> CLFloor {
        let floor = CLFloor()
        floor.number = level
        return floor
    }
}

private enum Key {
    static let level = "kCLLocationCodingKeyFloor"
}
