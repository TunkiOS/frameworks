import Foundation
import MetricKitPrivate


import os

@objc @implementation
extension MXMetricPayload {}
@objc @implementation
extension MXDiagnosticPayload {}
@objc @implementation
extension MXDiagnostic {}
@objc @implementation
extension MXCrashDiagnostic {}
@objc @implementation
extension MXHangDiagnostic {}
@objc @implementation
extension MXCPUExceptionDiagnostic {}
@objc @implementation
extension MXDiskWriteExceptionDiagnostic {}
@objc @implementation
extension MXUnitAveragePixelLuminance {}
@objc @implementation
extension MXMetricManager {
    @nonobjc private static let instance = MXMetricManager()
    @nonobjc private let service = MetricService()

    @objc(sharedManager) class var shared: MXMetricManager { instance }
    var pastPayloads: [MXMetricPayload] { [] }
    var pastDiagnosticPayloads: [MXDiagnosticPayload] { [] }
    @objc(makeLogHandleWithCategory:) class func makeLogHandle(category: String) -> OSLog? { nil }
    @objc(addSubscriber:) func add(_ subscriber: any MXMetricManagerSubscriber) { service.add(subscriber) }
    @objc(removeSubscriber:) func remove(_ subscriber: any MXMetricManagerSubscriber) { service.remove(subscriber) }
    class func extendLaunchMeasurement(forTaskID taskID: MXLaunchTaskID) throws {
        instance.service.extendLaunchMeasurement(taskID: taskID.rawValue)
    }
    class func finishExtendedLaunchMeasurement(forTaskID taskID: MXLaunchTaskID) throws {
        instance.service.finishLaunchMeasurement(taskID: taskID.rawValue)
    }
}
