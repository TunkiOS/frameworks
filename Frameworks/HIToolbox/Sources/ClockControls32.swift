// The clock control's event in the 32-bit HIToolbox, off Apple platforms.
// GraphiteControls keeps a clock's time and edits it; HIToolboxPrivate's
// ClockControls has its flags and data.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteEvents
import HIToolboxPrivate

/// Tells a clock's handlers that the user changed its date or time
/// (kEventClockDateOrTimeChanged): all of them, and no other target's.
func tellClockChanged(_ model: ControlModel) {
    guard let target = HIObjectInstance.at(model.address)?.target else { return }
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "cloc", kind: 1), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: model.address) { Array($0) })
    _ = target.send(EventReference(event), toAllHandlers: true)
}
#endif
