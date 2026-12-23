import QTKitPrivate
import Testing

/// The numbers here were observed by calling the system's QTKit on macOS 27.0.1.
@Suite struct ControlTests {
    private func rect(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> MovieRect { MovieRect(x: x, y: y, width: width, height: height) }

    private func isClose(_ rect: MovieRect??, _ x: Double, _ y: Double, _ width: Double, _ height: Double) -> Bool {
        guard case .some(.some(let rect)) = rect else { return false }
        return zip([rect.x, rect.y, rect.width, rect.height], [x, y, width, height]).allSatisfy { abs($0 - $1) < 1e-3 }
    }

    @Test func valuesStayOnTheScale() {
        var scale = ControlScale()
        scale.set(5)
        #expect(scale.value == 0)
        scale.setMaximum(10)
        for (new, value) in [(4.5, 4.5), (20, 10), (-3, 0), (.nan, 10)] {
            scale.set(new)
            #expect(scale.value == value)
        }
        scale.setMinimum(15)
        #expect(scale.value == 15 && scale.maximum == 10)
        scale.setMinimum(0)
        #expect(scale.value == 10)
        scale.setMaximum(2)
        scale.setMaximum(10)
        #expect(scale.value == 2)
        #expect(abs(scale.keyStep - 0.909091) < 1e-6)
    }

    @Test func sliderGeometry() {
        let scale = ControlScale(value: 0, minimum: 0, maximum: 10), frame = rect(0, 0, 200, 20), track = ControlTrack.slider
        #expect([0, 5, 10].map { track.knob(at: $0, on: scale, in: frame) } == [rect(0, 2, 10, 10), rect(95, 2, 10, 10), rect(190, 2, 10, 10)])
        #expect(track.point(at: 5, on: scale, in: frame) == (100, 7))
        #expect(track.clickArea(in: frame) == rect(5, 4, 190, 6))
        #expect(abs(track.value(atX: -5, on: scale, in: frame) + 0.526316) < 1e-6)
        #expect(track.value(atX: 100, on: scale, in: frame) == 5)
        #expect(track.value(atX: 50, on: scale, in: rect(5, 7, 10, 10)) == .infinity)
    }

    @Test func timelineGeometry() {
        let scale = ControlScale(value: 1, minimum: 1, maximum: 3), frame = rect(0, 0, 200, 20), track = ControlTrack.timeline
        #expect([0, 5].map { track.knob(at: $0, on: scale, in: frame) } == [rect(0, 3, 8, 8), rect(192, 3, 8, 8)])
        #expect([0, 5].map { track.point(at: $0, on: scale, in: frame).x } == [-92, 388])
        #expect(track.clickArea(in: frame) == rect(4, 2, 192, 10))
        #expect(track.value(atX: 100, on: scale, in: frame) == 2)
    }

    @Test func groupsShareTheirWidth() {
        func item(_ low: Double, _ high: Double, _ short: Double = 0, _ tall: Double = .infinity, hidden: Bool = false) -> GroupLayout.Item {
            GroupLayout.Item(minimum: MovieSize(width: low, height: short), maximum: MovieSize(width: high, height: tall), isHidden: hidden)
        }
        func widths(_ items: [GroupLayout.Item], _ width: Double) -> [Double] {
            GroupLayout.frames(of: items, in: MovieSize(width: width, height: 20)).map(\.width)
        }
        var items = [item(10, .infinity), item(20, 40), item(30, 30, 5, 12)]
        #expect(widths(items, 300) == [230, 40, 30] && widths(items, 100) == [30, 40, 30] && widths(items, 40) == [10, 20, 30])
        #expect(GroupLayout.frames(of: items, in: MovieSize(width: 300, height: 30))[2] == rect(270, 9, 30, 12))
        #expect(GroupLayout.minimumSize(of: items) == MovieSize(width: 60, height: 5))
        #expect(GroupLayout.maximumSize(of: items) == MovieSize(width: .infinity, height: 12))
        items[1].isHidden = true
        #expect(GroupLayout.minimumSize(of: items).width == 40)
        #expect(widths([item(0, .infinity), item(0, .infinity)], 101) == [50, 50])
        #expect(widths([item(50, .infinity), item(0, .infinity)], 100) == [75, 25])
        #expect(widths([item(10, 100), item(10, 30)], 100) == [70, 30])
        #expect(widths([item(10, 20), item(10, 30)], 100) == [20, 30])
        #expect(GroupLayout.frames(of: [item(10, 30, 30)], in: MovieSize(width: 30, height: 21))[0].y == -4.5)
        #expect(GroupLayout.minimumSize(of: []) == MovieSize(width: 0, height: -.infinity))
        #expect(GroupLayout.maximumSize(of: []) == MovieSize(width: 0, height: .infinity))
    }

    @Test func widgetMeasurements() {
        let frame = rect(10, 20, 200, 60)
        #expect(isClose(ControlWidget.background().contentBounds(in: frame), 13.34314575, 23.34314575, 193.3137085, 53.31370850))
        #expect(isClose(ControlWidget.popUpBackground().contentBounds(in: frame), 14.22182541, 24.22182541, 191.5563492, 51.55634919))
        #expect(isClose(ControlWidget.button.contentBounds(in: frame), 12.17157288, 22.17157288, 195.6568542, 55.65685425))
        #expect(isClose(ControlWidget.container(roundsLeft: true).contentBounds(in: frame), 17, 21, 192, 11))
        #expect(ControlWidget.button.contentBounds(in: rect(10, 20, 4, 4)) == .some(nil))
        #expect(ControlWidget.sliderThumb.contentBounds(in: frame) == .none)
        #expect([ControlWidget.background(), .popUpBackground(), .button, .background(radius: 12)].map { $0.minimumSize(in: frame)?.width } == [17, 23, 9, 25])
        #expect(ControlWidget.button.extent(in: frame) == rect(10, 19, 200, 61))
        #expect(ControlWidget.sliderThumb.bounds(in: frame) == rect(105, 45, 10, 10) && ControlWidget.sliderThumb.extent(in: frame) == rect(104, 45, 12, 12))
        let slider = ControlWidget.slider(fraction: 0.25)
        #expect(slider.bounds(in: frame) == rect(10, 20, 200, 10) && slider.extent(in: frame) == rect(10, 24, 200, 6))
        #expect(slider.thumbBounds(in: frame) == rect(57.5, 22, 10, 10) && slider.trackBounds(in: frame) == rect(15, 24, 190, 6))
        #expect(ControlWidget.slider(fraction: 2).thumbBounds(in: frame) == rect(200, 22, 10, 10))
        let vertical = ControlWidget.slider(fraction: 0.25, isVertical: true), tall = rect(10, 20, 10, 100)
        #expect(vertical.thumbBounds(in: tall) == rect(11, 43, 8, 8) && vertical.trackBounds(in: tall) == rect(10, 24, 10, 92) && vertical.extent(in: tall) == tall)
        #expect(ControlWidget.container().maximumSize(in: frame) == MovieSize(width: .infinity, height: 13))
    }

    @Test func partsAtPoints() {
        let frame = rect(10, 20, 200, 60), slider = ControlWidget.slider(fraction: 0.25)
        #expect([(9.0, 27.0), (11, 27), (60, 27), (100, 27), (60, 22.5)].map { slider.part(atX: $0.0, y: $0.1, in: frame).rawValue } == [-1, 3, 2, 4, -1])
        #expect(ControlWidget.slider(fraction: nil).part(atX: 60, y: 27, in: frame) == .body)
        #expect([(60.0, 50.0), (10, 20), (110, 50), (209, 79), (110, 21)].map { ControlWidget.background().part(atX: $0.0, y: $0.1, in: frame).rawValue } == [1, -1, 1, -1, 0])
        #expect(ControlWidget.sliderThumb.part(atX: 110, y: 50, in: frame) == .body && ControlWidget.sliderThumb.part(atX: 105.5, y: 45.5, in: frame) == .nothing)
    }

    @Test func timeComponents() {
        func parts(_ components: TimeComponents) -> [Int64] { [components.days, components.hours, components.minutes, components.seconds] }
        #expect(parts(TimeComponents.split(90061.75).components) == [1, 1, 1, 1] && TimeComponents.split(90061.75).fraction == 0.75)
        #expect(parts(TimeComponents.split(-3661.25).components) == [0, -1, -1, -1] && TimeComponents.split(-3661.25).fraction == -0.25)
        #expect(parts(TimeComponents.split(1e12).components) == [11_574_074, 1, 46, 40])
        #expect(parts(TimeComponents.split(.infinity).components) == Array(repeating: .min, count: 4) && TimeComponents.split(.nan).fraction.isNaN)
        #expect(parts(TimeComponents.split(3_661_250, scale: 1000).components) == [0, 1, 1, 1] && TimeComponents.split(3_661_250, scale: 1000).units == 250)
        #expect(TimeComponents.split(5, scale: 0).units == 0)
    }
}
