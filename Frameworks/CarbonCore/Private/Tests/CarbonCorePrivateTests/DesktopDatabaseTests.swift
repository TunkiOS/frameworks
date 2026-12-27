import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// The Desktop Manager, from the File Manager Reference and from what Mac OS
// 9.2.2 answered, in Graphite's ReferenceTests/Retro68/DesktopManager.

@Suite struct DesktopDatabaseTests {

    private static let creator: UInt32 = 0x7474_7874, text: UInt32 = 0x5445_5854

    /// An open database, whose number is in the desk's block.
    private func open() throws -> (desk: BlockDesk, database: DesktopDatabase) {
        let desk = try BlockDesk(), database = DesktopDatabase(desk.classic)
        #expect(desk.call(database.open) == 0)
        return (desk, database)
    }

    /// Fills in a block for the next call.
    private func block(_ desk: BlockDesk, name: String? = nil, index: Int16 = 0, buffer: UInt32 = 0, count: Int32 = 0) {
        desk.clear()
        desk.block[.reference] = 1
        desk.block[DesktopField.creator] = Self.creator
        desk.block[DesktopField.type] = Self.text
        desk.block[DesktopField.index] = index
        desk.block[.buffer] = buffer
        desk.block[.requestCount] = count
        if let name { desk.block[.name] = desk.address(name) }
    }

    @Test func opening() throws {
        let desk = try BlockDesk(), database = DesktopDatabase(desk.classic)
        #expect(desk.call(database.flush) == -51)
        #expect(desk.call(database.openTelling) == 0 && desk.block[.reference] > 0 && desk.block[DesktopField.information] == 0)
        #expect(desk.call(database.openTelling) == 0 && desk.block[DesktopField.information] == 1)
        desk.block[.volume] = 99
        desk.block[.reference] = 1234
        #expect(desk.call(database.open) == -35 && desk.block[.reference] == 1234)
        #expect(desk.call(database.flush) == -51)
        // It can be removed when it is closed only.
        desk.block[.volume] = 0
        desk.block[.reference] = 1
        #expect(desk.call(database.remove) == -47 && desk.call(database.close) == 0 && desk.call(database.close) == -51 && desk.call(database.remove) == 0)
        #expect(desk.call(database.openTelling) == 0 && desk.block[DesktopField.information] == 0)
    }

    @Test func applications() throws {
        let (desk, database) = try open()
        block(desk, name: "Editor")
        #expect(desk.call(database.findApplication) == -5012)
        try desk.file("Editor")
        for name in ["Editor", "Gone", "EDITOR"] {
            block(desk, name: name)
            #expect(desk.call(database.addApplication) == 0)
        }
        // The one that was made last has a file.
        let name = desk.address()
        block(desk)
        desk.block[.name] = name
        #expect(desk.call(database.findApplication) == 0 && desk.string(name) == "EDITOR" && desk.block[DesktopField.information] != 0)
        var names: Set<String> = []
        for index in 1...2 as ClosedRange<Int16> {
            desk.block[DesktopField.index] = index
            #expect(desk.call(database.findApplication) == 0)
            names.insert(desk.string(name))
        }
        #expect(names == ["EDITOR", "Gone"])
        desk.block[DesktopField.index] = 3
        #expect(desk.call(database.findApplication) == -5012)
        block(desk, name: "Gone")
        #expect(desk.call(database.removeApplication) == 0 && desk.call(database.removeApplication) == -5012)
    }

    @Test func icons() throws {
        let (desk, database) = try open()
        let bytes = (0..<128).map { UInt8($0) }, room = desk.address()
        block(desk, buffer: desk.address(bytes), count: 128)
        desk.block[DesktopField.iconKind] = 1
        #expect(desk.call(database.addIcon) == 0)
        block(desk, buffer: room, count: 64)
        desk.block[DesktopField.iconKind] = 1
        #expect(desk.call(database.icon) == 0 && desk.block[.actualCount] == 128 && desk.bytes(room, 65) == bytes[..<64] + [0])
        desk.block[DesktopField.iconKind] = 2
        #expect(desk.call(database.icon) == -5012 && desk.block[.actualCount] == 0)
        block(desk, index: 1)
        desk.block[DesktopField.type] = 0
        #expect(desk.call(database.iconInformation) == 0 && desk.block[DesktopField.type] == Self.text && desk.block[DesktopField.iconKind] == 1 && desk.block[.actualCount] == 128)
        desk.block[DesktopField.index] = 2
        #expect(desk.call(database.iconInformation) == -5012)
        #expect(desk.call(database.information) == 0 && desk.block[DesktopField.size] == 128)
        #expect(desk.call(database.reset) == 0 && desk.call(database.information) == 0 && desk.block[DesktopField.size] == 0)
    }

    @Test func comments() throws {
        let (desk, database) = try open()
        try desk.file("Letter")
        let room = desk.address(), long = [UInt8](repeating: 0x61, count: 250)
        block(desk, name: "Letter", buffer: desk.address(long), count: 250)
        #expect(desk.call(database.setComment) == 0)
        block(desk, name: "Letter", buffer: room, count: 255)
        #expect(desk.call(database.comment) == 0 && desk.block[.actualCount] == 200 && desk.bytes(room, 201) == long[..<200] + [0])
        // It stays with a file that is renamed.
        let spec = try #require(desk.classic.makeSpec(volume: 0, folder: 0, name: "Letter").spec)
        #expect(desk.classic.rename(spec, to: "Note") == 0)
        #expect(desk.call(database.comment) == -5012 && desk.block[.actualCount] == 0)
        block(desk, name: "Note", buffer: room, count: 5)
        #expect(desk.call(database.comment) == 0 && desk.block[.actualCount] == 5)
        #expect(desk.call(database.removeComment) == 0 && desk.call(database.removeComment) == -5012)
        block(desk, name: "Missing")
        #expect(desk.call(database.setComment) == -5012)
    }
}
