import Foundation
import Symbols

// What the system's Symbols showed on macOS 27.0: its values keep their
// state only in archives, so the tests read the archives' keys.

var failures = 0
func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    if !isTrue { failures += 1; print("FAIL line \(line): \(what)") }
}

/// The keyed values of an object's archive, other than its class.
func archived(_ object: NSObject) -> [String: Any] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true),
          let list = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = list["$objects"] as? [Any] else { return [:] }
    var values: [String: Any] = [:]
    for case let entry as [String: Any] in objects where entry["$classname"] == nil {
        for (key, value) in entry where key != "$class" {
            // A reference to another object: put that object in its place.
            let text = String(describing: value)
            if text.contains("CFKeyedArchiverUID"), let number = text.split(separator: "=").last?.filter(\.isNumber), let uid = Int(number) {
                values[key] = uid == 0 ? NSNull() : objects[uid]
            } else {
                values[key] = value
            }
        }
    }
    return values
}

func int(_ values: [String: Any], _ key: String) -> Int? { (values[key] as? NSNumber)?.intValue }
func double(_ values: [String: Any], _ key: String) -> Double? { (values[key] as? NSNumber)?.doubleValue }

/// The repeat state of options or a behavior: kind, count, delay, continuous.
func repeating(_ object: NSObject) -> (Int?, Int?, Double?, Int?) {
    let values = archived(object)
    return (int(values, "_repeatBehavior"), int(values, "_repeatCount"), double(values, "_repeatDelay"), int(values, "_prefersContinuous"))
}

func same(_ a: (Int?, Int?, Double?, Int?), _ b: (Int?, Int?, Double?, Int?)) -> Bool {
    a.0 == b.0 && a.1 == b.1 && a.2 == b.2 && a.3 == b.3
}

let plain = __NSSymbolEffectOptions()
check(same(repeating(plain), (0, 1, nil, 0)) && double(archived(plain), "_speed") == 1, "options start with the effect's own repeating at speed 1")
let fast = __NSSymbolEffectOptions().withSpeed(2).withNonRepeating()
check(same(repeating(fast), (2, 1, nil, 0)) && double(archived(fast), "_speed") == 2, "a speed stays when the repeating changes")
check(same(repeating(__NSSymbolEffectOptions().withRepeating()), (1, 1, nil, 0)), "repeating is periodic")
check(same(repeating(__NSSymbolEffectOptions().withRepeatCount(4)), (2, 4, nil, 0)), "a count is counted")
check(double(archived(__NSSymbolEffectOptions().withRepeatCount(4).withSpeed(3)), "_speed") == 3, "and takes a speed")

let counted = __NSSymbolEffectOptionsRepeatBehavior(periodicWithCount: 3, delay: 0.5)
check(same(repeating(counted), (2, 3, 0.5, 0)), "a periodic behavior with a count and a delay")
check(same(repeating(__NSSymbolEffectOptionsRepeatBehavior(periodicWithDelay: 1)), (1, 1, 1, 0)), "with a delay only")
check(same(repeating(__NSSymbolEffectOptionsRepeatBehavior.behaviorPeriodic()), (1, 1, nil, 0)), "plain periodic")
check(same(repeating(__NSSymbolEffectOptionsRepeatBehavior.behaviorContinuous()), (1, 1, nil, 1)), "continuous")
check(archived(counted)["_speed"] == nil, "a behavior has no speed")
check(same(repeating(__NSSymbolEffectOptions().withRepeatBehavior(counted)), (2, 3, 0.5, 0)), "options take a behavior")
check(same(repeating(__NSSymbolEffectOptions().withRepeatBehavior(.behaviorContinuous())), (1, 1, nil, 1)), "and a continuous one")

var types: [(NSObject, Int)] = [
    (__NSSymbolVariableColorEffect(), 1), (__NSSymbolPulseEffect(), 2), (__NSSymbolBounceEffect.bounceUp(), 3),
    (__NSSymbolScaleEffect.scaleDown(), 4), (__NSSymbolAppearEffect.appearUp(), 5), (__NSSymbolDisappearEffect.disappearDown(), 6),
    (__NSSymbolReplaceContentTransition.replaceDownUp(), 7), (__NSSymbolAutomaticContentTransition(), 8),
    (__NSSymbolWiggleEffect.wiggleCustomAngleEffect(45), 9), (__NSSymbolRotateEffect.rotateClockwise(), 10),
    (__NSSymbolReplaceContentTransition.magicTransition(withFallback: .replaceUpUp()), 11),
    (__NSSymbolBreatheEffect.breathePulse(), 12),
]
if #available(macOS 26.0, *) {
    types += [(__NSSymbolDrawOnEffect().withIndividually(), 13), (__NSSymbolDrawOffEffect().withReversed(), 14)]
}
for (value, type) in types {
    let values = archived(value)
    check(int(values, "_effectType") == type && values.count == 1, "\(Swift.type(of: value)) is archived as type \(type) alone")
}
check(type(of: __NSSymbolReplaceContentTransition.magicTransition(withFallback: __NSSymbolReplaceContentTransition())) == __NSSymbolMagicReplaceContentTransition.self, "a magic transition")

let bounce = __NSSymbolBounceEffect()
check(bounce !== __NSSymbolBounceEffect() && !bounce.isEqual(__NSSymbolBounceEffect()), "effects are equal only to themselves")
check((bounce.copy() as AnyObject) !== bounce, "a copy is a new effect")
check(bounce.withByLayer() !== bounce, "a variant is a new effect")
if let data = try? NSKeyedArchiver.archivedData(withRootObject: bounce, requiringSecureCoding: true) {
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: __NSSymbolEffect.self, from: data)
    check(back is __NSSymbolBounceEffect, "an effect comes back from an archive as its class")
}
if let data = try? NSKeyedArchiver.archivedData(withRootObject: fast, requiringSecureCoding: true),
   let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: __NSSymbolEffectOptions.self, from: data) {
    check(same(repeating(back), (2, 1, nil, 0)) && double(archived(back), "_speed") == 2, "options come back from an archive")
} else {
    check(false, "options can be archived")
}

if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
