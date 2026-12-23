import Foundation
import UIKit

// Colors, images and fonts are Sendable: the values they fill in on first use
// come out the same whichever thread asks first.

/// What the threads of one round answered, kept under a lock.
private final class Answers<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [Value] = []

    func add(_ value: Value) { lock.withLock { values.append(value) } }
    var all: [Value] { lock.withLock { values } }
}

/// The answers of many threads asking at once.
private func askedAtOnce<Value>(_ ask: @Sendable () -> Value) -> [Value] {
    let answers = Answers<Value>()
    DispatchQueue.concurrentPerform(iterations: 32) { _ in answers.add(ask()) }
    return answers.all
}

func runSendableValueTests() {
    for round in 0..<20 {
        let color = UIColor(red: 0.1, green: 0.2, blue: CGFloat(round) / 20, alpha: 1)
        let colors = askedAtOnce { color.cgColor }
        check(colors.count == 32 && colors.allSatisfy { $0 === colors[0] }, "every thread gets the one Core Graphics color")

        let font = UIFont(name: "Helvetica", size: 10 + CGFloat(round))!
        let ascenders = askedAtOnce { font.ascender }
        check(ascenders.allSatisfy { $0 == ascenders[0] && $0 > 0 }, "every thread reads the same metrics")

        let image = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }
        let assets = askedAtOnce { image.imageAsset.map(ObjectIdentifier.init) }
        check(assets[0] != nil && assets.allSatisfy { $0 == assets[0] }, "every thread gets the one asset of an image")
    }
    let symbols = askedAtOnce { UIImage(systemName: "star")?.cgImage.map(ObjectIdentifier.init) }
    check(symbols[0] != nil && symbols.allSatisfy { $0 == symbols[0] }, "every thread gets the one drawing of a symbol")
}
