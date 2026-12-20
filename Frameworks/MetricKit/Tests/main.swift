import Foundation
import MetricKit

class Subscriber: NSObject, MXMetricManagerSubscriber {}
let subscriber = Subscriber()
let manager = MXMetricManager.shared
precondition(manager === MXMetricManager.shared)
manager.add(subscriber)
precondition(manager.pastPayloads.isEmpty)
precondition(manager.pastDiagnosticPayloads.isEmpty)
manager.remove(subscriber)
try MXMetricManager.extendLaunchMeasurement(forTaskID: MXLaunchTaskID(rawValue: "test"))
try MXMetricManager.finishExtendedLaunchMeasurement(forTaskID: MXLaunchTaskID(rawValue: "test"))
