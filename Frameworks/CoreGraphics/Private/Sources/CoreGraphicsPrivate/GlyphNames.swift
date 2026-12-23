/// The names of glyphs in a font's `post` table, as the OpenType specification has it.
enum GlyphNames {
    /// The names, by glyph; nil if the table has none.
    static func read(_ table: FontBytes?) -> [String]? {
        guard let table, let version = table.u32(0) else { return nil }
        if version == 0x10000 { return standard }
        guard version == 0x20000, let count = table.u16(32) else { return nil }
        var added: [String] = [], place = 34 + count * 2
        while let length = table.u8(place), let name = table.slice(place + 1, length) {
            added.append(MacRoman.string(name.data))
            place += length + 1
        }
        return (0 ..< count).map { glyph in
            let index = table.u16(34 + glyph * 2) ?? 0
            if index < standard.count { return standard[index] }
            return added.indices.contains(index - standard.count) ? added[index - standard.count] : ""
        }
    }

    /// The names that need no text in a font: those of the Mac's own order of glyphs.
    static let standard = """
    .notdef .null nonmarkingreturn space exclam quotedbl numbersign dollar percent ampersand quotesingle parenleft parenright asterisk plus comma hyphen \
    period slash zero one two three four five six seven eight nine colon semicolon less equal greater question at A B C D E F G H I J K L M N O P Q R S T U V \
    W X Y Z bracketleft backslash bracketright asciicircum underscore grave a b c d e f g h i j k l m n o p q r s t u v w x y z braceleft bar braceright \
    asciitilde Adieresis Aring Ccedilla Eacute Ntilde Odieresis Udieresis aacute agrave acircumflex adieresis atilde aring ccedilla eacute egrave \
    ecircumflex edieresis iacute igrave icircumflex idieresis ntilde oacute ograve ocircumflex odieresis otilde uacute ugrave ucircumflex udieresis dagger \
    degree cent sterling section bullet paragraph germandbls registered copyright trademark acute dieresis notequal AE Oslash infinity plusminus lessequal \
    greaterequal yen mu partialdiff summation product pi integral ordfeminine ordmasculine Omega ae oslash questiondown exclamdown logicalnot radical florin \
    approxequal Delta guillemotleft guillemotright ellipsis nonbreakingspace Agrave Atilde Otilde OE oe endash emdash quotedblleft quotedblright quoteleft \
    quoteright divide lozenge ydieresis Ydieresis fraction currency guilsinglleft guilsinglright fi fl daggerdbl periodcentered quotesinglbase quotedblbase \
    perthousand Acircumflex Ecircumflex Aacute Edieresis Egrave Iacute Icircumflex Idieresis Igrave Oacute Ocircumflex apple Ograve Uacute Ucircumflex Ugrave \
    dotlessi circumflex tilde macron breve dotaccent ring cedilla hungarumlaut ogonek caron Lslash lslash Scaron scaron Zcaron zcaron brokenbar Eth eth \
    Yacute yacute Thorn thorn minus multiply onesuperior twosuperior threesuperior onehalf onequarter threequarters franc Gbreve gbreve Idotaccent Scedilla \
    scedilla Cacute cacute Ccaron ccaron dcroat
    """.split(separator: " ").map(String.init)
}

/// What a `CFF ` table says beside its outlines: the names of glyphs and how thick stems are. Read as Adobe Technical Note 5176 has it.
struct CompactFontNames: Sendable {
    /// The names, by glyph; none in a font whose glyphs have numbers instead.
    let glyphs: [String]
    let stemWidth: Double?

