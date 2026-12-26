import Testing
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

/// Section insets measured on Mac Catalyst 27 in lists of three sections.
struct ListSectionMetricsTests {
    func metrics(_ appearance: ListSectionMetrics.Appearance, _ section: Int, width: CGFloat = 320, header: Bool = false,
                 footer: Bool = false) -> ListSectionMetrics.Metrics {
        ListSectionMetrics.metrics(appearance, section: section, sectionCount: 3, width: width, hasHeader: header, hasFooter: footer)
    }

    @Test func groupedSectionsAreSpacedApart() {
        #expect([0, 1, 2].map { metrics(.grouped, $0).top } == [35, 17.5, 17.5])
        #expect([0, 1, 2].map { metrics(.grouped, $0).bottom } == [17.5, 17.5, 20])
        #expect(metrics(.grouped, 0).leading == 0 && !metrics(.grouped, 0).pinsBoundaryItems)
    }

    @Test func headersAndFootersTakeTheSpaceAboveAndBelow() {
        #expect(metrics(.grouped, 1, header: true).top == 0 && metrics(.grouped, 1, header: true).bottom == 17.5)
        #expect(metrics(.grouped, 2, footer: true).bottom == 0 && metrics(.grouped, 2, footer: true).top == 17.5)
        #expect(metrics(.sidebar, 0, footer: true).bottom == 0 && metrics(.sidebar, 0).bottom == 10)
    }

    @Test func insetGroupedSidesWidenPast402Points() {
        #expect(metrics(.insetGrouped, 0, width: 402).leading == 16)
        #expect(metrics(.insetGrouped, 0, width: 402.5).leading == 20 && metrics(.insetGrouped, 0, width: 700).trailing == 20)
    }

    @Test func plainListsPinTheirHeaders() {
        let plain = metrics(.plain, 1, header: true)
        #expect(plain.top == 0 && plain.boundaryEstimate == 28 && plain.pinsBoundaryItems && !plain.boundaryItemsFollowInsets)
        let sidebar = metrics(.sidebarPlain, 0)
        #expect(sidebar.leading == ListSectionMetrics.sidebarInset && sidebar.pinsBoundaryItems)
    }

    @Test(arguments: [(ListSectionMetrics.Appearance.plain, 22), (.grouped, 0), (.insetGrouped, 0), (.sidebar, 0), (.sidebarPlain, 0)] as [(ListSectionMetrics.Appearance, CGFloat)])
    func onlyPlainListsLeaveSpaceAboveHeaders(_ appearance: ListSectionMetrics.Appearance, _ space: CGFloat) {
        #expect(ListSectionMetrics.headerTopPadding(appearance) == space)
    }
}
