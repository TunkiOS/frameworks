import Testing
import Foundation
@testable import UIKitPrivate

// A nib's root lists, connections and runtime attributes, as a compiled
// iOS nib lays them out, and where nibs and storyboards are found.

private func entry(_ className: String, _ values: [(String, NibArchive.Value)]) -> NibArchive.Object {
    NibArchive.Object(className: className, values: ArraySlice(values.map { (key: $0.0, value: $0.1) }))
}

private func string(_ text: String) -> NibArchive.Object {
    entry("NSString", [("NS.bytes", .data(Array(text.utf8)))])
}

private func list(_ indexes: [Int]) -> NibArchive.Object {
    entry("NSArray", indexes.map { (NibArchive.elementKey, .object($0)) })
}

/// A nib with File's Owner, one object, an outlet, an action, an outlet
/// collection and a runtime attribute.
nonisolated(unsafe) private let sample = NibArchive(objects: [
    entry("NSObject", [("UINibTopLevelObjectsKey", .object(1)), ("UINibObjectsKey", .object(1)),
                       ("UINibConnectionsKey", .object(5)), ("UINibVisibleWindowsKey", .object(15)),
                       ("UINibKeyValuePairsKey", .object(16))]),
    list([2, 4]),
    entry("UIProxyObject", [("UIProxiedObjectIdentifier", .object(3))]),
    string("IBFilesOwner"),
    entry("UIClassSwapper", [("UIClassName", .object(13)), ("UIOriginalClassName", .object(14))]),
    list([6, 8, 10]),
    entry("UIRuntimeOutletConnection", [("UILabel", .object(7)), ("UISource", .object(2)), ("UIDestination", .object(4))]),
    string("helper"),
    entry("UIRuntimeEventConnection", [("UILabel", .object(9)), ("UISource", .object(4)), ("UIDestination", .object(2)),
                                       ("UIEventMask", .integer(64))]),
    string("pressed:"),
    entry("UIRuntimeOutletCollectionConnection", [("UILabel", .object(11)), ("UISource", .object(2)), ("UIDestination", .object(12))]),
    string("helpers"),
    list([4]),
    string("Helper"),
    string("UICustomObject"),
    list([]),
    list([17]),
    entry("UINibKeyValuePair", [("UIObject", .object(4)), ("UIValue", .object(18)), ("UIKeyPath", .object(19))]),
    string("first"),
    string("name"),
])

@Test func nibRootFindsItsLists() throws {
    let root = try #require(NibRoot(sample))
    #expect(root.topLevelObjects == 1 && root.objects == 1 && root.connections == 5)
    #expect(root.visibleWindows == 15 && root.keyValuePairs == 16)
    #expect(NibRoot(NibArchive(objects: [entry("NSObject", [])])) == nil)
    #expect(NibRoot(NibArchive(objects: [])) == nil)
}

@Test func nibConnectionsReadTheirKinds() {
    #expect(NibConnection(sample, at: 6) == .outlet(source: 2, destination: 4, label: "helper"))
    #expect(NibConnection(sample, at: 8) == .event(source: 4, destination: 2, selector: "pressed:", events: 64))
    #expect(NibConnection(sample, at: 10) == .outletCollection(source: 2, destinations: 12, label: "helpers"))
    #expect(NibConnection(sample, at: 4) == nil)
    #expect(NibConnection(sample, at: 99) == nil)
}

@Test func nibKeyValuePairsReadTheirParts() throws {
    let pair = try #require(NibKeyValuePair(sample, at: 17))
    #expect(pair.object == 4 && pair.keyPath == "name" && sample.string(pair.value) == "first")
    #expect(NibKeyValuePair(sample, at: 6) == nil)
}

@Test func storyboardInfoNamesItsNibs() {
    let info = StoryboardInfo([
        "UIStoryboardDesignatedEntryPointIdentifier": "first",
        "UIViewControllerIdentifiersToNibNames": ["first": "first", "second": "UIViewController-x"],
    ])
    #expect(info.entryPoint == "first")
    #expect(info.nibName(for: "second") == "UIViewController-x")
    #expect(info.nibName(for: "nope") == nil)
    #expect(StoryboardInfo([:]).entryPoint == nil)
    #expect(StoryboardInfo(directory: "/nonexistent.storyboardc") == nil)
}

@Test func nibFilesLookForTheIPadVariantFirst() {
    let candidates = NibFiles.candidates(named: "Main", in: "/r")
    #expect(candidates.prefix(2) == ["/r/Main~ipad.nib", "/r/Main.nib"])
    #expect(candidates.contains("/r/Main.nib/runtime.nib"))
    #expect(NibFiles.candidates(named: "Main.nib", in: "/r")[1] == "/r/Main.nib")
    #expect(NibFiles.directories(resources: "/r").prefix(2) == ["/r", "/r/Base.lproj"])
    #expect(NibFiles.load(named: "Missing", in: "/nonexistent") == nil)
}

@Test func nibMessages() {
    #expect(NibMessages.missingNib(name: "Nope", bundle: "NSBundle </b> (loaded)")
            == "Could not load NIB in bundle: 'NSBundle </b> (loaded)' with name 'Nope'")
    #expect(NibMessages.missingStoryboard(name: "Nope", bundle: "NSBundle </b> (loaded)")
            == "Could not find a storyboard named 'Nope' in bundle NSBundle </b> (loaded)")
    #expect(NibMessages.missingController(storyboard: "<UIStoryboard: 0x1>", identifier: "zzz")
            == "Storyboard (<UIStoryboard: 0x1>) doesn't contain a view controller with identifier 'zzz'")
    #expect(NibMessages.missingSegue(receiver: "<C: 0x1>", identifier: "nope") == "Receiver (<C: 0x1>) has no segue with identifier 'nope'")
    #expect(NibMessages.unperformableSegue(identifier: nil)
            == "Could not perform segue with identifier '(null)'. A segue must either have a performHandler or it must override -perform.")
    #expect(NibMessages.unperformableSegue(identifier: "x").contains("identifier 'x'"))
    #expect(NibMessages.undecodedController == "Custom instantiated view controller must call -[super initWithCoder:]")
}
