import Foundation
import GameController

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}
/// Runs what waits on the main queue.
func wait(until condition: () -> Bool = { false }, _ seconds: Double = 0.05) {
    let end = Date(timeIntervalSinceNow: seconds)
    while !condition() && Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.005)) }
}

func defaultsTests() {
    let controller = GCController.withExtendedGamepad()
    check(controller.vendorName == "ExtendedGamepad" && controller.productCategory == GCProductCategoryMFi, "defaults")
    check(controller.playerIndex == .index1 && controller.isSnapshot && !controller.isAttachedToDevice, "defaults")
    check(controller.battery == nil && controller.light == nil && controller.haptics == nil, "defaults")
    check(controller.handlerQueue === DispatchQueue.main, "defaults")
    check(controller.input.__elements.count == 0 && controller.input.inputStateQueueDepth == 1, "defaults")
    check(controller.description.hasPrefix("<GCController 0x") && controller.description.contains("('MFi' - 0x"), "defaults")
    check(!GCController.shouldMonitorBackgroundEvents, "defaults")
    check(GCKeyboard.coalesced == nil && GCMouse.current == nil && GCMouse.mice().isEmpty && GCRacingWheel.connectedRacingWheels.isEmpty, "defaults")
}

func profilesTests() {
    let controller = GCController.withExtendedGamepad(), pad = controller.extendedGamepad!
    check(controller.physicalInputProfile === pad && controller.gamepad as AnyObject === pad && controller.microGamepad as AnyObject === pad, "profiles")
    check(pad.controller === controller && pad.device === controller, "profiles")
    check(controller.microGamepad!.reportsAbsoluteDpadValues && !controller.microGamepad!.allowsRotation, "profiles")
    check(pad.description == "40 elements (31 buttons, 6 axes, 3 dpads)", "profiles")
    check(pad.elements.count == 44 && pad.allElements.count == 40 && pad.allTouchpads.isEmpty, "profiles")
    check(pad.elements["Back Left Button 0"] === pad.buttons["Paddle 3"], "profiles")
    check(pad["Button A"] === pad.buttonA && pad["Nothing"] == nil, "profiles")
    let stick = pad.leftThumbstick
    check(stick.up.collection === stick && stick.collection == nil && stick.xAxis === pad.axes["Left Thumbstick X Axis"], "profiles")
    check(pad.buttonA.localizedName == "A Button" && pad.buttonA.sfSymbolsName == "a.circle" && pad.buttonA.aliases == ["Button A"], "profiles")
    pad.buttonA.localizedName = "Jump"
    check(pad.buttonA.localizedName == "Jump" && pad.buttonA.unmappedLocalizedName == "A Button", "profiles")
    check(pad.buttonHome!.isBoundToSystemGesture && !pad.buttonA.isBoundToSystemGesture, "profiles")
    check(pad.mappedElementAlias(forPhysicalInputName: "x") == "x" && !pad.hasRemappedElements, "profiles")
    let micro = GCController.withMicroGamepad()
    check(micro.extendedGamepad == nil && micro.microGamepad!.allElements.count == 10 && micro.productCategory == "Siri Remote", "profiles")
    check(!micro.microGamepad!.reportsAbsoluteDpadValues, "profiles")
}

