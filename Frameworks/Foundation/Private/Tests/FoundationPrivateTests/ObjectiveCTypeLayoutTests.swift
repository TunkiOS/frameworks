import Testing
@testable import FoundationPrivate

@Test func layouts() {
    let range = ObjectiveCTypeLayout(encoding: "{_NSRange=QQ}i")!
    #expect(range.size == 16)
    #expect(range.alignment == 8)
    #expect(range.consumedBytes == 13)
    #expect(ObjectiveCTypeLayout.size(of: "{CGRect={CGPoint=dd}{CGSize=dd}}") == 32)
    #expect(ObjectiveCTypeLayout.size(of: "{Pair=\"first\"c\"second\"q}") == 16)
    #expect(ObjectiveCTypeLayout.size(of: "[4s]") == 8)
    #expect(ObjectiveCTypeLayout.size(of: "(Union=cd)") == 8)
    #expect(ObjectiveCTypeLayout(encoding: "r^i")?.size == MemoryLayout<UnsafeRawPointer>.size)
    #expect(ObjectiveCTypeLayout(encoding: "[9999999999999999999999999i]") == nil)
    #expect(ObjectiveCTypeLayout(encoding: "{Missing=i") == nil)
}

@Test func boxedValueCopiesLayout() {
    let boxed = BoxedValue(UInt64(42), type: "Q")
    #expect(boxed?.value(as: UInt64.self) == 42)
    #expect(BoxedValue(bytes: [0], type: "Q") == nil)
    #expect(boxed?.value(as: UInt32.self) == nil)
}

@Test func annotatedBlockEncoding() {
    let encoding = "@?<v@?i>q"
    let layout = ObjectiveCTypeLayout(encoding: encoding)
    #expect(layout?.size == MemoryLayout<UnsafeRawPointer>.size)
    #expect(layout?.consumedBytes == encoding.utf8.count - 1)
    #expect(ObjectiveCTypeLayout(encoding: "@?<v@?") == nil)
}
