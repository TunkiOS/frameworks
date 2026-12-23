// UIColor(hex:) against what the system's NewsFeed gave for the same inputs
// on macOS 27.0.1 (26A434), Mac Catalyst: each color's red, green, blue and
// alpha, times 255. Inputs it refused came back as UIColor(white: 0, alpha: 0),
// a two-component gray.
import UIKit
import NewsFeed

func components(_ color: UIColor) -> [Int] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    precondition(color.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
    return [red, green, blue, alpha].map { Int(($0 * 255).rounded()) }
}

func isRefused(_ color: UIColor) -> Bool {
    color.cgColor.numberOfComponents == 2 && components(color) == [0, 0, 0, 0]
}

let accepted: [(String, [Int])] = [
    ("fff", [255, 255, 255, 255]),
    ("#fff", [255, 255, 255, 255]),
    ("#fFf", [255, 255, 255, 255]),
    ("#f00", [255, 0, 0, 255]),
    ("#ff0", [255, 255, 0, 255]),
    ("#000", [0, 0, 0, 255]),
    ("#f008", [255, 0, 0, 136]),
    ("#1234", [17, 34, 51, 68]),
    ("#123456", [18, 52, 86, 255]),
    ("123456", [18, 52, 86, 255]),
    ("#00ff00", [0, 255, 0, 255]),
    ("#ABCDEF", [171, 205, 239, 255]),
    ("#abcdef", [171, 205, 239, 255]),
    ("#12345678", [18, 52, 86, 120]),
    ("#00000000", [0, 0, 0, 0]),
    ("#FFFFFFFF", [255, 255, 255, 255]),
    ("#80808080", [128, 128, 128, 128]),
    // Other counts of digits: the number's low 32 bits.
    ("#1", [0, 0, 0, 1]),
    ("#12", [0, 0, 0, 18]),
    ("#FF", [0, 0, 0, 255]),
    ("#12345", [0, 1, 35, 69]),
    ("#1234567", [1, 35, 69, 103]),
    ("#123456789", [35, 69, 103, 137]),
    ("#1234567890abcdef", [144, 171, 205, 239]),
    ("#000000000000000000000012345678", [18, 52, 86, 120]),
]
for (text, expected) in accepted {
    let color = UIColor(hex: text)
    precondition(!isRefused(color) || expected == [0, 0, 0, 0], "\(text) was refused")
    precondition(color.cgColor.numberOfComponents == 4, "\(text) is not an RGB color")
    precondition(components(color) == expected, "\(text): \(components(color)), not \(expected)")
}

let refused = [
    "", "#", "0x", "0X", "0xfff", "0Xfff", "0x12345678", "0xF0F", "0x1234567890",
    " #ff0000 ", "\n#ff0000", "#ff0000\n", "fff ", "# fff", "#f f f",
    "#ggg", "#gggggg", "##fff", "#0xfff", "0x#fff", "+fff", "-fff", "x123456",
    "＃fff", "ｆｆｆ", "#١٢٣", "#e\u{301}ff", "#\u{0}fff",
    // Past 64 bits.
    "#11223344556677889", "#ffffffffffffffffff",
]
for text in refused {
    precondition(isRefused(UIColor(hex: text)), "\(text.debugDescription) was accepted")
}

let numbers: [(Int, [Int])] = [
    (0, [0, 0, 0, 0]),
    (1, [0, 0, 0, 1]),
    (0xFF, [0, 0, 0, 255]),
    (0xFFF, [0, 0, 15, 255]),
    (0xFFFF, [0, 0, 255, 255]),
    (0x123456, [0, 18, 52, 86]),
    (0xFFFFFF, [0, 255, 255, 255]),
    (0x100_0000, [1, 0, 0, 0]),
    (0x1234_5678, [18, 52, 86, 120]),
    (0xFFFF_FFFF, [255, 255, 255, 255]),
    (0x1_0000_0000, [0, 0, 0, 0]),
    (-1, [255, 255, 255, 255]),
    (-0x123456, [255, 237, 203, 170]),
    (Int.max, [255, 255, 255, 255]),
    (Int.min, [0, 0, 0, 0]),
]
for (number, expected) in numbers {
    let color = UIColor(hex: number)
    precondition(color.cgColor.numberOfComponents == 4, "\(number) is not an RGB color")
    precondition(components(color) == expected, "\(number): \(components(color)), not \(expected)")
}
print("NewsFeed: all tests passed")
