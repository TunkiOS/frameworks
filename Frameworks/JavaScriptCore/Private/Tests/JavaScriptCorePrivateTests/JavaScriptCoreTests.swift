import JavaScriptCorePrivate
import Testing

@Test func names() {
    #expect(ExportNames.name(ofSelector: "doFoo:withBar:") == "doFooWithBar" && ExportNames.name(ofSelector: "bare") == "bare")
    #expect(ExportNames.name(ofSelector: "add::") == "add" && ExportNames.name(ofSelector: "a:éb:") == "aÉb")
    let renaming = ExportNames.renaming(inSelector: "longName:other:__JS_EXPORT_AS__short:")
    #expect(renaming?.selector == "longName:other:" && renaming?.name == "short")
    #expect(ExportNames.renaming(inSelector: "longName:other:") == nil && ExportNames.renaming(inSelector: "") == nil)
}

@Test func families() {
    #expect(ExportNames.isInitializer("init") && ExportNames.isInitializer("initWithX:") && ExportNames.isInitializer("_init:"))
    #expect(!ExportNames.isInitializer("initialize") && !ExportNames.isInitializer("reinit"))
    #expect(ExportNames.returnsOwned("newThing") && ExportNames.returnsOwned("copyWithZone:") && ExportNames.returnsOwned("mutableCopy"))
    #expect(!ExportNames.returnsOwned("newest") && !ExportNames.returnsOwned("copying") && !ExportNames.returnsOwned("thing"))
}

@Test func types() {
    #expect(NativeType(encoding: "@") == .object(class: nil) && NativeType(encoding: "@\"NSString\"") == .object(class: "NSString"))
    #expect(NativeType(encoding: "@\"<P>\"") == .object(class: nil) && NativeType(encoding: "@\"C<P>\"") == .object(class: "C"))
    #expect(NativeType(encoding: "@?") == nil && NativeType(encoding: "#") == nil && NativeType(encoding: "^v") == nil && NativeType(encoding: "") == nil)
    #expect(NativeType(encoding: "rB") == .boolean && NativeType(encoding: "S") == .integer(size: 2, isSigned: false) && NativeType(encoding: "Vv") == .void)
    #expect(NativeType(encoding: "{CGRect={CGPoint=dd}{CGSize=dd}}") == .rect && NativeType(encoding: "{_NSRange=QQ}") == .range)
    #expect(NativeType(encoding: "{CGAffineTransform=dddddd}") == nil)
}

@Test func methods() {
    #expect(NativeType.encodings(ofMethod: "v24@0:8i16") == ["v", "@", ":", "i"])
    #expect(NativeType.encodings(ofMethod: "@\"NSString\"32@0:8@\"JSValue\"16@?24") == ["@\"NSString\"", "@", ":", "@\"JSValue\"", "@?"])
    #expect(NativeType.encodings(ofMethod: "{CGRect={CGPoint=dd}{CGSize=dd}}48@0:8r^{x=\"a\"i}16[4i]24")
        == ["{CGRect={CGPoint=dd}{CGSize=dd}}", "@", ":", "r^{x=\"a\"i}", "[4i]"])
    #expect(NativeType.encodings(ofMethod: "") == [])
}

@Test func numbers() {
    let numbers: [Double] = [-1, 1e30, -5.7, 0x1p63, 0x1p64 + 4096, .nan, .infinity, 4_294_967_301, 0x1p31]
    #expect(numbers.map(NumberConversion.int32) == [-1, 0, -5, 0, 4096, 0, 0, 5, .min])
    #expect(numbers.prefix(4).map(NumberConversion.clampedInt64) == [-1, .max, -5, .max] && NumberConversion.clampedInt64(.nan) == 0)
    #expect(NumberConversion.clampedInt64(-.infinity) == .min && NumberConversion.clampedInt64(-0x1p63) == .min)
    #expect(numbers.prefix(4).map(NumberConversion.clampedUInt64) == [0, .max, 0, 1 << 63] && NumberConversion.clampedUInt64(.nan) == 0)
}

@Test func engines() {
    #expect(EngineLocation.candidates(environment: [:], framework: "/F.framework") == ["/F.framework/Libraries/libJavaScriptCoreEngine.dylib"])
    #expect(EngineLocation.candidates(environment: [EngineLocation.variable: "/e"], framework: "/F.framework") == ["/e"])
    #expect(EngineLocation.candidates(environment: [EngineLocation.variable: ""], framework: nil) == [])
}
