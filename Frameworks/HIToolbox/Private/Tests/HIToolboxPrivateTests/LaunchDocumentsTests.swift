import Testing
import HIToolboxPrivate

// The files a program is started with are named in its environment, paths
// with a colon between them. The variable and its form are this library's own.
@Suite struct LaunchDocumentsTests {
    @Test func theVariableNamesWholePaths() {
        #expect(LaunchDocuments.variable == "CARBON_OPEN_DOCUMENTS")
        #expect(LaunchDocuments.paths(setting: "/a/one.txt:/b/two words.txt", workingDirectory: "/home") == ["/a/one.txt", "/b/two words.txt"])
    }

    @Test func aPathNotFromTheRootIsUnderTheWorkingDirectory() {
        #expect(LaunchDocuments.paths(setting: "notes.txt:sub/more.txt:/whole", workingDirectory: "/home/user")
                == ["/home/user/notes.txt", "/home/user/sub/more.txt", "/whole"])
        #expect(LaunchDocuments.paths(setting: "notes.txt", workingDirectory: "/") == ["/notes.txt"])
        #expect(LaunchDocuments.paths(setting: "notes.txt", workingDirectory: "/home/") == ["/home/notes.txt"])
    }

    @Test func nothingNamedIsNoPaths() {
        #expect(LaunchDocuments.paths(setting: nil, workingDirectory: "/home").isEmpty)
        #expect(LaunchDocuments.paths(setting: "", workingDirectory: "/home").isEmpty)
        #expect(LaunchDocuments.paths(setting: "::", workingDirectory: "/home").isEmpty)
        #expect(LaunchDocuments.paths(setting: ":/a::/b:", workingDirectory: "/home") == ["/a", "/b"])
    }
}
