import Foundation
import Testing
@testable import UIKitPrivate

/// Places to scroll a section to, as observed with 12 groups 150 points wide and 10 apart, 12 points in from the sides of a view
/// 390 points wide, on Mac Catalyst 27.0.
@Suite struct SectionScrollRoomTests {
    func room(_ behavior: CompositionalOrthogonalScrolling) -> SectionScrollRoom {
        SectionScrollRoom(behavior: behavior, start: 12, length: 366,
                          groups: (0..<12).map { .init(start: 12 + CGFloat($0) * 160, end: 162 + CGFloat($0) * 160) })
    }

    @Test func anOffsetSetMovesToAStop() {
        let set: [CGFloat] = [0, 100, 250, 800, 900]
        #expect(set.map(room(.continuousGroupLeadingBoundary).settled) == [12, 172, 172, 812, 972])
        #expect(set.map(room(.groupPaging).settled) == [12, 172, 172, 812, 972])
        #expect(set.map(room(.groupPagingCentered).settled) == [64, 64, 224, 864, 864])
        #expect(set.map(room(.paging).settled) == [12, 12, 378, 744, 744])
        #expect(set.dropFirst().map(room(.continuous).settled) == [100, 250, 800, 900])
    }

    @Test func theRange() {
        #expect(room(.continuous).range == 12...1556)
        #expect(room(.paging).range == 12...1556)
        #expect(room(.groupPagingCentered).range == -96...1664)
        #expect(SectionScrollRoom(behavior: .continuous, start: 12, length: 366, groups: []).range == 12...12)
    }

    @Test func itemsAtPlaces() {
        func offsets(_ behavior: CompositionalOrthogonalScrolling, _ place: SectionScrollRoom.Place) -> [CGFloat] {
            let room = room(behavior)
            return [5, 11, 0, 1, 4].map { (item: Int) in
                room.offset(showing: room.groups[item].start, room.groups[item].end, at: place, from: 12)
            }
        }
        #expect(offsets(.continuous, .start) == [812, 1556, 12, 172, 652])
        #expect(offsets(.continuous, .center) == [704, 1556, 12, 64, 544])
        #expect(offsets(.continuous, .end) == [596, 1556, 12, 12, 436])
        for behavior in [CompositionalOrthogonalScrolling.groupPaging, .continuousGroupLeadingBoundary] {
            #expect(offsets(behavior, .start) == [812, 1556, 12, 172, 652])
            #expect(offsets(behavior, .center) == [652, 1556, 12, 12, 492])
            #expect(offsets(behavior, .end) == [652, 1556, 12, 12, 492])
            #expect(offsets(behavior, .nearest) == [652, 1556, 12, 12, 492])
        }
        for place in [SectionScrollRoom.Place.start, .center, .end] {
            #expect(offsets(.groupPagingCentered, place) == [704, 1664, -96, 64, 544])
        }
        #expect(offsets(.paging, .start) == [744, 1476, 12, 12, 378])
        #expect(offsets(.paging, .end) == [744, 1556, 12, 12, 744])
    }

    /// Apple documents that paging sections stop at a page or group and others where the finger leaves them.
    @Test func dragsTurnOnePage() {
        let paging = room(.groupPaging)
        #expect(paging.end(ofDragFrom: 12, at: 60, glidingTo: 900, velocity: 2) == 172)
        #expect(paging.end(ofDragFrom: 12, at: 60, glidingTo: 60, velocity: 0) == 12)
        #expect(paging.end(ofDragFrom: 172, at: 100, glidingTo: 20, velocity: -1) == 12)
        #expect(paging.end(ofDragFrom: 12, at: 500, glidingTo: 900, velocity: 2) == 172)
        #expect(room(.paging).end(ofDragFrom: 12, at: 200, glidingTo: 200, velocity: 0) == 378)
        #expect(room(.paging).end(ofDragFrom: 1476, at: 1540, glidingTo: 1556, velocity: 1) == 1556)
        #expect(room(.groupPagingCentered).end(ofDragFrom: -96, at: -60, glidingTo: 0, velocity: 1) == 64)
        #expect(room(.continuousGroupLeadingBoundary).end(ofDragFrom: 12, at: 60, glidingTo: 900, velocity: 2) == 972)
        #expect(room(.continuous).end(ofDragFrom: 12, at: 60, glidingTo: 900, velocity: 2) == 900)
    }
}
