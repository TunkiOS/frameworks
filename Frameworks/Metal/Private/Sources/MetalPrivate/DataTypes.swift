/// The bytes of a function constant's value: a scalar, or a vector of up to four without anything between its elements. A type
/// that no constant has, such as a matrix, has none.
public func constantLength(dataType: Int) -> Int {
    /// Each scalar's number, which its vectors follow, and its size.
    let scalars = [(3, 4), (16, 2), (29, 4), (33, 4), (37, 2), (41, 2), (45, 1), (49, 1), (53, 1), (81, 8), (85, 8), (121, 2)]
    for (first, size) in scalars where (first..<first + 4).contains(dataType) { return size * (dataType - first + 1) }
    return 0
}

/// The GPU family whose devices have what a feature set stands for, by their numbers.
public func family(ofFeatureSet featureSet: Int) -> Int? {
    let apple = 1000, mac = 2000
    return switch featureSet {
    case 0, 2, 5, 8, 12: apple + 1
    case 1, 3, 6, 9, 13: apple + 2
    case 4, 7, 10, 14: apple + 3
    case 11, 15: apple + 4
    case 16: apple + 5
    case 10000, 10001, 10003, 10004: mac + 1
    case 10005: mac + 2
    case 30000, 30001, 30002, 30004: apple + 2
    case 30003, 30005: apple + 3
    default: nil
    }
}

/// Where each sample of a pixel is, from 0 to 1, in the patterns that graphics devices share. There are patterns for 1, 2, 4,
/// 8 and 16 samples.
public func standardSamplePositions(count: Int) -> [(x: Float, y: Float)]? {
    /// In sixteenths of a pixel.
    let positions: [(Int, Int)]? = switch count {
    case 1: [(8, 8)]
    case 2: [(12, 12), (4, 4)]
    case 4: [(6, 2), (14, 6), (2, 10), (10, 14)]
    case 8: [(9, 5), (7, 11), (13, 9), (5, 3), (3, 13), (1, 7), (11, 15), (15, 1)]
    case 16: [(9, 9), (7, 5), (5, 10), (12, 7), (3, 6), (10, 13), (13, 11), (11, 3), (6, 14), (8, 1), (4, 2), (2, 12), (0, 8), (15, 4), (14, 15), (1, 0)]
    default: nil
    }
    return positions?.map { (Float($0.0) / 16, Float($0.1) / 16) }
}
