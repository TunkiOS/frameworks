import CoreMotion
import Foundation

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}
func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-5) -> Bool { abs(a - b) <= tolerance }

/// What an archive has, which is written as if it were of another class.
final class Values: NSObject, NSCoding {
    let values: [String: Any]
    init(_ values: [String: Any]) { self.values = values }
    init?(coder: NSCoder) { nil }
    func encode(with coder: NSCoder) {
        for (key, value) in values {
            // An NSNumber can be cast to either type, but is an object in the archive.
            if type(of: value) == Int.self {
                coder.encode(value as! Int, forKey: key)
            } else if type(of: value) == Double.self {
                coder.encode(value as! Double, forKey: key)
            } else {
                coder.encode(value, forKey: key)
            }
        }
    }
}
/// Reads an object from an archive with these values.
func make<Item: NSObject & NSSecureCoding>(_ type: Item.Type, _ prefix: String, _ values: [String: Any]) -> Item {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName(NSStringFromClass(type), for: Values.self)
    archiver.encode(Values(Dictionary(uniqueKeysWithValues: values.map { (prefix + $0.key, $0.value) })), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: archiver.encodedData)!
}
/// Numbers that an archive has as objects.
func objects(_ values: [String: Double]) -> [String: Any] { values.mapValues { NSNumber(value: $0) } }
/// The names of the values in an object's archive.
func keys(_ object: NSObject & NSSecureCoding) throws -> Set<String> {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let list = try PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any]
    return Set(((list["$objects"] as! [Any])[1] as! [String: Any]).keys)
}

