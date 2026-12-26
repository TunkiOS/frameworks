import Testing
@testable import UIKitPrivate

@Suite struct TabSidebarTests {
    @Test func tabsComeBeforeGroups() {
        let nodes: [TabSidebar.Node] = [
            .init(id: 0), .init(id: 1, children: [.init(id: 2), .init(id: 3)], actions: 1), .init(id: 4),
        ]
        #expect(TabSidebar.rows(nodes) == [
            .tab(0, level: 0), .tab(4, level: 0), .group(1, level: 0), .tab(2, level: 1), .tab(3, level: 1),
            .action(0, group: 1, level: 1),
        ])
        #expect(TabSidebar.rows([]).isEmpty)
    }

    @Test func collapsedGroupsShowTheirHeader() {
        #expect(TabSidebar.rows([.init(id: 1, children: [.init(id: 2)], actions: 2, collapsed: true)]) == [.group(1, level: 0)])
        #expect(TabSidebar.rows([.init(id: 1, children: [])]) == [.group(1, level: 0)])
    }

    @Test func availability() {
        #expect(TabSidebar.isAvailable(hasTabs: true, onScreen: true, compact: false, tabBarOnly: false))
        #expect(!TabSidebar.isAvailable(hasTabs: false, onScreen: true, compact: false, tabBarOnly: false))
        #expect(!TabSidebar.isAvailable(hasTabs: true, onScreen: false, compact: false, tabBarOnly: false))
        #expect(!TabSidebar.isAvailable(hasTabs: true, onScreen: true, compact: true, tabBarOnly: false))
        #expect(!TabSidebar.isAvailable(hasTabs: true, onScreen: true, compact: false, tabBarOnly: true))
    }
}
