import CoreMotionPrivate
import Foundation
import Testing

private func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-5) -> Bool { abs(a - b) <= tolerance }
private func near(_ a: Vector, _ b: Vector, _ tolerance: Double = 1e-5) -> Bool { near(a.x, b.x, tolerance) && near(a.y, b.y, tolerance) && near(a.z, b.z, tolerance) }

/// The numbers were observed on macOS 27.0.
@Test func attitudes() {
    let first = Attitude(x: 0.1, y: 0.2, z: 0.3, w: 0.927362), second = Attitude(x: 0.5, y: -0.1, z: 0.2, w: 0.83666)
    #expect(near(first.roll, 0.332655) && near(first.pitch, 0.310435) && near(first.yaw, 0.57322))
    #expect(near(second.roll, -0.653206) && near(second.pitch, 0.921749) && near(second.yaw, 0.802554))
    #expect(near(first.matrix[0][1], 0.59642) && near(first.matrix[0][2], -0.31094) && near(first.matrix[2][0], 0.43094))
    let change = first.relative(to: second)
    #expect(near(Vector(change.x, change.y, change.z), Vector(-0.310015, 0.390068, -0.044474)) && near(change.w, 0.865887))
    #expect(near(first.gravity, Vector(0.310945, -0.305472, -0.9)))
    let long = Attitude(x: 2, y: 0, z: 0, w: 2)
    #expect(long.matrix[1][1] == -7 && near(long.pitch, .pi / 2) && near(long.roll, -.pi))
    let made = Attitude(roll: 0.3, pitch: -0.4, yaw: 1.2)
    #expect(near(made.roll, 0.3) && near(made.pitch, -0.4) && near(made.yaw, 1.2))
}

@Test func frames() {
    #expect(ReferenceFrames.available(accelerometer: false, gyroscope: true, magnetometer: true) == [])
    #expect(ReferenceFrames.available(accelerometer: true, gyroscope: false, magnetometer: false) == .arbitrary)
    #expect(ReferenceFrames.available(accelerometer: true, gyroscope: true, magnetometer: true).rawValue == 7)
}

@Test func restingAndTilting() {
    var fusion = MotionFusion(frame: .arbitrary)
    #expect(!fusion.isReady && fusion.heading == -1)
    fusion.add(acceleration: Vector(0, 0, -1), at: 0)
    #expect(fusion.isReady && fusion.attitude == .identity && near(fusion.userAcceleration, .zero))
    // Without a gyroscope the attitude follows the accelerometer.
    let tilted = Attitude(roll: 0.5, pitch: 0.2, yaw: 0).gravity
    for step in 1...200 { fusion.add(acceleration: tilted, at: Double(step) / 100) }
    #expect(near(fusion.attitude.gravity, tilted, 1e-3) && near(fusion.attitude.roll, 0.5, 1e-2))
    // A push is the user's, and gravity stays.
    fusion.add(acceleration: Vector(tilted.x + 1, tilted.y, tilted.z), at: 2.01)
    #expect(near(fusion.userAcceleration.x, 1, 1e-2) && near(fusion.attitude.gravity, tilted, 1e-2))
}

@Test func turnedOver() {
    var fusion = MotionFusion(frame: .arbitrary)
    fusion.add(acceleration: Vector(0, 0, -1), at: 0)
    for step in 1...400 { fusion.add(acceleration: Vector(0, 0, 1), at: Double(step) / 100) }
    #expect(near(fusion.attitude.gravity, Vector(0, 0, 1), 1e-2))
}

@Test func turning() {
    var fusion = MotionFusion(frame: .arbitrary)
    fusion.add(acceleration: Vector(0, 0, -1), at: 0)
    fusion.add(rotationRate: Vector(0, 0, 1), at: 0)
    for step in 1...100 {
        fusion.add(rotationRate: Vector(0, 0, 1), at: Double(step) / 100)
        fusion.add(acceleration: Vector(0, 0, -1), at: Double(step) / 100)
    }
    #expect(near(fusion.attitude.yaw, 1, 1e-6) && near(fusion.attitude.pitch, 0) && fusion.rotationRate == Vector(0, 0, 1))
    // A pause says nothing.
    fusion.add(rotationRate: Vector(0, 0, 1), at: 5)
    #expect(near(fusion.attitude.yaw, 1, 1e-6))
}

@Test func north() {
    var fusion = MotionFusion(frame: .magneticNorth)
    fusion.add(acceleration: Vector(0, 0, -1), at: 0)
    // The top points north, and north is also down into the earth.
    fusion.add(magneticField: Vector(0, 20, -40), at: 0)
    #expect(near(fusion.heading, 0) || near(fusion.heading, 360))
    #expect(near(fusion.attitude.yaw, -.pi / 2))
    // North on the left: the top points east.
    var east = MotionFusion(frame: .magneticNorth)
    east.add(acceleration: Vector(0, 0, -1), at: 0)
    east.add(magneticField: Vector(-20, 0, -40), at: 0)
    #expect(near(east.heading, 90))
    // The corrected frame stays where it was first.
    var corrected = MotionFusion(frame: .arbitraryCorrected)
    corrected.add(acceleration: Vector(0, 0, -1), at: 0)
    corrected.add(magneticField: Vector(0, 20, -40), at: 0)
    #expect(near(corrected.attitude.yaw, 0) && corrected.heading == -1)
    for step in 1...500 { corrected.add(magneticField: Vector(20, 0, -40), at: Double(step) / 100) }
    #expect(near(corrected.attitude.yaw, .pi / 2, 1e-2))
}

@Test func sensors() {
    #expect(MotionStream.deviceMotion.sensors(among: [.gyroscope], frame: .arbitrary).isEmpty)
    #expect(MotionStream.deviceMotion.sensors(among: [.accelerometer, .gyroscope, .pressure], frame: .arbitrary) == [.accelerometer, .gyroscope])
    #expect(MotionStream.altitude.sensors(among: [.pressure], frame: .arbitrary) == [.pressure])
    #expect(MotionStream.interval(0) == 0.01 && MotionStream.interval(-1) == 0.01 && MotionStream.interval(.nan) == 0.01 && MotionStream.interval(2) == 2)
    #expect(near(SensorUnits.gravities(Vector(0, 0, 9.80665)), Vector(0, 0, -1)))
}

@Test func pacing() {
    func count(_ interval: Double, every step: Double, for seconds: Double) -> Int {
        var pacer = Pacer(interval: interval)
        return stride(from: 0, to: seconds, by: step).reduce(0) { sum, time in
            let isDue = pacer.isDue(at: time)
            return sum + (isDue ? 1 : 0)
        }
    }
    #expect(count(0.1, every: 0.01, for: 10) >= 98 && count(0.1, every: 0.01, for: 10) <= 105)
    #expect(count(0.1, every: 0.1, for: 9.95) == 100 && count(0.01, every: 0.1, for: 9.95) == 100)
}

@Test func altitudes() {
    var barometer = Barometer()
    let start = barometer.relativeAltitude(pressure: 1013.25), higher = barometer.relativeAltitude(pressure: 1001.2), none = barometer.relativeAltitude(pressure: 0)
    #expect(start == 0 && near(higher, 100, 1.5) && none == 0)
}

@Test func activities() {
    #expect(ActivityKind(archived: 0).isUnknown && ActivityKind(archived: 2).isStationary && ActivityKind(archived: 8).isRunning)
    #expect(ActivityKind(archived: 10).isAutomotive && ActivityKind(archived: 10).isStationary && ActivityKind(archived: 3) == ActivityKind(archived: 7))
}
