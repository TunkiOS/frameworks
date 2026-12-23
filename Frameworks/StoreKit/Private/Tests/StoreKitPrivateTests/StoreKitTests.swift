import StoreKitPrivate
import Testing

@Test func payments() {
    var list = PaymentList()
    let one = list.add(), two = list.add()
    #expect(list.transactions == [one, two] && list.state(one) == .purchasing && list.finish(one) == .purchasing)
    #expect(list.end(one, .failed) && !list.end(one, .purchased) && list.state(one) == .failed)
    #expect(list.finish(one) == .finished && list.finish(one) == .notThere && !list.end(one, .failed) && list.transactions == [two])
    #expect(list.end(two, .deferred) && list.end(two, .purchased) && list.state(two) == .purchased)
}

@Test func conversionValues() {
    #expect(AdAttribution.check(conversionValue: 0) == nil && AdAttribution.check(conversionValue: 63) == nil)
    #expect(AdAttribution.check(conversionValue: 64) == .invalidConversionValue && AdAttribution.check(conversionValue: -1) == .invalidConversionValue)
}

@Test func impressions() {
    var attribution = AdAttribution(), ad = AdAttribution.Impression()
    #expect(attribution.begin(ad) == .adNetworkMissing)
    ad.network = "example.skadnetwork"
    #expect(attribution.begin(ad) == .missingValue)
    (ad.identifier, ad.signature, ad.version, ad.sourceApp, ad.advertisedApp, ad.timestamp) = ("a", "b", "3.0", 1, 2, 3)
    #expect(attribution.begin(ad) == .missingValue)
    ad.campaign = 101
    #expect(attribution.begin(ad) == .invalidCampaign)
    ad.campaign = 100
    #expect(attribution.end(ad) == .impressionNotFound && attribution.begin(ad) == nil && attribution.end(ad) == nil && attribution.end(ad) == .impressionNotFound)
    ad.version = "4.0"
    #expect(attribution.begin(ad) == .missingValue)
    ad.source = 10000
    #expect(attribution.begin(ad) == .invalidCampaign)
    ad.source = 9999
    #expect(attribution.begin(ad) == nil)
}