    init?(_ table: FontBytes) {
        guard let header = table.u8(2), let names = Self.index(table, header), let tops = Self.index(table, names.end), let top = tops.items.first,
              let strings = Self.index(table, tops.end) else { return nil }
        let values = Self.dictionary(top)
        if let place = values[18], place.count == 2, let own = table.slice(Int(place[1]), Int(place[0])) {
            stemWidth = Self.dictionary(own)[11]?.first
        } else {
            stemWidth = nil
        }
        // Operator 12 30 is only in fonts with numbered glyphs.
        guard values[12 << 8 | 30] == nil, let outlines = values[17]?.first.map(Int.init), let count = table.u16(outlines) else {
            glyphs = []
            return
        }
        glyphs = Self.order(table, Int(values[15]?.first ?? 0), count).map { number in
            if number < Self.standard.count { return Self.standard[number] }
            return strings.items.indices.contains(number - Self.standard.count) ? MacRoman.string(strings.items[number - Self.standard.count].data) : ""
        }
    }

    /// The number of each glyph's name.
    private static func order(_ table: FontBytes, _ place: Int, _ count: Int) -> [Int] {
        // The first of the ready-made orders is that of the standard names; the other two are for sets of small capitals.
        guard place > 2 else { return place == 0 ? Array(0 ..< min(count, 229)) : [] }
        guard let format = table.u8(place), format <= 2 else { return [] }
        var numbers = [0], at = place + 1
        while numbers.count < count, let first = table.u16(at) {
            var more = 0
            if format > 0 { more = (format == 1 ? table.u8(at + 2) : table.u16(at + 2)) ?? 0 }
            numbers += first ... first + min(more, count - numbers.count - 1)
            at += 2 + format
        }
        return numbers
    }

    private static func index(_ table: FontBytes, _ start: Int) -> (items: [FontBytes], end: Int)? {
        guard let count = table.u16(start) else { return nil }
        guard count > 0 else { return ([], start + 2) }
        guard let size = table.u8(start + 2), (1 ... 4).contains(size) else { return nil }
        func offset(_ index: Int) -> Int? {
            var value = 0
            for byte in 0 ..< size {
                guard let next = table.u8(start + 3 + index * size + byte) else { return nil }
                value = value << 8 | next
            }
            return value
        }
        let base = start + 2 + (count + 1) * size
        var items: [FontBytes] = []
        guard var from = offset(0) else { return nil }
        for index in 1 ... count {
            guard let to = offset(index), let item = table.slice(base + from, to - from) else { return nil }
            items.append(item)
            from = to
        }
        return (items, base + from)
    }

    /// Operators and their numbers; those of two bytes are 12 and the second.
    private static func dictionary(_ bytes: FontBytes) -> [Int: [Double]] {
        var found: [Int: [Double]] = [:], numbers: [Double] = [], at = 0
        while let first = bytes.u8(at) {
            at += 1
            switch first {
            case 12:
                found[12 << 8 | (bytes.u8(at) ?? 0)] = numbers
                numbers = []
                at += 1
            case 0 ... 21:
                found[first] = numbers
                numbers = []
            case 28:
                numbers.append(Double(bytes.i16(at) ?? 0))
                at += 2
            case 29:
                numbers.append(Double(Int32(truncatingIfNeeded: bytes.u32(at) ?? 0)))
                at += 4
            case 30:
                var text = ""
                scan: while let pair = bytes.u8(at) {
                    at += 1
                    for digit in [pair >> 4, pair & 15] {
                        switch digit {
                        case 0 ... 9: text += String(digit)
                        case 10: text += "."
                        case 11: text += "e"
                        case 12: text += "e-"
                        case 14: text += "-"
                        default: break scan
                        }
                    }
                }
                numbers.append(Double(text) ?? 0)
            case 32 ... 246: numbers.append(Double(first - 139))
            case 247 ... 250:
                numbers.append(Double((first - 247) * 256 + (bytes.u8(at) ?? 0) + 108))
                at += 1
            case 251 ... 254:
                numbers.append(Double(-(first - 251) * 256 - (bytes.u8(at) ?? 0) - 108))
                at += 1
            default: break
            }
        }
        return found
    }

