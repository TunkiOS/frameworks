import Testing
import SharedFileListPrivate

@Suite struct DisplayNameTests {
    @Test func filePaths() {
        #expect(DisplayName.fallback(forAddress: "file:///Users/someone/Notes.txt") == "Notes.txt")
        #expect(DisplayName.fallback(forAddress: "file:///Applications/Editor.app/") == "Editor.app")
        #expect(DisplayName.fallback(forAddress: "/tmp/plain") == "plain")
    }

    @Test func escapes() {
        #expect(DisplayName.fallback(forAddress: "file:///a/My%20File.txt") == "My File.txt")
        #expect(DisplayName.fallback(forAddress: "file:///a/caf%C3%A9") == "café")
        #expect(DisplayName.fallback(forAddress: "file:///a/100%") == "100%")
        #expect(DisplayName.fallback(forAddress: "file:///a/x%zz") == "x%zz")
        #expect(DisplayName.fallback(forAddress: "file:///a/x%+1") == "x%+1")
        #expect(DisplayName.fallback(forAddress: "file:///a/%4a%4B") == "JK")
    }

    @Test func servers() {
        #expect(DisplayName.fallback(forAddress: "smb://server.example") == "server.example")
        #expect(DisplayName.fallback(forAddress: "smb://server.example/") == "server.example")
        #expect(DisplayName.fallback(forAddress: "afp://user@server.example/share") == "share")
        #expect(DisplayName.fallback(forAddress: "https://example.org/a/b?c=d#e") == "b")
        #expect(DisplayName.fallback(forAddress: "https://user:secret@example.org") == "example.org")
    }

    @Test func oddAddresses() {
        #expect(DisplayName.fallback(forAddress: "") == "")
        #expect(DisplayName.fallback(forAddress: "file:///") == "file:///")
        #expect(DisplayName.fallback(forAddress: "mailto:someone") == "someone")
    }
}
