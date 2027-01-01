import Foundation
import Testing
@testable import UIKitPrivate

/// The heights are those of the system's navigation bar on Mac Catalyst 27.0, with the content's top measured from
/// the bar's top edge.
@Suite struct NavigationBarExpansionTests {
    @Test func automaticTitlesFollowTheItemBelow() {
        func large(_ modes: LargeTitleMode...) -> Bool { LargeTitleMode.showsLargeTitle(modes: modes) }
        #expect(large(.automatic) && large(.always) && !large(.never) && !large(.inline))
        #expect(large(.always, .automatic) && !large(.never, .automatic) && large(.never, .always))
        #expect(large(.inline, .automatic))
        #expect(!large(.never, .inline, .automatic))
        #expect(!LargeTitleMode.showsLargeTitle(modes: []))
    }

    @Test func placementsForAWidth() {
        #expect(NavigationSearchPlacement.automatic.resolved(compact: false) == .integrated)
        #expect(NavigationSearchPlacement.automatic.resolved(compact: true) == .stacked)
        #expect(NavigationSearchPlacement.stacked.resolved(compact: false) == .stacked)
        #expect(NavigationSearchPlacement.integratedButton.resolved(compact: true) == .integratedButton)
        #expect(NavigationSearchPlacement.integrated.resolved(compact: true) == .integrated)
        #expect(NavigationSearchPlacement.integratedCentered.resolved(compact: true) == .stacked)
    }

    @Test func restingHeights() {
        #expect(NavigationBarExpansion().atRest.height == 54)
        #expect(NavigationBarExpansion(title: 52).atRest.height == 106)
        #expect(NavigationBarExpansion(prompt: 34, title: 52).atRest.height == 140)
        #expect(NavigationBarExpansion(title: 52, search: 54).atRest.height == 160)
        #expect(NavigationBarExpansion(search: 54).atRest.height == 108)
        #expect(NavigationBarExpansion(search: 54, searchOnly: true).atRest.height == 54)
    }

    @Test func titleHeights() {
        // Measured with fonts of these sizes; the two between 40 and 44 points are a point more on the system.
        for (size, height) in [(20, 52), (34, 52), (36, 52), (48, 62), (60, 74), (80, 94)] as [(CGFloat, CGFloat)] {
            #expect(NavigationBarExpansion.titleHeight(fontSize: size, hasSubtitle: false) == height)
        }
        #expect(NavigationBarExpansion.titleHeight(fontSize: 34, hasSubtitle: true) == 72)
        #expect(NavigationBarExpansion.titleHeight(fontSize: 60, hasSubtitle: true) == 94)
    }

    @Test func largeTitleCollapses() {
        let bar = NavigationBarExpansion(title: 52)
        for (top, height) in [(200, 106), (106, 106), (55, 106), (54, 54), (0, 54), (-300, 54)] as [(CGFloat, CGFloat)] {
            #expect(bar.shown(contentTop: top).height == height)
        }
        // A search bar that stays moves the place where the title goes.
        let searching = NavigationBarExpansion(title: 52, search: 54)
        #expect(searching.shown(contentTop: 119).height == 160)
        #expect(searching.shown(contentTop: 106).height == 108)
    }

    @Test func hidingSearchBarStartsHidden() {
        let bar = NavigationBarExpansion(title: 52, search: 54, hidesSearch: true)
        #expect(bar.atRest.height == 106)
        #expect(bar.shown(contentTop: 106).height == 106)
        #expect(bar.shown(contentTop: 126) == .init(row: 54, title: 52, search: 20))
        #expect(bar.shown(contentTop: 300).height == 160)
        #expect(bar.shown(contentTop: 0).height == 54)
        #expect(NavigationBarExpansion(search: 54, hidesSearch: true).shown(contentTop: 300).height == 108)
    }

    @Test func settlesOnAWholeState() {
        let bar = NavigationBarExpansion(title: 52, search: 54, hidesSearch: true)
        #expect(bar.restingTop(60) == 54 && bar.restingTop(100) == 106)
        #expect(bar.restingTop(110) == 106 && bar.restingTop(150) == 160)
        #expect(bar.restingTop(20) == 20 && bar.restingTop(200) == 200 && bar.restingTop(54) == 54)
        #expect(NavigationBarExpansion().restingTop(60) == 60)
    }
}
