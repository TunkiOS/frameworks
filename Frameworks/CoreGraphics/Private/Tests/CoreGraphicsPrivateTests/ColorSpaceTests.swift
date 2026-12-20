import CoreGraphicsPrivate
import Foundation
import Testing

@Test func namedColorSpaces() throws {
    let srgb = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceSRGB"))
    #expect(srgb.model == 1 && srgb.components == 3)
    #expect(!srgb.isWideGamutRGB && !srgb.usesExtendedRange)
    let extended = try #require(srgb.extendedLinearized)
    #expect(extended.name == "kCGColorSpaceExtendedLinearSRGB")
    #expect(extended.isWideGamutRGB && extended.usesExtendedRange)
    #expect(extended.standardRange.name == "kCGColorSpaceLinearSRGB")
    let pq = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceITUR_2100_PQ"))
    #expect(pq.isHDR && pq.isPQBased && pq.usesITUR2100TransferFunction)
    #expect(ColorSpaceDescriptor(named: "kCGColorSpaceITUR_2020_PQ") == pq)
    let device = try #require(ColorSpaceDescriptor.device(model: 0))
    #expect(device.name == "kCGColorSpaceDeviceGray")
    #expect(device.propertyListName == "kCGColorSpaceGenericGrayGamma2_2")
    #expect(device.iccData == nil)
}

@Test func iccProfileRoundTrip() throws {
    let srgb = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceSRGB"))
    let profile = try #require(srgb.iccData)
    #expect(ICCProfiles.model(of: profile) == 1)
    #expect(ColorSpaceDescriptor(iccData: profile)?.components == 3)
    var corrupted = profile
    corrupted[36] = 0
    #expect(ColorSpaceDescriptor(iccData: corrupted) == nil)
    let gray = try #require(ICCProfiles.calibratedGray(gamma: 2.2))
    #expect(ICCProfiles.model(of: gray) == 0)
}

@Test func providerLifetime() {
    var released = false
    var provider: DataProviderStorage? = DataProviderStorage(read: { Data([1, 2, 3]) }, release: { released = true })
    #expect(provider?.data() == Data([1, 2, 3]))
    provider = nil
    #expect(released)
}
