// The Power Manager for the 32-bit processors on Linux: a machine with no
// battery, no modem, and no sleep or dimming of its own to control. What can be
// asked is answered for such a machine, what can be set is taken and changes
// nothing, and the calls that need the hardware answer unimpErr.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation

private let noError: Int16 = 0
private let unimplemented: Int16 = -4

// MARK: The processor

/// The host's clock speeds in megahertz: now, and the least and most it runs at. Zero for what it doesn't say.
private struct ProcessorSpeed {
    var current = 0, minimum = 0, maximum = 0

    init() {
        // /proc/cpuinfo has "cpu MHz : 2400.000" for each processor, or "clock : 1000.000000MHz".
        if let text = try? String(contentsOfFile: "/proc/cpuinfo", encoding: .utf8) {
            for line in text.split(separator: "\n") {
                let parts = line.split(separator: ":", maxSplits: 1)
                guard parts.count == 2 else { continue }
                let key = parts[0].trimmingCharacters(in: .whitespaces)
                guard key == "cpu MHz" || key == "clock" else { continue }
                let digits = parts[1].trimmingCharacters(in: .whitespaces).prefix { $0.isNumber || $0 == "." }
                if let speed = Double(digits), speed.isFinite, speed > 0 {
                    current = Int(speed.rounded())
                    break
                }
            }
        }
        maximum = max(Self.kilohertz("cpuinfo_max_freq") ?? current, current)
        if current == 0 { current = maximum }
        minimum = min(Self.kilohertz("cpuinfo_min_freq") ?? current, current)
    }

    private static func kilohertz(_ name: String) -> Int? {
        guard let text = try? String(contentsOfFile: "/sys/devices/system/cpu/cpu0/cpufreq/" + name, encoding: .utf8),
              let value = Int(text.trimmingCharacters(in: .whitespacesAndNewlines)), value > 0 else { return nil }
        return value / 1000
    }
}

/// Read once: the speed a program is told doesn't change while it runs.
private let processor = ProcessorSpeed()

/// GetCPUSpeed: the processor's clock speed in megahertz, 0 if the host doesn't say.
@c(GetCPUSpeed)
public func getCPUSpeed() -> Int { processor.current }

/// CurrentProcessorSpeed: the same, as a short.
@c(CurrentProcessorSpeed)
public func currentProcessorSpeed() -> Int16 { Int16(clamping: processor.current) }

/// MaximumProcessorSpeed: the most the processor runs at, in megahertz.
@c(MaximumProcessorSpeed)
public func maximumProcessorSpeed() -> Int16 { Int16(clamping: processor.maximum) }

/// MinimumProcessorSpeed: the least the processor runs at, in megahertz.
@c(MinimumProcessorSpeed)
public func minimumProcessorSpeed() -> Int16 { Int16(clamping: processor.minimum) }

/// FullProcessorSpeed: false, since the speed isn't a thing this can tell or set.
@c(FullProcessorSpeed)
public func fullProcessorSpeed() -> UInt8 { 0 }

/// SetProcessorSpeed: changes nothing, and answers false.
@c(SetProcessorSpeed)
public func setProcessorSpeed(_ fullSpeed: UInt8) -> UInt8 { 0 }

/// IsProcessorCyclingEnabled: false.
@c(IsProcessorCyclingEnabled)
public func isProcessorCyclingEnabled() -> UInt8 { 0 }

/// EnableProcessorCycling: changes nothing.
@c(EnableProcessorCycling)
public func enableProcessorCycling(_ enable: UInt8) {}

// MARK: Batteries

/// BatteryCount: no batteries.
@c(BatteryCount)
public func batteryCount() -> Int16 { 0 }

/// GetScaledBatteryInfo: a BatteryInfo of zeros, there being no such battery.
@c(GetScaledBatteryInfo)
public func getScaledBatteryInfo(_ battery: Int16, _ info: UnsafeMutableRawPointer?) {
    info?.initializeMemory(as: UInt8.self, repeating: 0, count: 4)
}

/// GetBatteryVoltage: 0.
@c(GetBatteryVoltage)
public func getBatteryVoltage(_ battery: Int16) -> Int32 { 0 }

/// GetBatteryTimes: a BatteryTimeRec of zeros.
@c(GetBatteryTimes)
public func getBatteryTimes(_ battery: Int16, _ times: UnsafeMutableRawPointer?) {
    times?.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
}

/// BatteryStatus: unimpErr, with both bytes 0.
@c(BatteryStatus)
public func batteryStatus(_ status: UnsafeMutablePointer<UInt8>?, _ power: UnsafeMutablePointer<UInt8>?) -> Int16 {
    status?.pointee = 0
    power?.pointee = 0
    return unimplemented
}

// MARK: Sleep, idling and activity

/// UpdateSystemActivity: unimpErr: there is no idle timer here to put off.
@c(UpdateSystemActivity)
public func updateSystemActivity(_ activity: UInt8) -> Int16 { unimplemented }

