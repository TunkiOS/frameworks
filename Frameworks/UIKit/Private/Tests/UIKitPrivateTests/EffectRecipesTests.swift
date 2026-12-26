import Testing
@testable import UIKitPrivate

// The colors an even backdrop has under each blur style, and those of white
// content that is vibrant over it, as the system's effect views were rendered
// on Mac Catalyst 27.0.

private typealias RGB = [Double]

private func saturated(_ color: RGB, _ amount: Double) -> RGB {
    let gray = 0.2126 * color[0] + 0.7152 * color[1] + 0.0722 * color[2]
    return color.map { min(max(gray + ($0 - gray) * amount, 0), 1) }
}

private func laid(_ tone: EffectTone, over color: RGB) -> RGB {
    color.map { behind in
        let mixed = tone.mix == .darken ? min(tone.white, behind) : tone.mix == .lighten ? max(tone.white, behind) : tone.white
        return behind + (mixed - behind) * tone.alpha
    }
}

private func shown(_ color: RGB, _ recipe: BlurRecipe) -> RGB {
    var color = recipe.base.map { laid($0, over: color) } ?? color
    if let amount = recipe.saturation { color = saturated(color, amount) }
    return recipe.tones.reduce(color) { laid($1, over: $0) }
}

private func near(_ color: RGB, _ levels: [Int], _ tolerance: Double = 1.6) -> Bool {
    zip(color, levels).allSatisfy { abs($0 * 255 - Double($1)) <= tolerance }
}

@Test func blurStylesShowEvenBackdrops() {
    let red = [1.0, 0, 0], blue = [0.2, 0.5, 0.8], black = [0.0, 0, 0], white = [1.0, 1, 1]
    let levels: [(Int, [Int], [Int], Int, Int)] = [
        (0, [249, 198, 198], [198, 225, 249], 198, 249), (1, [255, 77, 77], [77, 172, 255], 77, 255),
        (2, [89, 20, 20], [20, 57, 89], 20, 89), (3, [89, 20, 20], [20, 57, 89], 20, 89),
        (11, [249, 81, 80], [103, 183, 249], 105, 249), (12, [249, 81, 80], [103, 183, 249], 105, 249),
        (13, [241, 148, 148], [148, 203, 241], 148, 241), (14, [237, 177, 177], [177, 216, 237], 177, 237),
        (15, [253, 202, 202], [213, 228, 243], 202, 253), (16, [169, 20, 20], [23, 96, 169], 20, 169),
        (17, [169, 20, 20], [23, 96, 169], 20, 169), (18, [126, 28, 28], [28, 80, 126], 28, 126),
        (19, [104, 32, 32], [32, 70, 104], 32, 104), (20, [99, 48, 48], [58, 74, 89], 48, 99),
    ]
    for (style, overRed, overBlue, overBlack, overWhite) in levels {
        for dark in [false, true] {
            let recipe = BlurRecipe(style: style, dark: dark)
            #expect(near(shown(red, recipe), overRed), "\(style) over red: \(shown(red, recipe).map { $0 * 255 })")
            #expect(near(shown(blue, recipe), overBlue), "\(style) over blue: \(shown(blue, recipe).map { $0 * 255 })")
            #expect(near(shown(black, recipe), [overBlack, overBlack, overBlack]), "\(style) over black")
            #expect(near(shown(white, recipe), [overWhite, overWhite, overWhite]), "\(style) over white")
        }
    }
}

@Test func someBlurStylesFollowTheInterface() {
    #expect(BlurRecipe(style: 4, dark: false) == BlurRecipe(style: 1, dark: false) && BlurRecipe(style: 4, dark: true) == BlurRecipe(style: 2, dark: false))
    #expect(BlurRecipe(style: 5, dark: false) == BlurRecipe(style: 0, dark: false) && BlurRecipe(style: 5, dark: true) == BlurRecipe(style: 2, dark: false))
    for style in 6...10 {
        #expect(BlurRecipe(style: style, dark: false) == BlurRecipe(style: style + 5, dark: true))
        #expect(BlurRecipe(style: style, dark: true) == BlurRecipe(style: style + 10, dark: false))
        #expect(BlurRecipe(style: style, dark: true).radius == 30)
    }
    #expect(BlurRecipe(style: 0, dark: false).radius == 20 && BlurRecipe(style: 1, dark: false).radius == 30)
}

@Test func vibrancyMatrices() {
    // Rendered over the blur: material, vibrancy style, and white content over red and over gray.
    let levels: [(Int, Int, [Int], Int)] = [
        (16, 1, [255, 120, 120], 177), (16, 4, [255, 82, 82], 174), (16, 6, [208, 44, 44], 121), (16, 7, [255, 45, 44], 140),
        (18, 1, [255, 121, 121], 172), (18, 4, [255, 105, 105], 165), (18, 6, [162, 54, 54], 103), (18, 7, [232, 65, 65], 127),
        (20, 1, [221, 145, 145], 172), (20, 4, [173, 134, 134], 151), (20, 6, [131, 75, 75], 102), (20, 7, [180, 93, 93], 127),
    ]
    for (blur, style, overRed, overGray) in levels {
        guard case .matrix(let m) = VibrancyRecipe(blurStyle: blur, style: style, dark: false) else { Issue.record("no matrix"); continue }
        for (color, expected) in [([1.0, 0, 0], overRed), ([0.5, 0.5, 0.5], [overGray, overGray, overGray])] {
            let c = shown(color, BlurRecipe(style: blur, dark: false))
            let made = (0..<3).map { min(max(m[$0 * 5] * c[0] + m[$0 * 5 + 1] * c[1] + m[$0 * 5 + 2] * c[2] + m[$0 * 5 + 4], 0), 1) }
            #expect(near(made, expected, 3), "\(blur) \(style): \(made.map { $0 * 255 })")
        }
    }
    guard case .matrix(let light) = VibrancyRecipe(blurStyle: 6, style: 1, dark: false) else { Issue.record("no matrix"); return }
    let read = [0.9363, -0.3219, -0.0619, 0, 0.0487]
    #expect(zip(light, read).allSatisfy { abs($0 - $1) < 0.002 })
    #expect(VibrancyRecipe(blurStyle: 6, style: 1, dark: true) == VibrancyRecipe(blurStyle: 16, style: 1, dark: false))
}

@Test func vibrancyThatIsNotAMatrix() {
    #expect(VibrancyRecipe(blurStyle: 1, style: 0, dark: true) == .light(0.6, EffectVeil(0, 0, 0, 0.04)))
    #expect(VibrancyRecipe(blurStyle: 4, style: 0, dark: false) == VibrancyRecipe(blurStyle: 1, style: 0, dark: false))
    #expect(VibrancyRecipe(blurStyle: 4, style: 0, dark: true) == VibrancyRecipe(blurStyle: 2, style: 0, dark: false))
    #expect(VibrancyRecipe(blurStyle: 3, style: 0, dark: false) == .plain && VibrancyRecipe(blurStyle: 8, style: 0, dark: false) == .plain)
    #expect(VibrancyRecipe.contentTint(blurStyle: 8, style: 0, dark: false) == EffectTone(0, 0.96))
    #expect(VibrancyRecipe.contentTint(blurStyle: 8, style: 0, dark: true) == EffectTone(1, 0.96))
    #expect(VibrancyRecipe.contentTint(blurStyle: 8, style: 1, dark: false) == EffectTone(1))
}
