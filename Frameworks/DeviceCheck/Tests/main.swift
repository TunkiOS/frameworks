import Foundation
import DeviceCheck

let device = DCDevice.current
precondition(device === DCDevice.current)
precondition(!device.isSupported)
var completed = false
device.generateToken { token, error in
    precondition(token == nil)
    precondition((error as NSError?)?.code == 1)
    completed = true
}
precondition(completed)
let attest = DCAppAttestService.shared
precondition(!attest.isSupported)
completed = false
attest.generateKey { key, error in
    precondition(key == nil)
    precondition((error as NSError?)?.code == 1)
    completed = true
}
precondition(completed)
