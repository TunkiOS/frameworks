import Testing
@testable import AppKitPrivate

@Test func hueConversions() {
    #expect(rgb(hue: 0.0, saturation: 1, brightness: 1) == [1, 0, 0])
    #expect(rgb(hue: 0.5, saturation: 0, brightness: 0.3) == [0.3, 0.3, 0.3])
    let red = hsb(red: 1.0, green: 0, blue: 0)
    #expect(red.0 == 1)
    #expect(red.1 == 1)
    #expect(red.2 == 1)
}

@Test func extendedColorConversions() {
    #expect(rgb(hue: 1.0, saturation: 1, brightness: 1) == [1, 0, 0])
    #expect(rgb(hue: 1.2, saturation: 0, brightness: 0.4) == [0, 0, 0])
    let components = rgb(hue: 0.2, saturation: -1, brightness: 1)
    #expect(abs(components[0] - 1.2) < 1e-10)
    #expect(components[1] == 1 && components[2] == 2)
    #expect(rgb(hue: -0.1, saturation: 1, brightness: 1)[1] < 0)
    #expect(rgb(hue: Double.nan, saturation: 1, brightness: 1)[1].isNaN)
}

@Test func standardColorSpaceDescriptors() {
    #expect(StandardColorSpace.sRGB.model == 1)
    #expect(StandardColorSpace.sRGB.components == 3)
    #expect(StandardColorSpace.extendedSRGB.name == StandardColorSpace.sRGB.name)
    #expect(StandardColorSpace.genericCMYK.components == 4)
    #expect(StandardColorSpace.deviceGray.components == 1)
    #expect(StandardColorSpace.allCases.count == 12)
}
