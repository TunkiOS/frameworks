import Testing
import SharedFileListPrivate

@Suite struct ListKindTests {
    @Test func knownNames() {
        #expect(ListKind(name: "com.apple.LSSharedFileList.RecentDocuments") == .recentDocuments)
        #expect(ListKind(name: "com.apple.LSSharedFileList.RecentApplications") == .recentApplications)
        #expect(ListKind(name: "com.apple.LSSharedFileList.RecentServers") == .recentServers)
        #expect(ListKind(name: "com.apple.LSSharedFileList.FavoriteItems") == .favoriteItems)
        #expect(ListKind(name: "com.apple.LSSharedFileList.FavoriteVolumes") == .favoriteVolumes)
        #expect(ListKind(name: "com.apple.LSSharedFileList.SessionLoginItems") == .sessionLoginItems)
        #expect(ListKind(name: "com.apple.LSSharedFileList.GlobalLoginItems") == .globalLoginItems)
    }

    @Test func otherNames() {
        #expect(ListKind(name: "org.example.list") == .other)
        #expect(ListKind(name: "") == .other)
        #expect(ListKind(name: "com.apple.lssharedfilelist.recentdocuments") == .other)
        #expect(ListKind.other.name == nil)
    }

    @Test func namesRoundTrip() {
        let kinds: [ListKind] = [.recentApplications, .recentDocuments, .recentServers, .favoriteItems,
                                 .favoriteVolumes, .sessionLoginItems, .globalLoginItems]
        for kind in kinds {
            let name = kind.name
            #expect(name != nil)
            #expect(name.map(ListKind.init(name:)) == kind)
        }
    }

    // Observed on macOS 27.0: the three lists of what was used lately answer 10 for their maximum amount, and
    // the favorites, the login items and a list under a made-up name answer nothing.
    @Test func defaultLimits() {
        #expect(ListKind.recentApplications.defaultLimit == 10)
        #expect(ListKind.recentDocuments.defaultLimit == 10)
        #expect(ListKind.recentServers.defaultLimit == 10)
        #expect(ListKind.favoriteItems.defaultLimit == nil)
        #expect(ListKind.favoriteVolumes.defaultLimit == nil)
        #expect(ListKind.sessionLoginItems.defaultLimit == nil)
        #expect(ListKind.globalLoginItems.defaultLimit == nil)
        #expect(ListKind.other.defaultLimit == nil)
    }

    @Test func statusNumbers() {
        #expect(Status.done.rawValue == 0)
        #expect(Status.badArgument.rawValue == -50)
    }
}
