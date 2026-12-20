import Testing
import Silica
@testable import CoreGraphicsPrivate

@Test func gradientLocationsAndValidation() throws {
    let space = try #require(ColorSpaceDescriptor.device(model: 1))
    let components: [Double] = [1,0,0,1, 0,0,1,1]
    let gradient = try #require(GradientValue(space: space, components: components, count: 2, locations: [0.8, 0.2]))
    #expect(gradient.locations == [0.2, 0.8])
    #expect(gradient.colors[0].components == [0,0,1,1])
    #expect(gradient.contentHeadroom == 1)
    #expect(GradientValue(space: space, components: components, count: 2, locations: [-0.1, 1]) == nil)
    #expect(GradientValue(space: space, components: [1,0,0,1], count: 1) == nil)
    #expect(GradientValue(space: space, components: components, count: 2, headroom: 0) == nil)
    let extended = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceExtendedSRGB"))
    #expect(GradientValue(space: extended, components: components, count: 2)?.contentHeadroom == 0)
    #expect(GradientValue(space: extended, components: components, count: 2, headroom: 0.5)?.contentHeadroom == 1)
    #expect(GradientValue(space: extended, components: components, count: 2, headroom: 2)?.contentHeadroom == 2)
}

@Test func callbackBoundsAndOwnership() throws {
    var calls = 0
    var released = 0
    do {
        let function = try #require(FunctionValue(domainDimension: 2, domain: [0, 1, -1, 1],
                                                   rangeDimension: 2, range: [0, 2, 0, 1], evaluate: { inputs in
            calls += 1
            #expect(inputs == [1, -1])
            return [inputs[0] + 3, inputs[1]]
        }, release: { released += 1 }))
        #expect(calls == 0 && released == 0)
        #expect(function([3, -2]) == [2, 0])
        #expect(function([1]) == nil)
        #expect(calls == 1 && released == 0)
    }
    #expect(released == 1)
}

@Test func shadingSamplesOnDemand() throws {
    let space = try #require(ColorSpaceDescriptor.device(model: 1))
    var calls = 0
    var released = 0
    var function: FunctionValue? = FunctionValue(domainDimension: 1, domain: nil, rangeDimension: 4, range: nil,
                                                  evaluate: { input in
        calls += 1
        return [input[0], 0, 1 - input[0], 1]
    }, release: { released += 1 })
    do {
        let callback = try #require(function)
        let shading = try #require(ShadingValue(space: space, function: callback,
                                               geometry: .axial(.zero, Point(x: 4, y: 0)), extendStart: false, extendEnd: true))
        function = nil
        #expect(calls == 0 && released == 0)
        #expect(shading.options == .drawsAfterEndLocation)
        let gradient = try #require(shading.gradient(samples: 4))
        #expect(calls == 5)
        #expect(gradient.stops.count == 5)
        #expect(gradient.stops.first?.color.blue == 1)
        #expect(gradient.stops.last?.color.red == 1)
    }
    #expect(released == 1)
}
