import Foundation
import UIKit

// Runs the switch tests again in the Mac idiom, as an app optimized for the Mac sees them.

func runSwitchMacIdiomTests() {
    let device = UIDevice.current
    let idiom = device.userInterfaceIdiom
    device._compatConfigure(withModel: device.model, systemName: device.systemName, systemVersion: device.systemVersion, idiom: .mac)
    runSwitchTitleTests()
    device._compatConfigure(withModel: device.model, systemName: device.systemName, systemVersion: device.systemVersion, idiom: idiom)
}