func orderTests() {
    let pad = GCController.withExtendedGamepad().extendedGamepad!
    var log: [String] = []
    pad.buttonA.valueChangedHandler = { log.append("value \($1) \($2) now \($0.value)") }
    pad.buttonA.touchedChangedHandler = { log.append("touched \($1) \($2) \($3)") }
    pad.buttonA.pressedChangedHandler = { log.append("pressed \($1) \($2)") }
    pad.valueChangedHandler = { _, _ in log.append("profile") }
    pad.buttonA.setValue(1)
    pad.buttonA.setValue(0.5)
    pad.buttonA.setValue(0.5)
    check(log.isEmpty && pad.buttonA.isPressed && pad.buttonA.isTouched, "order")
    wait()
    check(log == ["value 1.0 true now 0.5", "touched 1.0 true true", "pressed 1.0 true", "value 0.5 true now 0.5"], "order")
    check(pad.buttonA.description == "Button A (value: 0.500, pressed: 1)", "order")
    log = []
    let stick = pad.leftThumbstick
    stick.right.valueChangedHandler = { log.append("right \($1)"); _ = $0; _ = $2 }
    stick.xAxis.valueChangedHandler = { log.append("x \($1)"); _ = $0 }
    stick.valueChangedHandler = { log.append("stick \($1) \($2)"); _ = $0 }
    stick.setValueForXAxis(0.5, yAxis: 0.25)
    wait()
    check(log == ["right 0.5", "x 0.5", "stick 0.5 0.0", "stick 0.5 0.25"], "order")
    check(stick.up.value == 0.25 && stick.description == "Left Thumbstick (x: +0.500, y: +0.250)", "order")
    stick.yAxis.setValue(-1)
    check(stick.down.value == 1 && stick.up.value == 0 && stick.yAxis.description == "Left Thumbstick Y Axis (-1.000)", "order")
    // Handlers run on the queue of the controller.
    let controller = GCController.withExtendedGamepad(), queue = DispatchQueue(label: "handlers"), done = DispatchSemaphore(value: 0)
    controller.handlerQueue = queue
    controller.extendedGamepad!.buttonB.valueChangedHandler = { _, _, _ in
        dispatchPrecondition(condition: .onQueue(queue))
        done.signal()
    }
    controller.extendedGamepad!.buttonB.setValue(1)
    check(done.wait(timeout: .now() + 5) == .success, "order")
}

func captureTests() {
    let controller = GCController.withExtendedGamepad(), pad = controller.extendedGamepad!
    controller.playerIndex = .index3
    pad.buttonX.setValue(0.75)
    pad.dpad.setValueForXAxis(-1, yAxis: 1)
    let copy = controller.capture()
    pad.buttonX.setValue(0)
    check(copy.extendedGamepad!.buttonX.value == 0.75 && copy.playerIndex == .index1 && copy.vendorName == "ExtendedGamepad", "capture")
    let profile = copy.extendedGamepad!.capture()
    check(profile.controller == nil && profile.dpad.left.value == 1, "capture")
    let micro = GCController.withMicroGamepad().microGamepad!
    micro.setStateFromPhysicalInput(profile)
    check(micro.dpad.up.value == 1 && micro.buttonX.value == 0.75, "capture")
}

func motionTests() {
    let motion = GCController.withExtendedGamepad().motion!
    check(motion.gravity.z == -1 && motion.sensorsActive && !motion.sensorsRequireManualActivation, "motion")
    motion.setUserAcceleration(GCAcceleration(x: 1, y: 2, z: 3))
    check(motion.userAcceleration.y == 2 && motion.acceleration.y == 0 && !motion.hasGravityAndUserAcceleration, "motion")
    let copy = GCController.withExtendedGamepad().motion!
    copy.setStateFrom(motion)
    check(copy.userAcceleration.z == 3, "motion")
}

func valuesTests() throws {
    let color = GCColor(red: 0.5, green: 2, blue: -1)
    check(color.description == "<GCColor r=0.500000 g=2.000000 b=-1.000000>", "color")
    let data = try NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true)
    check(try NSKeyedUnarchiver.unarchivedObject(ofClass: GCColor.self, from: data)?.green == 2, "color")
    check(NSStringFromGCPoint2(GCPoint2(x: 1.5, y: -2)) == "{1.5, -2}" && NSStringFromGCPoint2(GCPoint2(x: 1 / 3, y: 1e9)) == "{0.333333, 1e+09}", "point")
    check(NSValue(gcPoint2: GCPoint2(x: 1, y: 2)).gcPoint2Value.y == 2, "point")
}

@available(macOS 27.0, iOS 27.0, *)
func homeButtonTests() {
    let manager = __GCControllerHomeButtonSettingsManager()
    var error: NSError?
    check(manager.readControllerHomeButtonSystemActionWithError(&error).rawValue == 0 && error == nil, "home button")
    check(manager.readControllerHomeButtonInAppActionWithError(&error).rawValue == -1 && error?.domain == "GCControllerHomeButtonSettings", "home button")
}

