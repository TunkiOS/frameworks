import Foundation

@objc @implementation
extension CBATTRequest {
    public override init() { super.init() }

    fileprivate var source: CBCentral?
    fileprivate var target: CBCharacteristic?
    fileprivate var start: UInt = 0
    fileprivate var payload: NSData?
    @nonobjc fileprivate var answer: DispatchSemaphore?
    fileprivate var code: Int = -1

    var central: CBCentral { source! }
    var characteristic: CBCharacteristic { target! }
    var offset: UInt { start }

    var value: Data? {
        get { CBPlatform.shared.locked { payload as Data? } }
        set { CBPlatform.shared.locked { payload = newValue as NSData? } }
    }
}

extension CBATTRequest {
    /// Makes a request from a remote central; a manager waits on `wait` for the application's answer.
    @nonobjc convenience init(central: CBCentral, characteristic: CBCharacteristic, offset: Int, value: Data?) {
        self.init()
        source = central
        target = characteristic
        start = UInt(offset)
        payload = value as NSData?
        answer = DispatchSemaphore(value: 0)
    }

    /// Waits for the application to answer, up to `seconds`; returns the ATT code it gave, or nil on a timeout.
    @nonobjc func wait(seconds: Double) -> Int? {
        guard let answer, answer.wait(timeout: .now() + seconds) == .success else { return nil }
        return CBPlatform.shared.locked { code }
    }

    /// Records the application's answer and wakes the manager.
    @nonobjc func respond(code result: Int) {
        CBPlatform.shared.locked { code = result }
        answer?.signal()
    }
}