func data() throws {
    // Attitudes.
    func attitude(_ x: Double, _ y: Double, _ z: Double, _ w: Double) -> CMAttitude {
        make(CMAttitude.self, "kCMAttitudeCodingKey", ["QX": x, "QY": y, "QZ": z, "QW": w])
    }
    let first = attitude(0.1, 0.2, 0.3, 0.927362), second = attitude(0.5, -0.1, 0.2, 0.83666)
    check(near(first.roll, 0.332655) && near(first.pitch, 0.310435) && near(first.yaw, 0.57322), "angles")
    check(near(first.rotationMatrix.m12, 0.59642) && near(first.rotationMatrix.m21, -0.51642) && near(first.rotationMatrix.m31, 0.43094), "matrices")
    let copy = first.copy() as! CMAttitude
    check(copy == first && copy != second, "copies")
    copy.multiply(byInverseOf: second)
    check(near(copy.quaternion.x, -0.310015) && near(copy.quaternion.w, 0.865887) && near(first.quaternion.x, 0.1), "changes")
    check(first.description == "CMAttitude Pitch: 17.786587, Roll: 19.059735, Yaw: 32.843112\n", "descriptions")

    // Device motion.
    let motionPrefix = "kCMDeviceMotionCodingKey"
    let motion = make(CMDeviceMotion.self, motionPrefix, [
        "QuaternionX": 0.1, "QuaternionY": 0.2, "QuaternionZ": 0.3, "QuaternionW": 0.927362, "UserAccelerationX": 1.0, "RotationRateY": 2.0, "MagneticFieldZ": 3.0,
        "MagneticFieldCalibrationLevel": 1,
        "Heading": 45.0, "SensorLocation": 2,
    ])
    check(near(motion.gravity.x, 0.310945) && near(motion.gravity.y, -0.305472) && near(motion.gravity.z, -0.9) && motion.attitude == first, "device motion")
    check(motion.userAcceleration.x == 1 && motion.rotationRate.y == 2 && motion.magneticField.field.z == 3 && motion.heading == 45, "device motion")
    check(motion.sensorLocation == .headphoneRight && motion.copy() as? CMDeviceMotion == motion, "device motion")
    for (level, accuracy) in [(-1, -1), (0, -1), (1, 0), (2, 0), (3, 1), (4, 1)] as [(Int, Int32)] {
        let field = make(CMDeviceMotion.self, motionPrefix, ["MagneticFieldCalibrationLevel": level, "MagneticFieldX": 5.0]).magneticField
        check(field.accuracy.rawValue == accuracy && field.field.x == (level == 0 ? 0 : 5), "calibration")
    }

    // Archives.
    let acceleration = make(CMAccelerometerData.self, "kCMAccelerationCodingKey", ["X": 1.0, "Y": 2.0, "Z": 3.0])
    let time: Set = ["$class", "kCMLogItemCodingKeyTimestamp", "kCMLogItemCodingKeyContinuousTimestamp"]
    let accelerationKeys = try keys(acceleration), attitudeKeys = try keys(first)
    check(accelerationKeys == time.union(["kCMAccelerationCodingKeyX", "kCMAccelerationCodingKeyY", "kCMAccelerationCodingKeyZ"]), "archives")
    check(attitudeKeys == ["$class", "kCMAttitudeCodingKeyQX", "kCMAttitudeCodingKeyQY", "kCMAttitudeCodingKeyQZ", "kCMAttitudeCodingKeyQW"], "archives")
    check(acceleration.acceleration.y == 2 && acceleration.description == "x 1.000000 y 2.000000 z 3.000000 @ 0.000000", "accelerations")
    let accelerationCopy = acceleration.copy() as! CMAccelerometerData
    check(accelerationCopy.acceleration.z == 3 && accelerationCopy != acceleration, "copies")
    let coded = try NSKeyedArchiver.archivedData(withRootObject: motion, requiringSecureCoding: true)
    let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: CMDeviceMotion.self, from: coded)
    check(decoded == motion, "archives")
    check(make(CMGyroData.self, "kCMRotationRateCodingKey", ["Z": 3.0]).rotationRate.z == 3, "rotation rates")
    check(make(CMRotationRateData.self, "", ["rotation_x": 4.0]).rotationRate.x == 4, "rotation rates")
    let recorded = make(CMRecordedRotationRateData.self, "", ["rotation_x": 4.0, "timestamp": 5.0, "startDate": 6.0])
    check(recorded.rotationRate.x == 4 && recorded.timestamp == 5 && recorded.startDate.timeIntervalSinceReferenceDate == 6, "recordings")

    // Activities.
    func kinds(_ type: Int) -> [Bool] {
        let activity = make(CMMotionActivity.self, "kCMMotionActivityCodingKey", ["Type": type, "Confidence": 2, "StartTime": 100.0])
        check(activity.confidence == .high && activity.startDate.timeIntervalSinceReferenceDate == 100, "activities")
        return [activity.unknown, activity.stationary, activity.walking, activity.running, activity.automotive]
    }
    check(kinds(0) == [true, false, false, false, false] && kinds(2) == [false, true, false, false, false] && kinds(4) == [false, false, true, false, false], "activities")
    check(kinds(8) == [false, false, false, true, false] && kinds(10) == [false, true, false, false, true] && kinds(3) == kinds(9), "activities")

    // Steps and distances.
    let steps = make(CMPedometerData.self, "kCMPedometerDataCodingKey", objects(["NumberOfSteps": 1, "Distance": 2, "FloorAscended": 3, "FloorDescended": 4, "Pace": 5, "CurrentCadence": 6, "ActiveTime": 7]))
    check(steps.numberOfSteps == 1 && steps.distance == 2 && steps.floorsAscended == 3 && steps.currentPace == 5 && steps.averageActivePace == 3.5, "steps")
    let event = make(CMPedometerEvent.self, "kCMPedometerEventKey", ["EventDate": Date(timeIntervalSinceReferenceDate: 1), "EventType": 1])
    check(event.type == .resume && event.date.timeIntervalSinceReferenceDate == 1, "steps")
    let distance = make(CMOdometerData.self, "kCMOdometerDataCodingKey", objects([
        "Distance": 1, "Accuracy": 4, "RawSpeed": 6, "GPSSpeedAccuracy": 8, "TimestampGPS": 9, "GroundAltitudeUncertainty": 11, "DeltaGroundAltitude": 16,
    ]).merging(["OriginDevice": 2]) { $1 })
    check(distance.deltaDistance == 1 && distance.deltaDistanceAccuracy == 4 && distance.speed == 6 && distance.speedAccuracy == 8, "distances")
    check(distance.gpsDate.timeIntervalSinceReferenceDate == 9 && distance.verticalAccuracy == 11 && distance.deltaAltitude == 16 && distance.originDevice == .remote, "distances")
    let unknown = CMOdometerData()
    check(unknown.deltaDistance == 0 && unknown.speed == -1 && unknown.deltaDistanceAccuracy == -1 && unknown.verticalAccuracy == -1, "distances")
    check(CMErrorDomain == "CMErrorDomain" && !CMPedometer.isStepCountingAvailable(), "constants")
}

