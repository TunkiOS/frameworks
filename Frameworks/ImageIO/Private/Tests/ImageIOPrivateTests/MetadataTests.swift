import Testing
@testable import ImageIOPrivate

private let dc = MetadataTree.knownNamespaces["dc"]!

/// Checks what a call that changes something gives, which the macro can't contain.
private func expect(_ value: Bool, _ note: Comment = "", at place: SourceLocation = #_sourceLocation) { #expect(value, note, sourceLocation: place) }

private func text(_ value: String) -> MetadataTag { MetadataTag(namespace: "", prefix: "", name: "", text: value) }

@Suite struct MetadataTreeTests {
    @Test func pathsMakeWhatTheyNeed() {
        var tree = MetadataTree()
        expect(tree.set(text("a"), at: "tiff:Make"))
        #expect(tree.tag(at: "tiff:Make")?.text == "a")
        expect(tree.set(text("one"), at: "dc:subject[0]"))
        expect(tree.set(text("two"), at: "dc:subject[1]"))
        expect(!tree.set(text("four"), at: "dc:subject[3]"))
        #expect(tree.tag(at: "dc:subject")?.children.map(\.name) == ["[0]", "[1]"])
        expect(tree.set(text("True"), at: "exif:Flash.Fired"))
        #expect(tree.tag(at: "exif:Flash")?.kind == .structure)
        #expect(tree.tag(at: "exif:Flash.exif:Fired")?.text == "True")
        expect(tree.set(text("hello"), at: "dc:title[x-default]"))
        #expect(tree.tag(at: "dc:title")?.kind == .alternativeText)
        #expect(tree.tag(at: "dc:title[x-default]?xml:lang")?.text == "x-default")
    }

    @Test func pathsThatLeadNowhere() {
        var tree = MetadataTree()
        for path in ["", "Make", "nobody:Make", "tiff:", "tiff:Make[", "tiff:Make.", "[0]", "tiff:Make[]"] {
            expect(!tree.set(text("a"), at: path), "\(path)")
            #expect(tree.tag(at: path) == nil, "\(path)")
            expect(!tree.remove(at: path), "\(path)")
        }
        expect(tree.set(text("a"), at: "tiff:Make"))
        expect(!tree.set(text("b"), at: "tiff:Make.Part"))
        expect(!tree.set(text("b"), at: "tiff:Make[0]"))
    }

    @Test func tagsAreRemoved() {
        var tree = MetadataTree()
        for (index, value) in ["a", "b", "c"].enumerated() { expect(tree.set(text(value), at: "dc:subject[\(index)]")) }
        expect(tree.remove(at: "dc:subject[1]"))
        #expect(tree.tag(at: "dc:subject[1]")?.text == "c")
        expect(tree.remove(at: "dc:subject"))
        expect(!tree.remove(at: "dc:subject"))
    }

    @Test func aNamespaceHasOnePrefix() {
        var tree = MetadataTree()
        expect(tree.register(namespace: "http://example.com/a/", prefix: "a"))
        expect(tree.register(namespace: "http://example.com/a/", prefix: "a"))
        expect(!tree.register(namespace: "http://example.com/a/", prefix: "b"))
        expect(!tree.register(namespace: dc, prefix: "other"))
        expect(tree.set(text("x"), at: "a:Thing"))
    }

    @Test func enumeratesInDepth() {
        var tree = MetadataTree()
        _ = tree.set(text("a"), at: "dc:subject[0]")
        _ = tree.set(text("True"), at: "exif:Flash.Fired")
        func paths(_ root: String?, _ recursively: Bool) -> [String] {
            var paths: [String] = []
            tree.enumerate(from: root, recursively: recursively) { path, _ in paths.append(path); return true }
            return paths
        }
        #expect(paths(nil, false) == ["dc:subject", "exif:Flash"])
        #expect(paths(nil, true) == ["dc:subject", "dc:subject[0]", "exif:Flash", "exif:Flash.Fired"])
        #expect(paths("exif:Flash", false) == ["exif:Flash.Fired"])
        var count = 0
        tree.enumerate(recursively: true) { _, _ in count += 1; return false }
        #expect(count == 1)
    }

    @Test func valuesBecomeTags() {
        let tag = MetadataTag(namespace: dc, prefix: "dc", name: "a", value: .table(["x": .flag(true), "y": .list([.integer(1), .real(2.5)])]))
        #expect(tag?.kind == .structure)
        #expect(tag?.children[0].text == "True")
        #expect(tag?.children[1].children.map(\.text) == ["1", "2.500000"])
        #expect(MetadataTag(namespace: dc, prefix: "dc", name: "a", value: .bytes([1])) == nil)
        #expect(MetadataTag(namespace: dc, prefix: "dc", name: "a", value: .list([]), kind: .text) == nil)
    }
}

@Suite struct XMPTests {
    @Test func whatIsWrittenIsRead() throws {
        var tree = MetadataTree()
        _ = tree.set(text("A & B <c> \"d\""), at: "tiff:Make")
        _ = tree.set(text("é"), at: "dc:title[x-default]")
        _ = tree.set(MetadataTag(namespace: dc, prefix: "dc", name: "subject", value: .list([.text("a"), .text("b")]), kind: .unorderedList)!, at: "dc:subject")
        _ = tree.set(text("True"), at: "exif:Flash.Fired")
        let packet = try #require(XMPPacket.write(tree))
        #expect(packet.contains("<rdf:Bag>") && packet.contains("xml:lang=\"x-default\""))
        var back = try #require(XMPPacket.read(Array(packet.utf8)))
        #expect(back.tag(at: "iio:hasXMP")?.text == "True")
        expect(back.remove(at: "iio:hasXMP"))
        for path in ["tiff:Make", "dc:title", "dc:subject", "exif:Flash"] { #expect(back.tag(at: path) == tree.tag(at: path), "\(path)") }
        #expect(back.tags.count == 4)
    }

    @Test func readsShortForms() throws {
        let packet = """
        <?xpacket begin="" id="W5M0MpCehiHzreSzNTczkc9d"?><x:xmpmeta xmlns:x="adobe:ns:meta/"><!-- a note -->
        <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"><rdf:Description rdf:about="" xmlns:xmp='http://ns.adobe.com/xap/1.0/'
          xmlns:q="http://example.com/q/" xmp:Rating="4"><q:Link rdf:resource="http://example.com"/><q:Part q:One="1" q:Two="&#x41;&amp;"/>
          <q:Raw><![CDATA[<b>]]></q:Raw></rdf:Description></rdf:RDF></x:xmpmeta><?xpacket end="w"?>
        """
        let tree = try #require(XMPPacket.read(Array(packet.utf8)))
        #expect(tree.tag(at: "xmp:Rating")?.text == "4")
        #expect(tree.tag(at: "q:Link")?.text == "http://example.com")
        #expect(tree.tag(at: "q:Part.Two")?.text == "A&")
        #expect(tree.tag(at: "q:Raw")?.text == "<b>")
    }

    @Test func badPacketsAreNothing() {
        for packet in ["", "garbage", "<a>", "<a></b>", "<a/>", "<!DOCTYPE a [<!ENTITY b \"c\">]><a/>", "<p:a/>", String(repeating: "<a>", count: 5000)] {
            #expect(XMPPacket.read(Array(packet.utf8)) == nil)
        }
        #expect(XMPPacket.write(MetadataTree()) == nil)
    }
}

@Suite struct ExifTests {
    private let properties: PropertyGroups = [
        "{TIFF}": ["Make": .text("Maker"), "Orientation": .integer(6), "XResolution": .real(144), "DateTime": .text("2020:01:02 03:04:05")],
        "{Exif}": ["ExposureTime": .real(1.0 / 60), "ExposureBiasValue": .real(-0.5), "ISOSpeedRatings": .list([.integer(200)]),
                   "ExifVersion": .list([.integer(2), .integer(3), .integer(2)]), "UserComment": .text("grüße"), "Flash": .integer(9),
                   "LensSpecification": .list([.real(24), .real(70), .real(2.8), .real(4)]), "SceneType": .integer(1)],
        "{GPS}": ["Latitude": .real(12.5), "LatitudeRef": .text("S"), "Altitude": .real(30.25), "AltitudeRef": .integer(1), "TimeStamp": .text("03:04:05")],
    ]

    @Test func directoriesComeBack() throws {
        let block = try #require(ExifDirectory.write(properties))
        let back = try #require(ExifDirectory.read(block))
        for (group, values) in properties {
            for (name, value) in values {
                let read = back[group]?[name]
                if let number = value.number, let other = read?.number { #expect(abs(number - other) < 1e-9, "\(name)") } else { #expect(read == value, "\(name)") }
            }
        }
        #expect(ExifDirectory.write([:]) == nil)
        for length in 0..<block.count { _ = ExifDirectory.read(Array(block[..<length])) }
    }

    @Test func fractionsAreSimple() {
        #expect(PropertyTags.fraction(0.5) == (1, 2))
        #expect(PropertyTags.fraction(-1.25) == (-5, 4))
        #expect(PropertyTags.fraction(1.0 / 60) == (1, 60))
        #expect(PropertyTags.fraction(0) == (0, 1))
        #expect(PropertyTags.fraction(.nan) == (0, 1))
    }

    @Test func propertiesBecomeMetadataAndBack() {
        let tree = PropertyTags.metadata(for: properties)
        #expect(tree.tag(at: "tiff:Make")?.text == "Maker")
        #expect(tree.tag(at: "xmp:ModifyDate")?.text == "2020-01-02T03:04:05")
        #expect(tree.tag(at: "exif:ExposureTime")?.text == "1/60")
        #expect(tree.tag(at: "exif:GPSLatitude")?.text == "12,30S")
        #expect(tree.tag(at: "exif:Flash.Mode")?.text == "1")
        #expect(tree.tag(at: "exif:Flash.Fired")?.text == "True")
        let back = PropertyTags.properties(for: tree)
        #expect(back["{TIFF}"]?["DateTime"] == .text("2020:01:02 03:04:05"))
        #expect(back["{Exif}"]?["Flash"] == .integer(9))
        #expect(back["{GPS}"]?["LatitudeRef"] == .text("S"))
        #expect(back["{GPS}"]?["Latitude"] == .real(12.5))
    }

    @Test func metadataTravelsWithFiles() throws {
        for type in [ImageFormat.png, ImageFormat.jpeg, ImageFormat.tiff] {
            var output = ImageOutput(raster: picture(8, 8))
            output.properties = ["": ["DPIWidth": .real(144), "DPIHeight": .real(144), "Orientation": .integer(3)], "{TIFF}": ["Artist": .text("Someone")],
                                 "{IPTC}": ["Keywords": .list([.text("a"), .text("b")])]]
            let data = try #require(ImageFormat.write([output], type: type))
            let frame = try #require(ImageFormat.read(data)?.frames.first)
            #expect(abs((frame.properties[""]?["DPIWidth"]?.number ?? 0) - 144) < 0.02, "\(type)")
            #expect(frame.properties[""]?["Orientation"] == .integer(3), "\(type)")
            #expect(frame.properties["{TIFF}"]?["Artist"] == .text("Someone"), "\(type)")
            #expect(frame.properties["{IPTC}"]?["Keywords"] == .list([.text("a"), .text("b")]), "\(type)")
            #expect(frame.properties["{IPTC}"]?["Byline"] == .list([.text("Someone")]), "\(type)")
        }
    }

    @Test func newsRecordsAreRead() {
        let records: [UInt8] = [0x1c, 2, 90, 0, 3] + Array("Rom".utf8) + [0x1c, 2, 25, 0, 1, 97, 0x1c, 2, 25, 0, 1, 98]
        let expected: [String: PropertyValue] = ["City": .text("Rom"), "Keywords": .list([.text("a"), .text("b")])]
        #expect(NewsRecord.read(records: records) == expected)
        #expect(NewsRecord.read(resources: Array("8BIM".utf8) + [4, 4, 0, 0, 0, 0, 0, UInt8(records.count)] + records) == expected)
        #expect(NewsRecord.read(resources: Array("8BIM".utf8)) == [:])
    }
}
