import SwiftText

extension Ruby {
    /// Ruby of shaped texts, with Core Text's numbers for how it is lined up and what it goes over; others are as 0.
    public convenience init(alignment: UInt8, overhang: UInt8, texts: [Place: TextLine]) {
        self.init(alignment: Alignment(rawValue: Int(alignment)) ?? .automatic, overhang: Overhang(rawValue: Int(overhang)) ?? .both, texts: texts)
    }
}