/// The manager, which Swift can't name on macOS, although the library has it.
@objc protocol Manager {
    var accelerometerUpdateInterval: Double { get set }
    var magnetometerUpdateInterval: Double { get set }
    var deviceMotionUpdateInterval: Double { get set }
    var isAccelerometerAvailable: Bool { get }
    var isGyroAvailable: Bool { get }
    var isMagnetometerAvailable: Bool { get }
    var isDeviceMotionAvailable: Bool { get }
    var isAccelerometerActive: Bool { get }
    var isMagnetometerActive: Bool { get }
    var isDeviceMotionActive: Bool { get }
    var attitudeReferenceFrame: UInt { get }
    var accelerometerData: CMAccelerometerData? { get }
    var deviceMotion: CMDeviceMotion? { get }
    func startAccelerometerUpdates()
    func stopAccelerometerUpdates()
    func startMagnetometerUpdates()
    func startDeviceMotionUpdates()
    func stopDeviceMotionUpdates()
    @objc(startDeviceMotionUpdatesUsingReferenceFrame:) func startDeviceMotionUpdates(using frame: UInt)
    @objc(startAccelerometerUpdatesToQueue:withHandler:) func startAccelerometerUpdates(to queue: OperationQueue, handler: @escaping (CMAccelerometerData?, (any Error)?) -> Void)
}
@objc protocol Altimeter {
    @objc(startRelativeAltitudeUpdatesToQueue:withHandler:) func start(to queue: OperationQueue, handler: @escaping (NSObject?, (any Error)?) -> Void)
    func stopRelativeAltitudeUpdates()
}
func new<Interface>(_ name: String, as type: Interface.Type) -> Interface {
    unsafeBitCast((NSClassFromString(name) as! NSObject.Type).init() as AnyObject, to: Interface.self)
}
func wait(_ name: String, _ condition: () -> Bool) {
    let limit = Date(timeIntervalSinceNow: 10)
    while !condition() {
        check(Date() < limit, name)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
    }
}

func sensors() {
    let library = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)
    let tilt = unsafeBitCast(dlsym(library, "mockTilt"), to: (@convention(c) (Double) -> Void).self)
    let asked = unsafeBitCast(dlsym(library, "mockInterval"), to: (@convention(c) (Int32) -> Double).self)
    let manager = new("CMMotionManager", as: Manager.self), other = new("CMMotionManager", as: Manager.self)

    check(manager.accelerometerUpdateInterval == 0.01 && manager.magnetometerUpdateInterval == 0.04 && manager.deviceMotionUpdateInterval == 0.01, "intervals")
    for (given, kept) in [(0, 0.01), (-1, 0.01), (0.001, 0.01), (0.05, 0.05), (100, 100)] {
        manager.accelerometerUpdateInterval = given
        check(manager.accelerometerUpdateInterval == kept, "intervals")
    }
    check(manager.isAccelerometerAvailable && manager.isGyroAvailable && !manager.isMagnetometerAvailable && manager.isDeviceMotionAvailable, "availability")
    check(!manager.isAccelerometerActive && manager.accelerometerData == nil && manager.attitudeReferenceFrame == 1, "new managers")
    manager.startMagnetometerUpdates()
    manager.startDeviceMotionUpdates(using: 4)
    check(!manager.isMagnetometerActive && !manager.isDeviceMotionActive && manager.attitudeReferenceFrame == 1, "sensors that aren't there")

    // Reading when the program wants to.
    manager.accelerometerUpdateInterval = 0.02
    manager.startAccelerometerUpdates()
    check(manager.isAccelerometerActive && asked(0) == 0.02, "starting")
    wait("a reading") { manager.accelerometerData != nil }
    let flat = manager.accelerometerData!
    check(near(flat.acceleration.z, -1) && near(flat.acceleration.x, 0) && abs(flat.timestamp - ProcessInfo.processInfo.systemUptime) < 5, "readings")

    // Readings for a handler, and as often as the one who wants the most.
    var count = 0
    other.startAccelerometerUpdates(to: .main) { data, error in
        check(data != nil && error == nil && Thread.isMainThread, "handlers")
        count += 1
    }
    check(asked(0) == 0.01, "two managers")
    wait("handlers") { count > 4 }
    other.stopAccelerometerUpdates()
    check(asked(0) == 0.02 && !other.isAccelerometerActive && other.accelerometerData == nil, "stopping")
    let last = count
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(count == last, "stopping")
    manager.stopAccelerometerUpdates()
    check(asked(0) == 0, "stopping")

    // Device motion.
    tilt(0.5)
    manager.startDeviceMotionUpdates()
    check(manager.isDeviceMotionActive && asked(0) == 0.01 && asked(1) == 0.01 && asked(3) == 0, "device motion")
    wait("device motion") { manager.deviceMotion != nil }
    let motion = manager.deviceMotion!
    check(near(motion.attitude.roll, 0.5, 1e-3) && near(motion.gravity.x, sin(0.5), 1e-3) && near(motion.userAcceleration.x, 0, 1e-3), "device motion")
    check(motion.heading == -1 && motion.magneticField.accuracy == .uncalibrated, "device motion")
    manager.stopDeviceMotionUpdates()
    check(asked(0) == 0 && asked(1) == 0 && manager.deviceMotion == nil, "device motion")

    // Altitudes.
    let altimeter = new("CMAltimeter", as: Altimeter.self)
    var pressure: Double?
    altimeter.start(to: .main) { data, _ in pressure = (data?.value(forKey: "pressure") as? NSNumber)?.doubleValue }
    wait("altitudes") { pressure != nil }
    check(near(pressure!, 100.12, 1e-3), "altitudes")
    altimeter.stopRelativeAltitudeUpdates()
    check(asked(3) == 0, "altitudes")
}
try data()
sensors()
