/// Histograms: counting, equalizing, matching a wanted histogram and stretching contrast, and looking 8-bit values
/// up in tables.
///
/// An 8-bit histogram has 256 bins. A histogram of floats has as many bins as it is asked for, spread from a least
/// to a greatest value: a value v is in bin entries * (v - least) / (greatest - least), kept within the bins.
public enum Histogram {
    static func sameSize(_ src: Plane?, _ dest: Plane?) -> (Plane, Plane, Int) {
        guard let src, let dest, src.data != nil, dest.data != nil else { return (.empty, .empty, Failure.nullPointerArgument) }
        if src.width != dest.width || src.height != dest.height { return (src, dest, Failure.bufferSizeMismatch) }
        return (src, dest, Failure.none)
    }

    static func floatCheck(_ src: Plane?, _ dest: Plane?, _ entries: Int, _ least: Float, _ greatest: Float) -> (Plane, Plane, Int) {
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return (src, dest, failure) }
        if entries == 0 || !(greatest > least) { return (src, dest, Failure.invalidParameter) }
        return (src, dest, Failure.none)
    }

    @inline(__always) static func bin(_ value: Float, _ entries: Int, _ least: Float, _ greatest: Float) -> Int {
        let f = Float(entries) * (value - least) / (greatest - least)
        if !(f >= 0) { return 0 }  // a NaN too
        return f >= Float(entries - 1) ? entries - 1 : Int(f)
    }

    /// Counts one channel of 8-bit pixels.
    static func count8(_ src: Plane, channels: Int, channel: Int, into histogram: UnsafeMutablePointer<UInt>) {
        histogram.update(repeating: 0, count: 256)
        for y in 0..<src.height {
            let s = src.row(y, as: UInt8.self)
            for x in 0..<src.width { histogram[Int(s[x * channels + channel])] += 1 }
        }
    }

    static func countF(_ src: Plane, channels: Int, channel: Int, into histogram: UnsafeMutablePointer<UInt>, entries: Int, least: Float,
                       greatest: Float) {
        histogram.update(repeating: 0, count: entries)
        for y in 0..<src.height {
            let s = src.row(y, as: Float.self)
            for x in 0..<src.width { histogram[bin(s[x * channels + channel], entries, least, greatest)] += 1 }
        }
    }

    /// Passes one channel through a table of 256, or copies it when there is none.
    static func apply8(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, table: UnsafePointer<UInt8>?) {
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let value = s[x * channels + channel]
                d[x * channels + channel] = table.map { $0[Int(value)] } ?? value
            }
        }
    }

    /// Passes one channel through a table with a result for each bin, or copies it when there is none.
    static func applyF(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, table: [Float]?, least: Float = 0, greatest: Float = 0) {
        for y in 0..<dest.height {
            let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
            for x in 0..<dest.width {
                let value = s[x * channels + channel]
                d[x * channels + channel] = table.map { $0[bin(value, $0.count, least, greatest)] } ?? value
            }
        }
    }

    // MARK: Counting

    /// Counts a plane of bytes into 256 bins.
    public static func calculate8(_ src: Plane?, into histogram: UnsafeMutablePointer<UInt>?) -> Int {
        guard let src, src.data != nil, let histogram else { return Failure.nullPointerArgument }
        count8(src, channels: 1, channel: 0, into: histogram)
        return Failure.none
    }

    /// Counts each of four 8-bit channels, alpha too whatever the flags say.
    public static func calculate8(_ src: Plane?, into histograms: UnsafePointer<UnsafeMutablePointer<UInt>?>?) -> Int {
        guard let src, src.data != nil, let histograms else { return Failure.nullPointerArgument }
        for c in 0..<4 {
            guard let histogram = histograms[c] else { return Failure.nullPointerArgument }
            count8(src, channels: 4, channel: c, into: histogram)
        }
        return Failure.none
    }

    /// Counts a plane of floats.
    public static func calculateF(_ src: Plane?, into histogram: UnsafeMutablePointer<UInt>?, entries: Int, least: Float,
                                  greatest: Float) -> Int {
        guard let src, src.data != nil, let histogram else { return Failure.nullPointerArgument }
        if entries == 0 || !(greatest > least) { return Failure.invalidParameter }
        countF(src, channels: 1, channel: 0, into: histogram, entries: entries, least: least, greatest: greatest)
        return Failure.none
    }

    /// Counts each of four float channels, or all but alpha.
    public static func calculateF(_ src: Plane?, into histograms: UnsafePointer<UnsafeMutablePointer<UInt>?>?, entries: Int, least: Float,
                                  greatest: Float, flags: UInt32) -> Int {
        guard let src, src.data != nil, let histograms else { return Failure.nullPointerArgument }
        if entries == 0 || !(greatest > least) { return Failure.invalidParameter }
        for c in (flags & Flag.leaveAlphaUnchanged != 0 ? 1 : 0)..<4 {
            guard let histogram = histograms[c] else { return Failure.nullPointerArgument }
            countF(src, channels: 4, channel: c, into: histogram, entries: entries, least: least, greatest: greatest)
        }
        return Failure.none
    }

    // MARK: Equalizing

    /// Each level of a channel goes to the share of the pixels at or below it, over the whole range and rounded.
    static func equalize8(_ src: Plane, _ dest: Plane, channels: Int, channel: Int) {
        var histogram = [UInt](repeating: 0, count: 256), table = [UInt8](repeating: 0, count: 256)
        count8(src, channels: channels, channel: channel, into: &histogram)
        let total = UInt(src.width * src.height)
        var sum: UInt = 0
        for v in 0..<256 {
            sum += histogram[v]
            table[v] = total != 0 ? UInt8(truncatingIfNeeded: (sum * 255 + total / 2) / total) : UInt8(v)
        }
        apply8(src, dest, channels: channels, channel: channel, table: table)
    }

    static func equalizeF(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, entries: Int, least: Float, greatest: Float) {
        var histogram = [UInt](repeating: 0, count: entries), table = [Float](repeating: 0, count: entries)
        countF(src, channels: channels, channel: channel, into: &histogram, entries: entries, least: least, greatest: greatest)
        let total = UInt(src.width * src.height)
        var sum: UInt = 0
        for i in 0..<entries {
            sum += histogram[i]
            table[i] = least + (greatest - least) * (total != 0 ? Float(sum) / Float(total) : 0)
        }
        applyF(src, dest, channels: channels, channel: channel, table: table, least: least, greatest: greatest)
    }

    /// What is done to each channel.
    public enum Operation { case equalize, stretch }

    /// Equalizes or stretches 8-bit pixels of one or four channels.
    public static func adjust8(_ operation: Operation, _ src: Plane?, _ dest: Plane?, channels: Int, flags: UInt32) -> Int {
        let leaveAlpha = flags & Flag.leaveAlphaUnchanged != 0
        if operation == .stretch && channels == 1 && leaveAlpha { return Failure.unknownFlagsBit }
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return failure }
        // A plane is taken for alpha, and left.
        if operation == .equalize && channels == 1 && leaveAlpha { return Failure.none }
        for c in 0..<channels {
            if c == 0 && channels == 4 && leaveAlpha {
                apply8(src, dest, channels: 4, channel: 0, table: nil)
            } else if operation == .equalize {
                equalize8(src, dest, channels: channels, channel: c)
            } else {
                stretch8(src, dest, channels: channels, channel: c)
            }
        }
        return Failure.none
    }

    /// Equalizes or stretches float pixels of one or four channels.
    public static func adjustF(_ operation: Operation, _ src: Plane?, _ dest: Plane?, channels: Int, entries: Int, least: Float,
                               greatest: Float, flags: UInt32) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = floatCheck(src, dest, entries, least, greatest)
        if failure != 0 { return failure }
        for c in 0..<channels {
            if c == 0 && channels == 4 && flags & Flag.leaveAlphaUnchanged != 0 {
                applyF(src, dest, channels: 4, channel: 0, table: nil)
            } else if operation == .equalize {
                equalizeF(src, dest, channels: channels, channel: c, entries: entries, least: least, greatest: greatest)
            } else {
                stretchF(src, dest, channels: channels, channel: c, least: least, greatest: greatest)
            }
        }
        return Failure.none
    }

    // MARK: Matching a histogram

    /// For each level, the level of the wanted histogram whose share of pixels at or below it is nearest the source's,
    /// and the lowest such when two are as near. The functions of planes do this; those of four channels sometimes
    /// take a neighboring level.
    static func matchingLevels(have: [UInt], wanted: UnsafePointer<UInt>) -> [Int] {
        let entries = have.count
        var haveTotal = 0.0, wantedTotal = 0.0
        for i in 0..<entries {
            haveTotal += Double(have[i])
            wantedTotal += Double(wanted[i])
        }
        if wantedTotal == 0 { wantedTotal = 1 }
        // In source pixels.
        var cumulative = [Double](repeating: 0, count: entries), sum = 0.0
        for w in 0..<entries {
            sum += Double(wanted[w])
            cumulative[w] = sum * haveTotal / wantedTotal
        }
        var table = [Int](repeating: 0, count: entries), haveSum = 0.0
        for i in 0..<entries {
            haveSum += Double(have[i])
            // The first level whose share is at least the source's.
            var lo = 0, hi = entries
            while lo < hi {
                let mid = (lo + hi) / 2
                if cumulative[mid] < haveSum { lo = mid + 1 } else { hi = mid }
            }
            if lo == entries || (lo > 0 && haveSum - cumulative[lo - 1] <= cumulative[lo] - haveSum) {
                var below = lo - 1
                while below > 0 && cumulative[below - 1] == cumulative[below] { below -= 1 }
                lo = below
            }
            table[i] = lo
        }
        return table
    }

    static func specify8(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, wanted: UnsafePointer<UInt>?) -> Int {
        guard let wanted else { return Failure.nullPointerArgument }
        var histogram = [UInt](repeating: 0, count: 256)
        count8(src, channels: channels, channel: channel, into: &histogram)
        let table = matchingLevels(have: histogram, wanted: wanted).map { UInt8(truncatingIfNeeded: $0) }
        apply8(src, dest, channels: channels, channel: channel, table: table)
        return Failure.none
    }

    static func specifyF(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, wanted: UnsafePointer<UInt>?, entries: Int,
                         least: Float, greatest: Float) -> Int {
        guard let wanted else { return Failure.nullPointerArgument }
        var histogram = [UInt](repeating: 0, count: entries)
        countF(src, channels: channels, channel: channel, into: &histogram, entries: entries, least: least, greatest: greatest)
        let table = matchingLevels(have: histogram, wanted: wanted).map {
            entries > 1 ? least + (greatest - least) * Float($0) / Float(entries - 1) : least
        }
        applyF(src, dest, channels: channels, channel: channel, table: table, least: least, greatest: greatest)
        return Failure.none
    }

    /// Gives a plane of bytes a wanted histogram.
    public static func specify8(_ src: Plane?, _ dest: Plane?, wanted: UnsafePointer<UInt>?, flags: UInt32) -> Int {
        if flags & Flag.leaveAlphaUnchanged != 0 { return Failure.unknownFlagsBit }
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return failure }
        return specify8(src, dest, channels: 1, channel: 0, wanted: wanted)
    }

    /// Gives each of four 8-bit channels a wanted histogram.
    public static func specify8(_ src: Plane?, _ dest: Plane?, wanted: UnsafePointer<UnsafePointer<UInt>?>?, flags: UInt32) -> Int {
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return failure }
        guard let wanted else { return Failure.nullPointerArgument }
        for c in 0..<4 {
            if c == 0 && flags & Flag.leaveAlphaUnchanged != 0 {
                apply8(src, dest, channels: 4, channel: 0, table: nil)
            } else {
                let failure = specify8(src, dest, channels: 4, channel: c, wanted: wanted[c])
                if failure != 0 { return failure }
            }
        }
        return Failure.none
    }

    /// Gives a plane of floats a wanted histogram.
    public static func specifyF(_ src: Plane?, _ dest: Plane?, wanted: UnsafePointer<UInt>?, entries: Int, least: Float, greatest: Float,
                                flags: UInt32) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = floatCheck(src, dest, entries, least, greatest)
        if failure != 0 { return failure }
        return specifyF(src, dest, channels: 1, channel: 0, wanted: wanted, entries: entries, least: least, greatest: greatest)
    }

    /// Gives each of four float channels a wanted histogram.
    public static func specifyF(_ src: Plane?, _ dest: Plane?, wanted: UnsafePointer<UnsafePointer<UInt>?>?, entries: Int, least: Float,
                                greatest: Float, flags: UInt32) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = floatCheck(src, dest, entries, least, greatest)
        if failure != 0 { return failure }
        guard let wanted else { return Failure.nullPointerArgument }
        for c in 0..<4 {
            if c == 0 && flags & Flag.leaveAlphaUnchanged != 0 {
                applyF(src, dest, channels: 4, channel: 0, table: nil)
            } else {
                let failure = specifyF(src, dest, channels: 4, channel: c, wanted: wanted[c], entries: entries, least: least,
                                       greatest: greatest)
                if failure != 0 { return failure }
            }
        }
        return Failure.none
    }

    // MARK: Stretching contrast

    /// Spreads the levels an 8-bit channel uses over the whole range, rounding down.
    static func stretch8(_ src: Plane, _ dest: Plane, channels: Int, channel: Int) {
        var histogram = [UInt](repeating: 0, count: 256), table = [UInt8](repeating: 0, count: 256)
        count8(src, channels: channels, channel: channel, into: &histogram)
        var lo = 0, hi = 255
        while lo < 255 && histogram[lo] == 0 { lo += 1 }
        while hi > 0 && histogram[hi] == 0 { hi -= 1 }
        for v in 0..<256 {
            if hi <= lo {
                table[v] = UInt8(v)
            } else {
                let t = v < lo ? 0 : v > hi ? hi - lo : v - lo
                table[v] = UInt8(t * 255 / (hi - lo))
            }
        }
        apply8(src, dest, channels: channels, channel: channel, table: table)
    }

    /// Spreads the values a float channel holds, from its least to its greatest, evenly between two bounds.
    static func stretchF(_ src: Plane, _ dest: Plane, channels: Int, channel: Int, least: Float, greatest: Float) {
        var lo = Float.infinity, hi = -Float.infinity
        for y in 0..<src.height {
            let s = src.row(y, as: Float.self)
            for x in 0..<src.width {
                let value = s[x * channels + channel]
                if value < lo { lo = value }
                if value > hi { hi = value }
            }
        }
        let scale = hi > lo ? (greatest - least) / (hi - lo) : 0
        for y in 0..<dest.height {
            let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
            for x in 0..<dest.width { d[x * channels + channel] = (s[x * channels + channel] - lo) * scale + least }
        }
    }

    // MARK: Tables

    /// Passes each of `tables.count` 8-bit channels through its table of 256. A channel without one is left as it
    /// was, where that is allowed.
    public static func lookup8(_ src: Plane?, _ dest: Plane?, tables: [UnsafePointer<UInt8>?], required: Bool, flags: UInt32) -> Int {
        if flags & Flag.leaveAlphaUnchanged != 0 { return Failure.unknownFlagsBit }
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return failure }
        if required && tables.contains(where: { $0 == nil }) { return Failure.nullPointerArgument }
        for c in 0..<tables.count { apply8(src, dest, channels: tables.count, channel: c, table: tables[c]) }
        return Failure.none
    }

    /// Passes floats through a table, between whose entries it goes in a straight line. The table has one entry more
    /// than `entries`, so the next one is always there.
    public static func interpolatedLookup(_ src: Plane?, _ dest: Plane?, table: UnsafePointer<Float>?, entries: Int, greatest: Float,
                                          least: Float, flags: UInt32) -> Int {
        if flags & Flag.leaveAlphaUnchanged != 0 { return Failure.unknownFlagsBit }
        let (src, dest, failure) = sameSize(src, dest)
        if failure != 0 { return failure }
        guard let table else { return Failure.nullPointerArgument }
        if entries == 0 || !(greatest > least) { return Failure.invalidParameter }
        let scale = Float(entries - 1) / (greatest - least)
        for y in 0..<dest.height {
            let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
            for x in 0..<dest.width {
                var value = s[x]
                if value.isNaN {
                    d[x] = value
                    continue
                }
                value = value > greatest ? greatest : value < least ? least : value
                let f = (value - least) * scale
                let i = Int(f)
                let fraction = f - Float(i)
                d[x] = table[i] * (1 - fraction) + table[i + 1] * fraction
            }
        }
        return Failure.none
    }
}
