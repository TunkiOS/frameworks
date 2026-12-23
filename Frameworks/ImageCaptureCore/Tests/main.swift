import Foundation
import ImageCaptureCore

// The parts of ImageCaptureCore that are the same with and without a camera, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Runs the main queue until the condition holds.
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
    check(condition(), what, line: line)
}

func code(_ error: Error?) -> Int { (error as NSError?).map { $0.domain == ICErrorDomain ? $0.code : 1 } ?? 0 }

final class Delegate: NSObject, ICDeviceBrowserDelegate, ICCameraDeviceDelegate {
    var log: [String] = []
    var added = 0
    func deviceBrowser(_ browser: ICDeviceBrowser, didAdd device: ICDevice, moreComing: Bool) { added += 1 }
    func deviceBrowser(_ browser: ICDeviceBrowser, didRemove device: ICDevice, moreGoing: Bool) {}
    func deviceBrowserDidEnumerateLocalDevices(_ browser: ICDeviceBrowser) { log.append("enumerated") }

    func device(_ device: ICDevice, didOpenSessionWithError error: Error?) { log.append("open \(code(error))") }
    func device(_ device: ICDevice, didCloseSessionWithError error: Error?) { log.append("close \(code(error))") }
    func device(_ device: ICDevice, didEjectWithError error: Error?) { log.append("eject \(code(error))") }
    func device(_ device: ICDevice, didEncounterError error: Error?) { log.append("error \(code(error))") }
    func didRemove(_ device: ICDevice) {}
    func cameraDevice(_ camera: ICCameraDevice, didAdd items: [ICCameraItem]) {}
    func cameraDevice(_ camera: ICCameraDevice, didRemove items: [ICCameraItem]) {}
    func cameraDevice(_ camera: ICCameraDevice, didReceiveThumbnail thumbnail: CGImage?, for item: ICCameraItem, error: Error?) {}
    func cameraDevice(_ camera: ICCameraDevice, didReceiveMetadata metadata: [AnyHashable: Any]?, for item: ICCameraItem, error: Error?) {}
    func cameraDevice(_ camera: ICCameraDevice, didRenameItems items: [ICCameraItem]) {}
    func cameraDeviceDidChangeCapability(_ camera: ICCameraDevice) {}
    func cameraDevice(_ camera: ICCameraDevice, didReceivePTPEvent eventData: Data) {}
    func deviceDidBecomeReady(withCompleteContentCatalog device: ICCameraDevice) {}
    func cameraDeviceDidRemoveAccessRestriction(_ device: ICDevice) {}
    func cameraDeviceDidEnableAccessRestriction(_ device: ICDevice) {}

    @objc func didReadData(_ data: Data?, fromFile file: ICCameraFile, error: NSError?, contextInfo: UnsafeMutableRawPointer?) {
        log.append("read \(data == nil) \(code(error)) \(Int(bitPattern: contextInfo))")
    }
    @objc func didUploadFile(_ url: URL, error: NSError?, contextInfo: UnsafeMutableRawPointer?) {
        log.append("upload \(url.lastPathComponent) \(code(error)) \(Int(bitPattern: contextInfo))")
    }
    @objc func didSendPTPCommand(_ command: Data, inData: Data?, response: Data?, error: NSError?, contextInfo: UnsafeMutableRawPointer?) {
        log.append("ptp \(command.count) \(inData == nil) \(code(error)) \(Int(bitPattern: contextInfo))")
    }
    @objc func didDownloadFile(_ file: ICCameraFile, error: NSError?, options: [String: Any], contextInfo: UnsafeMutableRawPointer?) {
        log.append("download \(code(error)) \(options.keys.sorted()) \(Int(bitPattern: contextInfo))")
    }
}

let delegate = Delegate()

// Browsing.
do {
    let browser = ICDeviceBrowser()
    check(!browser.isBrowsing && browser.browsedDeviceTypeMask.rawValue == 0x101 && browser.devices?.isEmpty == true, "a new browser")
    browser.start()
    check(!browser.isBrowsing, "without a delegate there is no search")
    browser.delegate = delegate
    browser.start()
    browser.start()
    check(browser.isBrowsing, "a search")
    wait("the devices are enumerated") { !delegate.log.isEmpty }
    check(delegate.log == ["enumerated"] && browser.devices?.count == delegate.added, "all devices are told of before that")

    let second = ICDeviceBrowser(), other = Delegate()
    second.delegate = other
    second.start()
    wait("a second browser hears of them too") { other.log == ["enumerated"] && other.added == delegate.added }
    second.stop()
    browser.stop()
    check(!browser.isBrowsing && !second.isBrowsing && browser.devices?.count == delegate.added, "a browser keeps its devices")
    delegate.log = []
    browser.start()
    wait("a search can begin again") { delegate.log == ["enumerated"] }
    browser.stop()
}