/// The element of an input that has the name.
func element(_ name: String, _ input: GCDevicePhysicalInputState) -> any GCPhysicalInputElement {
    let elements = input.__elements.elementEnumerator()
    return elements.first { ($0 as! GCPhysicalInputElement).aliases.contains(name) } as! GCPhysicalInputElement
}

/// The functions of the mock platform.
let library = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)
let connect = unsafeBitCast(dlsym(library, "mockConnect"), to: (@convention(c) (UInt64, UnsafePointer<CChar>, Bool) -> Void).self)
let move = unsafeBitCast(dlsym(library, "mockMove"), to: (@convention(c) (UInt64, UInt32, Double, Double, Double) -> Void).self)

func gamepadTests() {
    var notes: [String] = []
    let names: [Notification.Name: String] = [.GCControllerDidConnect: "connect", .GCControllerDidDisconnect: "disconnect",
                                              .GCControllerDidBecomeCurrent: "current", .GCControllerDidStopBeingCurrent: "former"]
    let observers = names.map { name, text in
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notes.append("\(text) \(($0.object as! GCController).vendorName!)") }
    }
    defer { observers.forEach { NotificationCenter.default.removeObserver($0) } }

    // The first question finds what is there already.
    connect(1, "Xbox Pad", true)
    check(GCController.controllers().count == 1 && notes == ["connect Xbox Pad", "current Xbox Pad"], "gamepads")
    let first = GCController.controllers()[0], pad = first.extendedGamepad!
    check(first.productCategory == GCProductCategoryXboxOne && pad is GCXboxGamepad && !first.isSnapshot && first.playerIndex == .indexUnset, "gamepads")
    check(first.motion == nil && pad.buttonHome == nil && pad.buttonOptions != nil && GCController.current === first, "gamepads")

    var log: [String] = [], paused = 0
    pad.buttonA.pressedChangedHandler = { _, _, pressed in log.append("A \(pressed)") }
    pad.valueChangedHandler = { log.append("changed \($1.aliases.first!)"); _ = $0 }
    first.controllerPausedHandler = { _ in paused += 1 }
    let input = first.input
    input.inputStateQueueDepth = 2
    var elements: [String] = [], states = 0
    input.elementValueDidChangeHandler = { elements.append($1.localizedName!); _ = $0 }
    input.inputStateAvailableHandler = { _ in states += 1 }
    var xy: [Float] = []
    (element("Left Thumbstick", input) as! GCDirectionPadElement).xyAxes.valueDidChangeHandler = { xy = [$2.x, $2.y]; _ = $0; _ = $1 }

    // South, start and up; the stick is pushed up and to the right.
    move(1, 1 << 0 | 1 << 7 | 1 << 10, 0.5, -0.5, 0.25)
    wait(until: { states == 1 }, 5)
    check(log == ["A true", "changed Button A", "changed Button Menu", "changed Left Trigger", "changed Direction Pad", "changed Left Thumbstick"], "gamepads")
    check(paused == 1 && pad.leftThumbstick.yAxis.value == 0.5 && pad.dpad.up.isPressed && pad.leftTrigger.value == 0.25, "gamepads")
    check(elements.sorted() == ["A Button", "Direction Pad", "L2 Button", "Left Thumbstick", "Menu Button"] && xy == [0.5, 0.5], "gamepads")
    check(pad.lastEventTimestamp > 0 && input.lastEventTimestamp == pad.lastEventTimestamp, "gamepads")
    // A program can't set the values of a real gamepad.
    pad.buttonA.setValue(0)
    check(pad.buttonA.isPressed && first.capture().extendedGamepad!.buttonA.isPressed, "gamepads")

    // The queue keeps the last two states, and the older one has the changes of the one that was dropped.
    move(1, 0, 0, 0, 0)
    move(1, 1 << 1, 0, 0, 0)
    wait(until: { states == 3 }, 5)
    let older = input.nextInputState()!, newer = input.nextInputState()!
    check(input.nextInputState() == nil, "states")
    let buttonB = { (state: GCControllerInputState) in (element("Button B", state) as! GCButtonElement).pressedInput.isPressed }
    check(!buttonB(older) && buttonB(newer) && buttonB(input), "states")
    check(newer.change(for: element("Button B", newer)) == .changed && newer.change(for: element("Button A", newer)) == .noChange, "states")
    check(older.change(for: element("Button A", older)) == .changed, "states")

    notes = []
    connect(2, "Other Pad", true)
    move(2, 1, 0, 0, 0)
    wait(until: { notes.count == 3 }, 5)
    check(notes == ["connect Other Pad", "former Xbox Pad", "current Other Pad"] && GCController.current?.productCategory == GCProductCategoryHID, "gamepads")
    notes = []
    connect(2, "Other Pad", false)
    wait(until: { notes.count == 3 }, 5)
    check(notes == ["former Other Pad", "current Xbox Pad", "disconnect Other Pad"] && GCController.controllers().count == 1, "gamepads")
    connect(1, "Xbox Pad", false)
    wait(until: { GCController.current == nil }, 5)
    check(GCController.controllers().isEmpty && GCController.current == nil, "gamepads")

    var found = false
    GCController.startWirelessControllerDiscovery { found = true }
    wait(until: { found }, 5)
    check(found, "gamepads")
}

