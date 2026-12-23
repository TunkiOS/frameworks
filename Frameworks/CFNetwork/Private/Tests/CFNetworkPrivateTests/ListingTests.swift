import CFNetworkPrivate
import Foundation
import Testing

@Suite struct ListingTests {
    private let zone = TimeZone(secondsFromGMT: 0)!
    /// The 23rd of December of 2026.
    private let now = Date(timeIntervalSince1970: 1_798_000_000)
    private func read(_ text: String) -> (line: FileListing.Line, length: Int) { FileListing.first(in: Array(text.utf8), now: now, zone: zone) }
    private func file(_ text: String) -> FileListing? { if case .file(let file) = read(text + "\n").line { file } else { nil } }
    private func day(_ text: String) -> String? {
        file("-rw-r--r-- 1 o g 9 \(text) x").map { file in
            let format = DateFormatter()
            (format.locale, format.timeZone, format.dateFormat) = (Locale(identifier: "en_US_POSIX"), zone, "yyyy-MM-dd HH:mm")
            return format.string(from: file.date)
        }
    }

    @Test func files() throws {
        let line = "-rwxr-xr-x   1 ftp  staff    1234 Jan  5  2020 a file.txt\r\nnext"
        #expect(read(line).length == line.utf8.count - 4)
        let plain = try #require(file("-rwxr-xr-x   1 ftp  staff    1234 Jan  5  2020 a file.txt\r"))
        #expect(plain.name == "a file.txt" && plain.owner == "ftp" && plain.group == "staff" && plain.size == 1234 && plain.mode == 0o755 && plain.type == 8 && plain.link == "")
        let link = try #require(file("lrwxrwxrwx 1 o g 5 Mar 10 2001 link -> to/x"))
        #expect(link.type == 10 && link.name == "link" && link.link == "to/x")
        let ungrouped = try #require(file("-rw-r--r-- 1 o 99 Mar 10 2001 nogroup"))
        #expect(ungrouped.owner == "o" && ungrouped.group == "o" && ungrouped.size == 99)
        #expect(file("-rw-r--r--+ 1 o g 9999999999 Mar  1 2001 big ")?.name == "big ")
        #expect(file("-rw-r--r-- 1 o g 9999999999 Mar  1 2001 big")?.size == 9_999_999_999)
    }

    @Test func modes() {
        func mode(_ text: String) -> Int? { file("\(text) 1 o g 1 Mar 10 2001 x")?.mode }
        #expect(mode("drwxrwxrwt") == 0o1777 && mode("-rwsr-Sr-T") == 0o7744 && mode("----------") == 0)
        #expect(["p", "c", "d", "b", "-", "l", "s", "z"].map { file("\($0)rw-r--r-- 1 o g 1 Mar 10 2001 x")?.type } == [1, 2, 4, 6, 8, 10, 12, 0])
    }

    @Test func dates() {
        #expect(day("Mar 10 2001") == "2001-03-10 00:00")
        #expect(day("Mar 10 12:34") == "2026-03-10 12:34")
        #expect(day("Dec 31 23:59") == "2025-12-31 23:59")
        #expect(day("Feb 30 2001") == "2001-03-02 00:00")
        #expect(day("Foo 10 2001") == nil && day("Feb x 2001") == nil)
    }

    @Test func otherLines() {
        for (text, name) in [("hello world\r\n", "hello world"), ("total\n", "total"), ("01-02-20 03:04PM <DIR> msdos\r\n", "01-02-20 03:04PM <DIR> msdos")] {
            #expect(read(text).line == .text(name) && read(text).length == text.utf8.count)
        }
        for text in ["total 12\r\n", "\r\n", "\n", "-rw-r--r-- 1 o g 9 Feb 3 2001\n"] { #expect(read(text).line == .nothing && read(text).length == text.utf8.count) }
        #expect(read("no newline").length == 0 && read("").length == 0)
        #expect(read("total 1\nhello\nx\n").line == .text("hello"))
        #expect(read("total 1\nhello\nx\n").length == 14)
    }
}
