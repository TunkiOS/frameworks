import Foundation
import SpriteKitPrivate

/// The actions that scene files keep by name.
enum SKActionLibrary {
    private static let lock = NSLock()
    /// The actions read so far, by name.
    nonisolated(unsafe) private static var known: [String: SKAction] = [:]
    nonisolated(unsafe) private static var hasReadBundle = false

    /// What a file of actions may hold.
    private static let classes: [AnyClass] = [
        NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSValue.self, NSData.self, NSURL.self, SKAction.self, SKTexture.self, SKWarpGeometryGrid.self,
    ]

    /// The actions of a file, whose root is a dictionary that lists them by name under `actions`.
    ///
    /// QUIRK: a dictionary without `actions` gives nothing, even when it holds the actions itself; and a name read
    /// from a file is found by its name alone from then on. Observed on macOS 27.0 with files archived for the
    /// purpose; pinned by the named action checks in Tests/ArchiveTests.swift.
    private static func read(_ url: URL) -> [String: SKAction] {
        guard let data = try? Data(contentsOf: url), let coder = try? NSKeyedUnarchiver(forReadingFrom: data) else { return [:] }
        coder.decodingFailurePolicy = .setErrorAndReturn
        defer { coder.finishDecoding() }
        let root = coder.decodeObject(of: classes, forKey: NSKeyedArchiveRootObjectKey) as? NSDictionary
        let actions = (root?["actions"] as? NSDictionary)?.compactMap { name, action in (name as? String).flatMap { name in (action as? SKAction).map { (name, $0) } } } ?? []
        return Dictionary(actions, uniquingKeysWith: { first, _ in first })
    }

    /// The action of a name in the file.
    static func action(named name: String, from url: URL) -> SKAction? {
        let actions = read(url)
        lock.lock()
        defer { lock.unlock() }
        known.merge(actions) { _, new in new }
        return actions[name].map(copy)
    }

    /// The action of a name read before, or in the app's files.
    static func action(named name: String) -> SKAction? {
        lock.lock()
        defer { lock.unlock() }
        if let action = known[name] { return copy(action) }
        guard !hasReadBundle else { return nil }
        hasReadBundle = true
        for url in SKContentResources.finder.resources(withExtension: "sks") { known.merge(read(url)) { old, _ in old } }
        return known[name].map(copy)
    }

    private static func copy(_ action: SKAction) -> SKAction { action.copy() as! SKAction }
}

extension SKAction {
    @objc(sk_libraryActionNamed:url:) static func libraryAction(named name: String, url: URL?) -> SKAction? {
        if let url { SKActionLibrary.action(named: name, from: url) } else { SKActionLibrary.action(named: name) }
    }
}
