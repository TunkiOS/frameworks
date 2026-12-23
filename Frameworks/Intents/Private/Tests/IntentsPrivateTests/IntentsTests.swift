import IntentsPrivate
import Testing

@Test func properties() {
    let item = DynamicProperty(name: "item", attributes: "T@\"NSString\",C,D,N")
    #expect(item?.getter == "item" && item?.setter == "setItem:" && item?.kind == .object)
    let hot = DynamicProperty(name: "hot", attributes: "TB,D,GisHot,SmakeHot:")
    #expect(hot?.getter == "isHot" && hot?.setter == "makeHot:" && hot?.kind == .boolean)
    #expect(DynamicProperty(name: "code", attributes: "Tq,R,D")?.setter == nil && DynamicProperty(name: "code", attributes: "Tq,R,D")?.kind == .integer)
    #expect(DynamicProperty(name: "x", attributes: "Td,D")?.kind == .double && DynamicProperty(name: "x", attributes: "Tf,D")?.kind == .float)
    #expect(DynamicProperty(name: "item", attributes: "T@\"NSString\",C,V_item") == nil)
    #expect(DynamicProperty(name: "rect", attributes: "T{CGRect={CGPoint=dd}{CGSize=dd}},D") == nil)
}

@Test func statuses() {
    func all(_ continuesInApp: Bool, _ last: Int) -> [Int] { (0..<10).map { HandlingStatus(code: $0, continuesInApp: continuesInApp, last: last).rawValue } }
    #expect(all(true, 6) == [0, 1, 5, 2, 3, 4, 5, 0, 0, 0])
    #expect(all(false, 11) == [0, 1, 2, 3, 4, 5, 4, 4, 4, 4])
    #expect(all(false, 7) == [0, 1, 2, 3, 4, 5, 4, 4, 0, 0])
    #expect(all(false, 6) == [0, 1, 2, 3, 4, 5, 4, 0, 0, 0])
    #expect(all(false, 5) == [0, 1, 2, 3, 4, 5, 0, 0, 0, 0])
    #expect(HandlingStatus(code: -1, continuesInApp: false, last: 5) == .unspecified)
}

@Test func names() {
    #expect(PersonName.shown("D", components: "Al Bo", handle: "x@y") == "D" && PersonName.shown("", components: "Al Bo", handle: "x@y") == "Al Bo")
    #expect(PersonName.shown(nil, components: "", handle: "x@y") == "x@y" && PersonName.shown(nil, components: nil, handle: nil) == "")
}

@Test func formats() {
    #expect(DeferredFormat.count("a %@ %d") == 1 && DeferredFormat.count("%2$@ %1$@") == 2 && DeferredFormat.count("100%% %") == 0)
    #expect(DeferredFormat.text("a %@ %d", ["b"]) == "a b %d" && DeferredFormat.text("%2$@ %1$@ %%", ["a", "b"]) == "b a %")
    #expect(DeferredFormat.text("%@ %@", ["a"]) == "a %@")
}
