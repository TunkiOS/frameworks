import AudioToolboxPrivate
import Foundation

private func bank(_ url: CFURL?) throws -> SoundBankFile {
    guard let url = url as URL? else { throw AudioError.parameter }
    guard let data = try? Data(contentsOf: url) else { throw AudioError(-43) }
    return try SoundBankFile(Array(data))
}
@_cdecl("CopyNameFromSoundBank")
public func soundBankName(_ url: CFURL?, _ name: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> OSStatus {
    status {
        guard let name else { throw AudioError.parameter }
        name.pointee = .passRetained(try bank(url).name as CFString)
    }
}
@_cdecl("CopyInstrumentInfoFromSoundBank")
public func soundBankInstruments(_ url: CFURL?, _ instruments: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> OSStatus {
    status {
        guard let instruments else { throw AudioError.parameter }
        let list: [[String: Any]] = try bank(url).programs.map { ["name": $0.name, "MSB": $0.bankHigh, "LSB": $0.bankLow, "program": $0.number] }
        instruments.pointee = .passRetained(list as CFArray)
    }
}