#if !os(macOS)
/// A controller that the program moves. Apple's isn't connected: it would draw on the screen.
func virtualTests() {
    // The values of GCInputButtonA and GCInputLeftThumbstick, whose Swift types differ with the Swift interface.
    let buttonA = "Button A", stick = "Left Thumbstick"
    let configuration = GCVirtualController.Configuration()
    check(!configuration.isHidden, "virtual")
    let element = GCVirtualController.ElementConfiguration()
    check(!element.isHidden && element.path == nil && !element.actsAsTouchpad, "virtual")
    configuration.elements = [buttonA, stick]
    check(GCVirtualController(configuration: configuration).controller == nil, "virtual")
    guard ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] != nil else { return }

    var failure: Error?, isDone = false
    GCVirtualController(configuration: configuration).connect { failure = $0; isDone = true }
    wait(until: { isDone }, 5)
    check(failure != nil && GCController.controllers().isEmpty, "virtual")

    configuration.isHidden = true
    let virtual = GCVirtualController(configuration: configuration)
    isDone = false
    virtual.connect { failure = $0; isDone = true }
    wait(until: { isDone }, 5)
    check(failure == nil && GCController.controllers().count == 1 && GCController.current === virtual.controller, "virtual")
    let pad = virtual.controller!.extendedGamepad!
    var pressed = false
    pad.buttonA.pressedChangedHandler = { _, _, isPressed in pressed = isPressed }
    virtual.setValue(1, forButtonElement: buttonA)
    virtual.setPosition(CGPoint(x: 0.5, y: -1), forDirectionPadElement: stick)
    virtual.setValue(1, forButtonElement: "None")
    wait(until: { pressed }, 5)
    check(pressed && pad.buttonA.isPressed && pad.leftThumbstick.xAxis.value == 0.5 && pad.leftThumbstick.yAxis.value == -1, "virtual")
    virtual.updateConfiguration(forElement: buttonA) { $0.isHidden = true; return $0 }
    var wasHidden = false
    virtual.updateConfiguration(forElement: buttonA) { wasHidden = $0.isHidden; return $0 }
    check(wasHidden, "virtual")
    virtual.disconnect()
    wait(until: { virtual.controller == nil }, 5)
    check(GCController.controllers().isEmpty && virtual.controller == nil, "virtual")
}
#endif

defaultsTests()
profilesTests()
orderTests()
captureTests()
motionTests()
try valuesTests()
if #available(macOS 27.0, iOS 27.0, *) { homeButtonTests() }
archiveTests()
#if !os(macOS)
virtualTests()
#endif
gamepadTests()
print("GameController tests passed")