/// DelaySystemIdle: unimpErr.
@c(DelaySystemIdle)
public func delaySystemIdle() -> Int16 { unimplemented }

/// GetLastActivity: unimpErr; the record is left as it was.
@c(GetLastActivity)
public func getLastActivity(_ activity: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// IdleUpdate: 0.
@c(IdleUpdate)
public func idleUpdate() -> Int { 0 }

/// EnableIdle: changes nothing.
@c(EnableIdle)
public func enableIdle() {}

/// DisableIdle: changes nothing.
@c(DisableIdle)
public func disableIdle() {}

/// SleepQInstall: takes no note of the record, since nothing here puts the machine to sleep to tell it of.
@c(SleepQInstall)
public func sleepQInstall(_ record: UnsafeMutableRawPointer?) {}

/// SleepQRemove: nothing to take out.
@c(SleepQRemove)
public func sleepQRemove(_ record: UnsafeMutableRawPointer?) {}

/// AutoSleepControl: changes nothing; the system here has no sleep of its own to turn off.
@c(AutoSleepControl)
public func autoSleepControl(_ enableSleep: UInt8) {}

/// IsAutoSlpControlDisabled: false.
@c(IsAutoSlpControlDisabled)
public func isAutoSleepControlDisabled() -> UInt8 { 0 }

/// GetSleepTimeout: 0.
@c(GetSleepTimeout)
public func getSleepTimeout() -> UInt8 { 0 }

/// SetSleepTimeout: changes nothing.
@c(SetSleepTimeout)
public func setSleepTimeout(_ timeout: UInt8) {}

/// PMgrStateQInstall: unimpErr.
@c(PMgrStateQInstall)
public func powerStateQInstall(_ element: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// PMgrStateQRemove: unimpErr.
@c(PMgrStateQRemove)
public func powerStateQRemove(_ element: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

// MARK: What the Power Manager can do

/// PMSelectorCount: 0.
@c(PMSelectorCount)
public func powerSelectorCount() -> Int16 { 0 }

/// PMFeatures: no features.
@c(PMFeatures)
public func powerFeatures() -> UInt32 { 0 }

// MARK: The hard disk

/// GetHardDiskTimeout: 0.
@c(GetHardDiskTimeout)
public func getHardDiskTimeout() -> UInt8 { 0 }

/// SetHardDiskTimeout: changes nothing.
@c(SetHardDiskTimeout)
public func setHardDiskTimeout(_ timeout: UInt8) {}

/// HardDiskPowered: false.
@c(HardDiskPowered)
public func hardDiskPowered() -> UInt8 { 0 }

/// SpinDownHardDisk: changes nothing.
@c(SpinDownHardDisk)
public func spinDownHardDisk() {}

/// IsSpindownDisabled: false.
@c(IsSpindownDisabled)
public func isSpindownDisabled() -> UInt8 { 0 }

/// SetSpindownDisable: changes nothing.
@c(SetSpindownDisable)
public func setSpindownDisable(_ disable: UInt8) {}

/// HardDiskQInstall: unimpErr.
@c(HardDiskQInstall)
public func hardDiskQInstall(_ element: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// HardDiskQRemove: unimpErr.
@c(HardDiskQRemove)
public func hardDiskQRemove(_ element: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// GetSCSIDiskModeAddress: 0.
@c(GetSCSIDiskModeAddress)
public func getSCSIDiskModeAddress() -> Int16 { 0 }

/// SetSCSIDiskModeAddress: changes nothing.
@c(SetSCSIDiskModeAddress)
public func setSCSIDiskModeAddress(_ address: Int16) {}

// MARK: Dimming

/// GetDimmingTimeout: 0.
@c(GetDimmingTimeout)
public func getDimmingTimeout() -> UInt8 { 0 }

/// SetDimmingTimeout: changes nothing.
@c(SetDimmingTimeout)
public func setDimmingTimeout(_ timeout: UInt8) {}

/// DimmingControl: changes nothing.
@c(DimmingControl)
public func dimmingControl(_ enable: UInt8) {}

/// IsDimmingControlDisabled: false.
@c(IsDimmingControlDisabled)
public func isDimmingControlDisabled() -> UInt8 { 0 }

/// GetDimSuspendState: false.
@c(GetDimSuspendState)
public func getDimSuspendState() -> UInt8 { 0 }

/// SetDimSuspendState: changes nothing.
@c(SetDimSuspendState)
public func setDimSuspendState(_ state: UInt8) {}

// MARK: Timers

/// DisableWUTime: unimpErr.
@c(DisableWUTime)
public func disableWakeUpTime() -> Int16 { unimplemented }

/// SetWUTime: unimpErr.
@c(SetWUTime)
public func setWakeUpTime(_ time: Int) -> Int16 { unimplemented }

/// GetWUTime: unimpErr, with the time and the flag 0.
@c(GetWUTime)
public func getWakeUpTime(_ time: UnsafeMutablePointer<Int>?, _ flag: UnsafeMutablePointer<UInt8>?) -> Int16 {
    time?.pointee = 0
    flag?.pointee = 0
    return unimplemented
}

/// GetWakeupTimer: a WakeupTime of zeros: no timer is set.
@c(GetWakeupTimer)
public func getWakeupTimer(_ time: UnsafeMutableRawPointer?) {
    time?.initializeMemory(as: UInt8.self, repeating: 0, count: 6)
}

/// SetWakeupTimer: changes nothing.
@c(SetWakeupTimer)
public func setWakeupTimer(_ time: UnsafeRawPointer?) {}

/// GetStartupTimer: unimpErr; the record is left as it was.
@c(GetStartupTimer)
public func getStartupTimer(_ time: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SetStartupTimer: unimpErr.
@c(SetStartupTimer)
public func setStartupTimer(_ time: UnsafeRawPointer?) -> Int16 { unimplemented }

// MARK: The modem, the serial ports and sound

/// ModemStatus: unimpErr, with the status 0.
@c(ModemStatus)
public func modemStatus(_ status: UnsafeMutablePointer<UInt8>?) -> Int16 {
    status?.pointee = 0
    return unimplemented
}

/// GetIntModemInfo: no modem.
@c(GetIntModemInfo)
public func getInternalModemInfo() -> UInt32 { 0 }

/// SetIntModemState: changes nothing.
@c(SetIntModemState)
public func setInternalModemState(_ state: Int16) {}

/// AOn: changes nothing.
@c(AOn)
public func serialAOn() {}

/// AOnIgnoreModem: changes nothing.
@c(AOnIgnoreModem)
public func serialAOnIgnoreModem() {}

/// BOn: changes nothing.
@c(BOn)
public func serialBOn() {}

/// AOff: changes nothing.
@c(AOff)
public func serialAOff() {}

/// BOff: changes nothing.
@c(BOff)
public func serialBOff() {}

/// GetSoundMixerState: unimpErr; the byte is left as it was.
@c(GetSoundMixerState)
public func getSoundMixerState(_ state: UnsafeMutablePointer<UInt8>?) -> Int16 { unimplemented }

/// SetSoundMixerState: unimpErr.
@c(SetSoundMixerState)
public func setSoundMixerState(_ state: UnsafeMutablePointer<UInt8>?) -> Int16 { unimplemented }

// MARK: Universal procedure pointers, each of which is its procedure

/// A sleep queue procedure: a message and the record it was queued with.
public typealias SleepQueueProcedure = @convention(c) (Int, UnsafeMutableRawPointer?) -> Int
/// A hard disk queue procedure.
public typealias HardDiskSpindownProcedure = @convention(c) (UnsafeMutableRawPointer?) -> Void
/// A power state queue procedure: its element and the bits that changed.
public typealias PowerStateChangeProcedure = @convention(c) (UnsafeMutableRawPointer?, Int) -> Void

/// NewSleepQUPP: the procedure itself.
@c(NewSleepQUPP)
public func newSleepQUPP(_ procedure: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { procedure }

/// NewHDSpindownUPP: the procedure itself.
@c(NewHDSpindownUPP)
public func newHDSpindownUPP(_ procedure: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { procedure }

/// NewPMgrStateChangeUPP: the procedure itself.
@c(NewPMgrStateChangeUPP)
public func newPowerStateChangeUPP(_ procedure: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { procedure }

/// DisposeSleepQUPP: nothing to free.
@c(DisposeSleepQUPP)
public func disposeSleepQUPP(_ procedure: UnsafeMutableRawPointer?) {}

/// DisposeHDSpindownUPP: nothing to free.
@c(DisposeHDSpindownUPP)
public func disposeHDSpindownUPP(_ procedure: UnsafeMutableRawPointer?) {}

/// DisposePMgrStateChangeUPP: nothing to free.
@c(DisposePMgrStateChangeUPP)
public func disposePowerStateChangeUPP(_ procedure: UnsafeMutableRawPointer?) {}

/// InvokeSleepQUPP: calls the procedure; 0 with none.
@c(InvokeSleepQUPP)
public func invokeSleepQUPP(_ message: Int, _ record: UnsafeMutableRawPointer?, _ procedure: UnsafeMutableRawPointer?) -> Int {
    procedure.map { unsafeBitCast($0, to: SleepQueueProcedure.self)(message, record) } ?? 0
}

/// InvokeHDSpindownUPP: calls the procedure.
@c(InvokeHDSpindownUPP)
public func invokeHDSpindownUPP(_ element: UnsafeMutableRawPointer?, _ procedure: UnsafeMutableRawPointer?) {
    procedure.map { unsafeBitCast($0, to: HardDiskSpindownProcedure.self)(element) }
}

/// InvokePMgrStateChangeUPP: calls the procedure.
@c(InvokePMgrStateChangeUPP)
public func invokePowerStateChangeUPP(_ element: UnsafeMutableRawPointer?, _ stateBits: Int, _ procedure: UnsafeMutableRawPointer?) {
    procedure.map { unsafeBitCast($0, to: PowerStateChangeProcedure.self)(element, stateBits) }
}
#endif
