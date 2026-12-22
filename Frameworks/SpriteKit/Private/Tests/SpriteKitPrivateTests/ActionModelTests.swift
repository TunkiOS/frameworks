import SpriteCore
import SpriteGraph
import Testing
@testable import SpriteKitPrivate

// Timing mode codes follow the SDK's declaration order.
@Test func timingCodesFollowTheSDKOrder() {
    #expect(ActionTimingCode.allCases.map(\.rawValue) == [0, 1, 2, 3])
    #expect(ActionTimingCode(.easeInEaseOut) == .easeInEaseOut)
    #expect(ActionTimingCode(code: 2).engine == .easeOut)
    #expect(ActionTimingCode(code: 9) == .linear)
    #expect(ActionTimingCode(code: -1) == .linear)
    for code in ActionTimingCode.allCases { #expect(ActionTimingCode(code.engine) == code) }
}

// The timing curves start at 0 and end at 1; ease in starts slower than linear, ease out faster.
@Test func timingCurvesEase() {
    for code in ActionTimingCode.allCases {
        #expect(code.apply(0) == 0)
        #expect(code.apply(1) == 1)
    }
    #expect(ActionTimingCode.linear.apply(0.25) == 0.25)
    #expect(ActionTimingCode.easeIn.apply(0.25) < 0.25)
    #expect(ActionTimingCode.easeOut.apply(0.25) > 0.25)
    #expect(abs(ActionTimingCode.easeInEaseOut.apply(0.5) - 0.5) < 1e-12)
}

@Test func durationsConvertToSeconds() {
    #expect(ActionModel.seconds(.milliseconds(1500)) == 1.5)
    #expect(ActionModel.seconds(.zero) == 0)
    #expect(ActionModel.duration(2.5) == .milliseconds(2500))
    #expect(ActionModel.duration(-1) == .zero)
    #expect(ActionModel.duration(.infinity) == .zero)
    #expect(ActionModel.duration(.nan) == .zero)
}

// A model takes the engine action's own speed and timing mode.
@Test func modelReadsTheEngineAction() {
    let model = ActionModel(Action.move(by: Vector2(10, 0), duration: .seconds(2)).speed(4).timingMode(.easeIn))
    #expect(model.speed == 4)
    #expect(model.timing == .easeIn)
    #expect(model.builtDuration == 2)
    #expect(model.duration == 2)
    #expect(model.durationOverride == nil)
    #expect(model.engine.speed == 4)
    #expect(model.engine.timingMode == .easeIn)
}

// QUIRK pinned: the duration reads back whatever the speed, and as set even when negative.
@Test func actionDurationIgnoresSpeed() {
    var model = ActionModel(.move(by: Vector2(10, 0), duration: .seconds(2)))
    model.duration = 4
    model.speed = 2
    #expect(model.duration == 4)
    // Twice the length at twice the speed: the engine runs it at its own speed of 1.
    #expect(model.engine.speed == 1)
    model.duration = -3
    #expect(model.duration == -3)
}

@Test func setDurationsRetimeTheEngineAction() {
    var model = ActionModel(.move(by: Vector2(10, 0), duration: .seconds(2)))
    model.duration = 1
    #expect(model.engine.speed == 2)
    #expect(model.engine.duration == .seconds(1))
    // A duration of zero or less finishes at once.
    model.duration = 0
    #expect(model.engine.speed >= 1e6)
    // An action built without length cannot be stretched.
    var instant = ActionModel(.hide)
    instant.duration = 5
    #expect(instant.duration == 5)
    #expect(instant.engine.speed == 1)
}

// QUIRK pinned: a duration set on an action made of others reads back, but it runs as long as before.
@Test func compositeDurationsOnlyReadBack() {
    var model = ActionModel(.sequence([.wait(for: .seconds(1)), .wait(for: .seconds(3))]), retimable: false)
    #expect(model.duration == 4)
    model.duration = 8
    #expect(model.duration == 8)
    #expect(model.engine.duration == .seconds(4))
    #expect(!model.reversed().isRetimable)
}

@Test func repeatingForeverHasNoDuration() {
    let model = ActionModel(.repeatForever(.wait(for: .seconds(1))), retimable: false)
    #expect(model.builtDuration == 0)
    #expect(model.duration == 0)
}

@Test func negativeSpeedsDoNotRun() {
    var model = ActionModel(.wait(for: .seconds(1)))
    model.speed = -2
    #expect(model.engine.speed == 0)
}

// Reversing keeps a set duration on an action that takes time, as the engine reverses it.
@Test func reversedActionsKeepTheirDuration() {
    var model = ActionModel(.move(by: Vector2(10, 0), duration: .seconds(2)))
    model.duration = 1
    model.speed = 3
    model.timing = .easeOut
    let reversed = model.reversed()
    #expect(reversed.duration == 1)
    #expect(reversed.speed == 3)
    #expect(reversed.timing == .easeOut)
    // Fading by an amount reverses at once, so a set duration does not carry over.
    var fade = ActionModel(.fadeAlpha(by: 0.5, duration: .seconds(1)))
    fade.duration = 2
    #expect(fade.reversed().duration == 0)
}

// A retimed move covers its distance in the set time when the engine runs it.
@MainActor @Test func retimedActionsRunForTheSetDuration() {
    var model = ActionModel(.move(by: Vector2(20, 0), duration: .seconds(2)))
    model.duration = 1
    let scene = Scene(size: Vector2(10, 10))
    let node = Node()
    scene.addChild(node)
    node.run(model.engine)
    scene.advance(by: .milliseconds(500))
    #expect(abs(node.position.x - 10) < 0.01)
    scene.advance(by: .milliseconds(500))
    #expect(abs(node.position.x - 20) < 0.01)
    #expect(!node.hasActions)
}

@MainActor @Test func retimedSequencesRunAsBuilt() {
    var model = ActionModel(.sequence([.move(by: Vector2(10, 0), duration: .seconds(1)), .move(by: Vector2(10, 0), duration: .seconds(1))]),
                            retimable: false)
    model.duration = 1
    let scene = Scene(size: Vector2(10, 10))
    let node = Node()
    scene.addChild(node)
    node.run(model.engine)
    scene.advance(by: .seconds(1))
    #expect(abs(node.position.x - 10) < 0.01)
    #expect(node.hasActions)
}

// WAVE lengths come from the data chunk's size over the format's bytes a second.
@Test func waveLengthsAreReadFromTheHeader() {
    func word(_ value: Int) -> [UInt8] { (0..<4).map { UInt8((value >> (8 * $0)) & 0xFF) } }
    func half(_ value: Int) -> [UInt8] { [UInt8(value & 0xFF), UInt8(value >> 8)] }
    let format = Array("fmt ".utf8) + word(16) + half(1) + half(1) + word(8000) + word(16000) + half(2) + half(16)
    let data = Array("data".utf8) + word(8000) + [UInt8](repeating: 0, count: 8000)
    let odd = Array("LIST".utf8) + word(3) + [1, 2, 3, 0]
    let body = Array("WAVE".utf8) + format + odd + data
    let file = Array("RIFF".utf8) + word(body.count) + body
    #expect(SoundFileLength.seconds(ofWAVE: file) == 0.5)
    #expect(SoundFileLength.seconds(ofWAVE: Array(file.prefix(30))) == nil)
    #expect(SoundFileLength.seconds(ofWAVE: Array("RIFF....WAVX".utf8)) == nil)
    #expect(SoundFileLength.seconds(ofWAVE: []) == nil)
    // A data chunk before any format chunk has no rate.
    let noFormat = Array("RIFF".utf8) + word(12) + Array("WAVE".utf8) + Array("data".utf8) + word(0)
    #expect(SoundFileLength.seconds(ofWAVE: noFormat) == nil)
}