// Devices without a camera, as the system's library has them.
let camera = ICCameraDevice()
do {
    let device = ICDevice()
    check(device.type.rawValue == 0 && device.name == nil && device.productKind == nil && device.uuidString == nil, "a device")
    check(device.modulePath == "/System/Library/Image Capture/Devices/PTPCamera.app" && device.moduleVersion == "1.0", "its module")
    check(device.capabilities == [ICDeviceCapability.cameraDeviceCanAcceptPTPCommands.rawValue], "its capabilities")
    check(device.autolaunchApplicationPath == "" && device.userData?.count == 0 && !device.hasOpenSession && !device.isRemote, "its state")
    check(camera.type.rawValue == 0x101 && camera.productKind == "Camera" && camera.transportType == nil, "a camera")
    check(camera.contents?.isEmpty == true && camera.mediaFiles?.isEmpty == true && camera.contentCatalogPercentCompleted == 0, "its contents")
    check(camera.mediaPresentation == .convertedAssets && !camera.isEjectable && !camera.isLocked && camera.mountPoint == nil, "its properties")
}

// What is asked of it fails, on the main thread.
do {
    delegate.log = []
    camera.delegate = delegate
    camera.requestOpenSession()
    camera.requestCloseSession()
    camera.requestEject()
    camera.requestTakePicture()
    check(delegate.log.isEmpty, "answers come later")
    wait("each request is answered") { delegate.log.count == 4 }
    check(delegate.log == ["open -9927", "close -9958", "eject -21346", "error -9944"], "with an error")

    delegate.log = []
    let file = ICCameraFile(), context = UnsafeMutableRawPointer(bitPattern: 7)
    camera.requestReadData(from: file, atOffset: 0, length: 1, readDelegate: delegate,
                           didReadDataSelector: #selector(Delegate.didReadData(_:fromFile:error:contextInfo:)), contextInfo: context)
    camera.requestDownloadFile(file, options: [.overwrite: true], downloadDelegate: unsafeBitCast(delegate, to: ICCameraDeviceDownloadDelegate.self),
                               didDownloadSelector: #selector(Delegate.didDownloadFile(_:error:options:contextInfo:)), contextInfo: context)
    camera.requestSendPTPCommand(Data([1, 2]), outData: nil, sendCommandDelegate: delegate,
                                 didSendCommand: #selector(Delegate.didSendPTPCommand(_:inData:response:error:contextInfo:)), contextInfo: context)
    camera.requestUploadFile(URL(fileURLWithPath: "/a.jpg"), options: [:], uploadDelegate: delegate,
                             didUploadSelector: #selector(Delegate.didUploadFile(_:error:contextInfo:)), contextInfo: context)
    wait("and to the selectors given") { delegate.log.count == 4 }
    delegate.log.sort()
    check(delegate.log == ["download -9958 [\"ICOverwrite\"] 7", "ptp 2 true -21250 7", "read true -9958 7", "upload a.jpg -9935 7"], "with the context")
}

// Items that are in no camera.
do {
    let file = ICCameraFile(), folder = ICCameraFolder()
    check(file.name == nil && file.uti == nil && file.fileSize == 0 && file.device == nil && file.creationDate == nil && file.userData == nil, "a file")
    check(file.fileSystemPath == nil && file.sidecarFiles?.isEmpty == true && file.orientation.rawValue == 0, "its properties")
    check(folder.contents?.isEmpty == true && folder.parentFolder == nil, "a folder")
    var errors: [Int] = []
    _ = file.requestDownload(options: nil) { errors.append($0 == nil ? code($1) : 0) }
    file.requestReadData(atOffset: 0, length: 1) { errors.append($0 == nil ? code($1) : 0) }
    file.requestThumbnailData(options: nil) { errors.append($0 == nil ? code($1) : 0) }
    file.requestMetadataDictionary(options: nil) { errors.append($0 == nil ? code($1) : 0) }
    wait("their requests fail") { errors.count == 4 }
    check(errors == [-9958, -9958, -21000, -20150], "with the errors for each")
}

print("ImageCaptureCore tests passed")