    /// The names that need no text in a font.
    static let standard = """
    .notdef space exclam quotedbl numbersign dollar percent ampersand quoteright parenleft parenright asterisk plus comma hyphen period slash zero one two three \
    four five six seven eight nine colon semicolon less equal greater question at A B C D E F G H I J K L M N O P Q R S T U V W X Y Z bracketleft backslash \
    bracketright asciicircum underscore quoteleft a b c d e f g h i j k l m n o p q r s t u v w x y z braceleft bar braceright asciitilde exclamdown cent \
    sterling fraction yen florin section currency quotesingle quotedblleft guillemotleft guilsinglleft guilsinglright fi fl endash dagger daggerdbl \
    periodcentered paragraph bullet quotesinglbase quotedblbase quotedblright guillemotright ellipsis perthousand questiondown grave acute circumflex tilde \
    macron breve dotaccent dieresis ring cedilla hungarumlaut ogonek caron emdash AE ordfeminine Lslash Oslash OE ordmasculine ae dotlessi lslash oslash oe \
    germandbls onesuperior logicalnot mu trademark Eth onehalf plusminus Thorn onequarter divide brokenbar degree thorn threequarters twosuperior registered \
    minus eth multiply threesuperior copyright Aacute Acircumflex Adieresis Agrave Aring Atilde Ccedilla Eacute Ecircumflex Edieresis Egrave Iacute \
    Icircumflex Idieresis Igrave Ntilde Oacute Ocircumflex Odieresis Ograve Otilde Scaron Uacute Ucircumflex Udieresis Ugrave Yacute Ydieresis Zcaron aacute \
    acircumflex adieresis agrave aring atilde ccedilla eacute ecircumflex edieresis egrave iacute icircumflex idieresis igrave ntilde oacute ocircumflex \
    odieresis ograve otilde scaron uacute ucircumflex udieresis ugrave yacute ydieresis zcaron exclamsmall Hungarumlautsmall dollaroldstyle dollarsuperior \
    ampersandsmall Acutesmall parenleftsuperior parenrightsuperior twodotenleader onedotenleader zerooldstyle oneoldstyle twooldstyle threeoldstyle \
    fouroldstyle fiveoldstyle sixoldstyle sevenoldstyle eightoldstyle nineoldstyle commasuperior threequartersemdash periodsuperior questionsmall asuperior \
    bsuperior centsuperior dsuperior esuperior isuperior lsuperior msuperior nsuperior osuperior rsuperior ssuperior tsuperior ff ffi ffl parenleftinferior \
    parenrightinferior Circumflexsmall hyphensuperior Gravesmall Asmall Bsmall Csmall Dsmall Esmall Fsmall Gsmall Hsmall Ismall Jsmall Ksmall Lsmall Msmall \
    Nsmall Osmall Psmall Qsmall Rsmall Ssmall Tsmall Usmall Vsmall Wsmall Xsmall Ysmall Zsmall colonmonetary onefitted rupiah Tildesmall exclamdownsmall \
    centoldstyle Lslashsmall Scaronsmall Zcaronsmall Dieresissmall Brevesmall Caronsmall Dotaccentsmall Macronsmall figuredash hypheninferior Ogoneksmall \
    Ringsmall Cedillasmall questiondownsmall oneeighth threeeighths fiveeighths seveneighths onethird twothirds zerosuperior foursuperior fivesuperior \
    sixsuperior sevensuperior eightsuperior ninesuperior zeroinferior oneinferior twoinferior threeinferior fourinferior fiveinferior sixinferior \
    seveninferior eightinferior nineinferior centinferior dollarinferior periodinferior commainferior Agravesmall Aacutesmall Acircumflexsmall Atildesmall \
    Adieresissmall Aringsmall AEsmall Ccedillasmall Egravesmall Eacutesmall Ecircumflexsmall Edieresissmall Igravesmall Iacutesmall Icircumflexsmall \
    Idieresissmall Ethsmall Ntildesmall Ogravesmall Oacutesmall Ocircumflexsmall Otildesmall Odieresissmall OEsmall Oslashsmall Ugravesmall Uacutesmall \
    Ucircumflexsmall Udieresissmall Yacutesmall Thornsmall Ydieresissmall 001.000 001.001 001.002 001.003 Black Bold Book Light Medium Regular Roman Semibold
    """.split(separator: " ").map(String.init)
}
