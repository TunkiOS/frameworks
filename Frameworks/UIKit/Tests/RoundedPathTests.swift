import UIKit

// The elements of rectangles with round corners. Every value was recorded with UIKit on Mac Catalyst 27.0.

private func elements(_ path: UIBezierPath) -> String {
    var found: [String] = []
    path.cgPath.applyWithBlock { element in
        let kind = Int(element.pointee.type.rawValue), points = element.pointee.points
        func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 1000).rounded() / 1000 + 0) }
        found.append(["M", "L", "Q", "C", "Z"][kind] + (0..<[1, 1, 2, 3, 0][kind]).map { " \(number(points[$0].x)),\(number(points[$0].y))" }.joined())
    }
    return found.joined(separator: " ")
}
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

func runRoundedPathTests() {
    let rect = CGRect(x: 10, y: 20, width: 100, height: 200)
    expect("a rectangle with round corners", elements(UIBezierPath(roundedRect: rect, cornerRadius: 10)), "M 25.287,20 L 94.713,20 C 99.115,20 101.316,20 103.685,20.749 L 103.685,20.749 C 106.272,21.691 108.309,23.728 109.251,26.315 C 110,28.684 110,30.885 110,35.287 L 110,204.713 C 110,209.115 110,211.316 109.251,213.685 L 109.251,213.685 C 108.309,216.272 106.272,218.309 103.685,219.251 C 101.316,220 99.115,220 94.713,220 L 25.287,220 C 20.885,220 18.684,220 16.315,219.251 L 16.315,219.251 C 13.728,218.309 11.691,216.272 10.749,213.685 C 10,211.316 10,209.115 10,204.713 L 10,35.287 C 10,30.885 10,28.684 10.749,26.315 L 10.749,26.315 C 11.691,23.728 13.728,21.691 16.315,20.749 C 18.684,20 20.885,20 25.287,20 L 25.287,20")
    expect("one with the largest corners that have room", elements(UIBezierPath(roundedRect: rect, cornerRadius: 32)), "M 58.917,20 L 61.083,20 C 75.168,20 82.211,20 89.792,22.397 L 89.792,22.397 C 98.07,25.41 104.59,31.93 107.603,40.208 C 110,47.789 110,54.832 110,68.917 L 110,171.083 C 110,185.168 110,192.211 107.603,199.792 L 107.603,199.792 C 104.59,208.07 98.07,214.59 89.792,217.603 C 82.211,220 75.168,220 61.083,220 L 58.917,220 C 44.832,220 37.789,220 30.208,217.603 L 30.208,217.603 C 21.93,214.59 15.41,208.07 12.397,199.792 C 10,192.211 10,185.168 10,171.083 L 10,68.917 C 10,54.832 10,47.789 12.397,40.208 L 12.397,40.208 C 15.41,31.93 21.93,25.41 30.208,22.397 C 37.789,20 44.832,20 58.917,20 L 58.917,20")
    expect("one with two corners", elements(UIBezierPath(roundedRect: rect, byRoundingCorners: [.topLeft, .bottomRight], cornerRadii: CGSize(width: 10, height: 3))), "M 25.287,20 L 110,20 L 110,204.713 C 110,209.115 110,211.316 109.251,213.685 L 109.251,213.685 C 108.309,216.272 106.272,218.309 103.685,219.251 C 101.316,220 99.115,220 94.713,220 L 10,220 L 10,35.287 C 10,30.885 10,28.684 10.749,26.315 L 10.749,26.315 C 11.691,23.728 13.728,21.691 16.315,20.749 C 18.684,20 20.885,20 25.287,20 L 25.287,20")
    expect("one with another", elements(UIBezierPath(roundedRect: rect, byRoundingCorners: .bottomLeft, cornerRadii: CGSize(width: 3, height: 10))), "M 10,20 L 110,20 L 110,220 L 14.586,220 C 13.265,220 12.605,220 11.894,219.775 L 11.894,219.775 C 11.118,219.493 10.507,218.882 10.225,218.106 C 10,217.395 10,216.735 10,215.414 L 10,20 L 10,20")
    // A side has to have room only for the corners that are round on it.
    for (name, size, corners, radius, wanted) in [
        ("the top corners of a row", CGSize(width: 300, height: 44), [.topLeft, .topRight], 16, "M 24.459,0 L 275.541,0 C 282.584,0 286.105,0 289.896,1.199 L 289.896,1.199 C 294.035,2.705 297.295,5.965 298.801,10.104 C 300,13.895 300,17.416 300,24.459 L 300,44 L 0,44 L 0,24.459 C 0,17.416 0,13.895 1.199,10.104 L 1.199,10.104 C 2.705,5.965 5.965,2.705 10.104,1.199 C 13.895,0 17.416,0 24.459,0 L 24.459,0"),
        ("one corner", CGSize(width: 100, height: 80), .topLeft, 30, "M 45.86,0 L 100,0 L 100,80 L 0,80 L 0,45.86 C 0,32.655 0,26.052 2.247,18.945 L 2.247,18.945 C 5.072,11.185 11.185,5.072 18.945,2.247 C 26.052,0 32.655,0 45.86,0 L 45.86,0"),
        ("opposite corners", CGSize(width: 300, height: 44), [.topLeft, .bottomRight], 28, "M 42.803,0 L 300,0 L 300,1.197 C 300,13.522 300,19.685 297.902,26.318 L 297.902,26.318 C 295.266,33.561 289.561,39.266 282.318,41.902 C 275.685,44 269.522,44 257.197,44 L 0,44 L 0,42.803 C 0,30.478 0,24.315 2.098,17.682 L 2.098,17.682 C 4.734,10.439 10.439,4.734 17.682,2.098 C 24.315,0 30.478,0 42.803,0 L 42.803,0"),
        ("the left corners of a column", CGSize(width: 60, height: 300), [.topLeft, .bottomLeft], 30, "M 45.86,0 L 60,0 L 60,300 L 45.86,300 C 32.655,300 26.052,300 18.945,297.753 L 18.945,297.753 C 11.185,294.928 5.072,288.815 2.247,281.055 C 0,273.948 0,267.345 0,254.14 L 0,45.86 C 0,32.655 0,26.052 2.247,18.945 L 2.247,18.945 C 5.072,11.185 11.185,5.072 18.945,2.247 C 26.052,0 32.655,0 45.86,0 L 45.86,0"),
    ] as [(String, CGSize, UIRectCorner, CGFloat, String)] {
        expect(name, elements(UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))), wanted)
    }
    let path = UIBezierPath(roundedRect: rect, cornerRadius: 10)
    expect("where it ends and what it covers", "\(path.currentPoint) \(path.bounds)", "(25.28665, 20.0) (10.0, 20.0, 100.0, 200.0)")
}
