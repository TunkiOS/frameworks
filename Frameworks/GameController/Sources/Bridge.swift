import Foundation
import GameControllerPrivate

/// A controller's values, which the elements, the profile and the input states share.
private final class ModelBox: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var model: InputModel
    private var times: [Double]

    init(_ model: InputModel, times: [Double]? = nil) {
        self.model = model
        self.times = times ?? Array(repeating: 0, count: model.values.count)
    }

    func read<Result>(_ body: (InputModel, [Double]) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(model, times)
    }
    /// Changes the values, and then reports the changes without the lock, since a handler may ask for values.
    func change(time: Double? = nil, _ body: (inout InputModel) -> [InputModel.Change], _ report: Report) {
        lock.lock()
        let changes = body(&model)
        if let time { for change in changes { times[change.element] = time } }
        lock.unlock()
        for change in changes { report(change.element, change.x, change.y, ObjCBool(change.isPressed), ObjCBool(change.pressChanged)) }
    }
}

private final class ReadingBox: NSObject {
    let reading: GamepadReading
    init(_ reading: GamepadReading) { self.reading = reading }
}

typealias Report = @convention(block) (Int, Float, Float, ObjCBool, ObjCBool) -> Void

private func box(_ model: AnyObject?) -> ModelBox? { model as? ModelBox }
private func element(_ model: AnyObject?, _ index: Int) -> ElementDescription? {
    box(model)?.read { model, _ in model.layout.elements.indices.contains(index) ? model.layout.elements[index] : nil }
}
private func passed(_ object: Any?) -> Unmanaged<AnyObject>? { object.map { Unmanaged.passRetained($0 as AnyObject) } }

@_cdecl("GCModelCreate") func modelCreate(_ layout: Int) -> Unmanaged<AnyObject> {
    .passRetained(ModelBox(InputModel(ProfileLayout(.init(rawValue: layout) ?? .empty))))
}
@_cdecl("GCModelCopy") func modelCopy(_ model: AnyObject?) -> Unmanaged<AnyObject>? {
    passed(box(model)?.read { ModelBox($0, times: $1) })
}
@_cdecl("GCModelCount") func modelCount(_ model: AnyObject?) -> Int { box(model)?.read { model, _ in model.values.count } ?? 0 }
@_cdecl("GCModelKind") func modelKind(_ model: AnyObject?, _ index: Int) -> Int { element(model, index)?.kind.rawValue ?? 0 }
@_cdecl("GCModelParent") func modelParent(_ model: AnyObject?, _ index: Int) -> Int { element(model, index)?.parent ?? -1 }
@_cdecl("GCModelIsAnalog") func modelIsAnalog(_ model: AnyObject?, _ index: Int) -> ObjCBool { ObjCBool(element(model, index)?.isAnalog ?? false) }
@_cdecl("GCModelHasSystemGesture") func modelHasSystemGesture(_ model: AnyObject?, _ index: Int) -> ObjCBool {
    ObjCBool(element(model, index)?.hasSystemGesture ?? false)
}
@_cdecl("GCModelLabel") func modelLabel(_ model: AnyObject?, _ index: Int) -> Unmanaged<AnyObject>? { passed(element(model, index)?.label as NSString?) }
@_cdecl("GCModelSymbol") func modelSymbol(_ model: AnyObject?, _ index: Int) -> Unmanaged<AnyObject>? { passed(element(model, index)?.symbol as NSString?) }
@_cdecl("GCModelNames") func modelNames(_ model: AnyObject?, _ index: Int) -> Unmanaged<AnyObject>? {
    passed((element(model, index)?.aliases ?? []) as NSArray)
}
@_cdecl("GCModelValue") func modelValue(_ model: AnyObject?, _ index: Int) -> Float {
    box(model)?.read { model, _ in model.values.indices.contains(index) ? model.values[index] : 0 } ?? 0
}
@_cdecl("GCModelTime") func modelTime(_ model: AnyObject?, _ index: Int) -> Double {
    box(model)?.read { _, times in times.indices.contains(index) ? times[index] : 0 } ?? 0
}
@_cdecl("GCModelLastTime") func modelLastTime(_ model: AnyObject?) -> Double { box(model)?.read { _, times in times.max() } ?? 0 }
@_cdecl("GCModelSet") func modelSet(_ model: AnyObject?, _ index: Int, _ value: Float, _ report: Report) {
    guard element(model, index) != nil else { return }
    box(model)?.change({ $0.set(index, to: value) }, report)
}
@_cdecl("GCModelSetPad") func modelSetPad(_ model: AnyObject?, _ index: Int, _ x: Float, _ y: Float, _ report: Report) {
    guard element(model, index) != nil else { return }
    box(model)?.change({ $0.setPad(index, x: x, y: y) }, report)
}
@_cdecl("GCModelTake") func modelTake(_ model: AnyObject?, _ other: AnyObject?, _ report: Report) {
    guard let other = box(other)?.read({ model, _ in model }) else { return }
    box(model)?.change({ $0.copy(from: other) }, report)
}
@_cdecl("GCModelRead") func modelRead(_ model: AnyObject?, _ reading: AnyObject?, _ time: Double, _ report: Report) {
    guard let reading = (reading as? ReadingBox)?.reading else { return }
    box(model)?.change(time: time, { reading.apply(to: &$0) }, report)
}

@_cdecl("GCModelPut") func modelPut(_ model: AnyObject?, _ index: Int, _ x: Float, _ y: Float, _ time: Double, _ report: Report) {
    guard let kind = element(model, index)?.kind else { return }
    box(model)?.change(time: time, { kind == .pad ? $0.setPad(index, x: x, y: y) : $0.set(index, to: x) }, report)
}

private func format(_ number: Int) -> SnapshotFormat { [.extended, .standard, .micro][number] }

@_cdecl("GCModelArchive") func modelArchive(_ model: AnyObject?, _ number: Int) -> Unmanaged<AnyObject>? {
    passed(box(model)?.read { model, _ in format(number).data(of: model) as NSData })
}
@_cdecl("GCModelUnarchive") func modelUnarchive(_ model: AnyObject?, _ number: Int, _ data: NSData?) {
    guard let data else { return }
    box(model)?.change({ format(number).apply(data as Data, to: &$0); return [] }, { _, _, _, _, _ in })
}
@_cdecl("GCArchiveRead") func archiveRead(_ data: NSData?, _ structure: UnsafeMutableRawPointer?, _ size: Int, _ version: Int) -> ObjCBool {
    guard let data, let structure else { return false }
    let before = Data(bytes: structure, count: size)
    guard let result = SnapshotFormat.read(data as Data, into: before, requiring: version == 0 ? nil : UInt16(version)) else { return false }
    result.copyBytes(to: structure.assumingMemoryBound(to: UInt8.self), count: size)
    return true
}

typealias ConnectionReport = @convention(block) (UInt64, NSString, NSString, ObjCBool) -> Void
typealias ReadingReport = @convention(block) (UInt64, AnyObject) -> Void

@_cdecl("GCGamepadsStart") func gamepadsStart(_ connected: @escaping ConnectionReport, _ changed: @escaping ReadingReport) {
    MainActor.assumeIsolated {
        PlatformGamepads.shared.start(connected: { identifier, name, isConnected in
            connected(identifier, name as NSString, ProductCategory.named(name) as NSString, ObjCBool(isConnected))
        }, changed: { changed($0, ReadingBox($1)) })
    }
}
@_cdecl("GCGamepadsUpdate") func gamepadsUpdate() {
    guard Thread.isMainThread else { return }
    MainActor.assumeIsolated { PlatformGamepads.shared.update() }
}
