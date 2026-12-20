import Foundation

/// The contents of an advertisement, read out of its raw records and shaped as the dictionary a central's delegate receives.
struct Advertisement {
    var localName: String?
    var manufacturerData: Data?
    var serviceUUIDs: [CBUUID] = []
    var solicitedUUIDs: [CBUUID] = []
    var serviceData: [CBUUID: Data] = [:]
    var txPower: Int?

    /// Reads length-type-value records; a record that runs past the end stops the reading. `localName` is the name the platform gave when the advertisement has none.
    init(raw: [UInt8], localName platformName: String?) {
        localName = platformName
        var index = 0
        while index < raw.count {
            let length = Int(raw[index])
            guard length > 0, index + length < raw.count else { break }
            let type = raw[index + 1]
            let body = Array(raw[(index + 2)...(index + length)])
            switch type {
            case 0x08, 0x09: localName = String(decoding: body, as: UTF8.self)
            case 0x0A: txPower = body.first.map { Int(Int8(bitPattern: $0)) }
            case 0xFF: manufacturerData = Data(body)
            case 0x02, 0x03: serviceUUIDs += Advertisement.uuids(body, size: 2)
            case 0x04, 0x05: serviceUUIDs += Advertisement.uuids(body, size: 4)
            case 0x06, 0x07: serviceUUIDs += Advertisement.uuids(body, size: 16)
            case 0x14: solicitedUUIDs += Advertisement.uuids(body, size: 2)
            case 0x1F: solicitedUUIDs += Advertisement.uuids(body, size: 4)
            case 0x15: solicitedUUIDs += Advertisement.uuids(body, size: 16)
            case 0x16 where body.count >= 2: serviceData[CBUUID(bytes: Array(body[0..<2].reversed()))] = Data(body[2...])
            case 0x20 where body.count >= 4: serviceData[CBUUID(bytes: Array(body[0..<4].reversed()))] = Data(body[4...])
            case 0x21 where body.count >= 16: serviceData[CBUUID(bytes: Array(body[0..<16].reversed()))] = Data(body[16...])
            default: break
            }
            index += length + 1
        }
    }

    /// UUIDs packed as little-endian groups of `size` bytes; the framework's UUIDs are most significant byte first.
    private static func uuids(_ body: [UInt8], size: Int) -> [CBUUID] {
        stride(from: 0, to: body.count - size + 1, by: size).map { CBUUID(bytes: Array(body[$0..<$0 + size].reversed())) }
    }

    /// The dictionary a delegate gets, with only the keys the advertisement had; a device is always reported as connectable.
    var dictionary: [String: Any] {
        var result: [String: Any] = [CBAdvertisementDataIsConnectable: NSNumber(value: true)]
        if let localName { result[CBAdvertisementDataLocalNameKey] = localName }
        if let manufacturerData { result[CBAdvertisementDataManufacturerDataKey] = manufacturerData }
        if !serviceUUIDs.isEmpty { result[CBAdvertisementDataServiceUUIDsKey] = serviceUUIDs }
        if !solicitedUUIDs.isEmpty { result[CBAdvertisementDataSolicitedServiceUUIDsKey] = solicitedUUIDs }
        if !serviceData.isEmpty { result[CBAdvertisementDataServiceDataKey] = serviceData }
        if let txPower { result[CBAdvertisementDataTxPowerLevelKey] = NSNumber(value: txPower) }
        return result
    }
}
