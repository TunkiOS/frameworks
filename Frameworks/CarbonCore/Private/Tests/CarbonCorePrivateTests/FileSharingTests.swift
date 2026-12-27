import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// Rights, accounts, ranges and volumes in parameter blocks, from the File
// Manager Reference.

@Suite struct FileSharingTests {

    @Test func rights() throws {
        let desk = try BlockDesk()
        try desk.file("Letter")
        try FileManager.default.setAttributes([.posixPermissions: 0o640], ofItemAtPath: desk.path + "/Letter")
        desk.block[.name] = desk.address("Letter")
        #expect(desk.call(desk.calls.access) == 0)
        // Seeing files is 2 and making changes 4: the owner's, then the group's, then everyone's.
        #expect(desk.block[AccessField.rights] & 0x00FF_FFFF == 0x00_0206 && desk.block[AccessField.rights] & 0x8600_0000 == 0x8600_0000)
        let owner = desk.block[AccessField.owner]
        #expect(desk.call(desk.calls.setAccess) == -50)
        desk.block[AccessField.rights] = 0x02_0207
        #expect(desk.call(desk.calls.setAccess) == 0)
        let mode = try #require(FileManager.default.attributesOfItem(atPath: desk.path + "/Letter")[.posixPermissions] as? NSNumber)
        #expect(mode.intValue & 0o777 == 0o744 && desk.block[AccessField.owner] == owner)
        desk.block[.name] = desk.address("Missing")
        #expect(desk.call(desk.calls.access) == -43)
    }

    @Test func accounts() throws {
        let desk = try BlockDesk(), name = desk.address()
        desk.block[AccountField.kind] = 1
        desk.block[AccountField.name] = name
        #expect(desk.call(desk.calls.accountName) == 0 && desk.string(name) == "root")
        desk.block[AccountField.kind] = 3
        desk.block[AccountField.id] = 99
        #expect(desk.call(desk.calls.accountNumber) == 0 && desk.block[AccountField.id] == 0)
        desk.block[AccountField.name] = desk.address("no such account")
        #expect(desk.call(desk.calls.accountNumber) == -5012)
        desk.block[AccountField.kind] = 1
        desk.block[AccountField.id] = 3_999_999_999
        #expect(desk.call(desk.calls.accountName) == -5012)
        desk.block[AccountField.kind] = 5
        #expect(desk.call(desk.calls.accountName) == -50 && desk.call(desk.calls.accountNumber) == -50)
    }

    @Test func ranges() throws {
        let desk = try BlockDesk()
        try desk.file("Letter", "Hello world")
        let spec = try #require(desk.classic.makeSpec(volume: 0, folder: 0, name: "Letter").spec)
        let file = desk.classic.open(spec, .data, permission: 3).reference
        desk.block[.reference] = file
        desk.block[.requestCount] = -1
        #expect(desk.call(desk.calls.checkRange) == 0)
        #expect(desk.calls.checkRange(file, mode: 1, offset: 5) == (5, 0) && desk.calls.checkRange(file, mode: 2, offset: -1) == (10, 0))
        #expect(desk.calls.checkRange(file, mode: 1, offset: -5).result == -40 && desk.calls.checkRange(file &+ 77, mode: 1, offset: 0).result == -51)
        desk.clear()
        desk.block[LargeRangeField.reference] = file
        desk.block[LargeRangeField.mode] = 2
        #expect(desk.call(desk.calls.checkLargeRange) == 0 && desk.block[LargeRangeField.start] == 11)
        #expect(desk.classic.close(file) == 0)
    }

    @Test func volumes() throws {
        let desk = try BlockDesk()
        #expect(desk.call(desk.calls.unmount) == -47 && desk.call(desk.calls.setVolume) == 0)
        desk.block[.volume] = 9
        #expect(desk.call(desk.calls.unmount) == -35 && desk.call(desk.calls.setVolume) == -35)
    }
}
