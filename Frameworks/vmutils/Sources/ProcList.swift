import Foundation
import vmutilsPrivate

@objc @implementation
extension VMProcInfo {
    @nonobjc fileprivate final var number: Int32 = 0
    @nonobjc fileprivate final var program = ""

    @nonobjc fileprivate static func make(_ entry: ProcessEntry) -> VMProcInfo {
        let info = VMProcInfo()
        (info.number, info.program) = (entry.pid, entry.name)
        return info
    }

    var pid: pid_t { number }
    var name: String? { program.isEmpty ? nil : program }
    var requestedAppName: String? { name }
    var isCFM: Bool { false }
    var isApp: Bool { false }
}

@objc @implementation
extension NSProcList {
    @objc(allProcInfos)
    func allProcInfos() -> [VMProcInfo] { ProcessTable.own().map(VMProcInfo.make) }
}
