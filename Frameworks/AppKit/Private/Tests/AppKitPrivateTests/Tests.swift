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

@Test func appearanceMatching() {
    let dark = AppearanceDescriptor(requestedName: AppearanceDescriptor.darkAqua)
    let vibrant = AppearanceDescriptor(requestedName: AppearanceDescriptor.vibrantDark)
    #expect(dark.bestMatch(in: [AppearanceDescriptor.aqua]) == nil)
    #expect(vibrant.allowsVibrancy)
    #expect(vibrant.bestMatch(in: [AppearanceDescriptor.aqua, AppearanceDescriptor.darkAqua]) == AppearanceDescriptor.darkAqua)
    #expect(vibrant.bestMatch(in: [AppearanceDescriptor.darkAqua, AppearanceDescriptor.vibrantDark]) == AppearanceDescriptor.vibrantDark)
    let highContrast = "NSAppearanceNameAccessibilityVibrantDark"
    #expect(AppearanceDescriptor(requestedName: highContrast).name == AppearanceDescriptor.vibrantDark)
    #expect(AppearanceDescriptor(name: highContrast).bestMatch(in: [AppearanceDescriptor.vibrantDark]) == nil)
    #expect(AppearanceDescriptor(requestedName: "NSAppearanceNameLightContent").name == AppearanceDescriptor.aqua)
}

@Test func systemColorAppearancePalette() throws {
    let light = try #require(SystemColorPalette.color(named: "labelColor", appearanceName: AppearanceDescriptor.aqua))
    let dark = try #require(SystemColorPalette.color(named: "labelColor", appearanceName: AppearanceDescriptor.darkAqua))
    let vibrant = try #require(SystemColorPalette.color(named: "labelColor", appearanceName: AppearanceDescriptor.vibrantDark))
    #expect(light.red == 0 && light.alpha == 216.0 / 255)
    #expect(dark.red == 1 && dark.alpha == light.alpha)
    #expect(vibrant.red == 1 && vibrant.alpha == 229.0 / 255)
    #expect(SystemColorPalette.color(named: "systemBlueColor", appearanceName: AppearanceDescriptor.aqua)?.green == 136.0 / 255)
    #expect(SystemColorPalette.color(named: "systemBlueColor", appearanceName: AppearanceDescriptor.darkAqua)?.green == 145.0 / 255)
    #expect(SystemColorPalette.color(named: "labelColor", appearanceName: "NSAppearanceNameAccessibilityDarkAqua") == dark)
    #expect(!SystemColorPalette.contains("missingColor"))
    #expect(SystemColorPalette.color(named: "missingColor", appearanceName: AppearanceDescriptor.aqua) == nil)
}

@Test func colorEffects() {
    let exposed = ColorEffects.exposedComponent(0.8, multiplier: 4)
    #expect(abs(exposed - 1.468437) < 0.000001)
    #expect(abs(ColorEffects.exposedComponent(exposed, multiplier: 0.25) - 0.8) < 0.000001)
    #expect(ColorEffects.exposedComponent(-0.8, multiplier: 4) == -exposed)
    #expect(ColorEffects.linearExposure(2) == 4)
    #expect(ColorEffects.blend([0.0, 1.0], [1.0, 0.0], fraction: 0.25) == [0.25, 0.75])
    let color = [0.2, 0.4, 0.8, 0.6]
    #expect(ColorEffects.systemEffect(3, color: color, appearanceName: AppearanceDescriptor.aqua) == [0.2, 0.4, 0.8, 0.21])
    #expect(ColorEffects.systemEffect(3, color: color, appearanceName: AppearanceDescriptor.darkAqua) == [0.2, 0.4, 0.8, 0.3])
    #expect(ColorEffects.tintName(6) == "graphiteControlTintColor")
}
