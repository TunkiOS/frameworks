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
    @nonobjc fileprivate var completion: ((Int, Data?) -> Void)?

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

    @nonobjc convenience init(central: CBCentral, characteristic: CBCharacteristic, offset: Int, value: Data?, completion: @escaping (Int, Data?) -> Void) {
        self.init()
        source = central
        target = characteristic
        start = UInt(offset)
        payload = value as NSData?
        self.completion = completion
    }

    /// Waits for the application to answer, up to `seconds`; returns the ATT code it gave, or nil on a timeout.
    @nonobjc func wait(seconds: Double) -> Int? {
        guard let answer, answer.wait(timeout: .now() + seconds) == .success else { return nil }
        return CBPlatform.shared.locked { code }
    }

    /// Records the application's answer and wakes the manager.
    @nonobjc func respond(code result: Int) {
        let response = CBPlatform.shared.locked { () -> (((Int, Data?) -> Void)?, DispatchSemaphore?, Data?)? in
            guard code == -1 else { return nil }
            code = result
            defer { completion = nil }
            return (completion, answer, payload as Data?)
        }
        if let response {
            if let callback = response.0 { callback(result, response.2) }
            else { response.1?.signal() }
        }
    }
}
