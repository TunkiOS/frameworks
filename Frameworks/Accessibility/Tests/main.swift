import Accessibility

// The expected values were recorded from Apple's Accessibility on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let isApples = Bundle(for: AXCustomContent.self).bundlePath.hasPrefix("/System/")
let styled = NSAttributedString(string: "Styled", attributes: [NSAttributedString.Key("mark"): "1"])

func testCustomContent() throws {
    let plain = AXCustomContent(label: "Size", value: "Large")
    check(plain.label == "Size" && plain.value == "Large" && plain.importance == .default, "plain text")
    check(plain.attributedLabel.isEqual(to: NSAttributedString(string: "Size")), "attributed text from plain text")
    let content = AXCustomContent(attributedLabel: styled, attributedValue: styled)
    content.importance = .high
    check(content.label == "Styled" && content.attributedValue.isEqual(to: styled), "plain text from attributed text")
    check((content.copy() as AnyObject) === content, "a copy is the same object")
    check(plain.isEqual(AXCustomContent(label: "Size", value: "Large")), "equal")
    check(!content.isEqual(AXCustomContent(attributedLabel: styled, attributedValue: styled)), "importance counts")
    check(!AXCustomContent(label: "Styled", value: "Styled").isEqual(AXCustomContent(attributedLabel: styled, attributedValue: styled)), "attributes count")
    check(plain.description.hasSuffix(">: label: Size, value: Large"), "description")

    let archive = try NSKeyedArchiver.archivedData(withRootObject: content, requiringSecureCoding: true)
    let objects = (try PropertyListSerialization.propertyList(from: archive, format: nil) as! [String: Any])["$objects"] as! [Any]
    check(Set((objects[1] as! [String: Any]).keys) == ["$class", "label", "value", "attributedLabel", "attributedValue", "importance"], "keys")
    let read = try NSKeyedUnarchiver.unarchivedObject(ofClass: AXCustomContent.self, from: archive)!
    check(read.isEqual(content) && read.importance == .high && read.attributedLabel.isEqual(to: styled), "archive")
}

func testAxes() {
    let axis = AXNumericDataAxisDescriptor(__title: "Year", lowerBound: 1990, upperBound: 2020, gridlinePositions: nil) { "\(Int($0))." }
    check(axis.title == "Year" && axis.__lowerBound == 1990 && axis.__upperBound == 2020, "numbers")
    check(axis.value(forKey: "gridlinePositions") == nil && axis.scaleType == .linear, "defaults")
    check(axis.valueDescriptionProvider(2000) == "2000.", "descriptions")
    axis.attributedTitle = styled
    axis.scaleType = .ln
    axis.__gridlinePositions = [2000, 2010]
    check(axis.title == "Styled", "title")
    let copy = axis.copy() as! AXNumericDataAxisDescriptor
    check(copy !== axis && copy.attributedTitle.isEqual(to: styled) && copy.__gridlinePositions == [2000, 2010] && copy.__upperBound == 2020, "copy")
    // Apple's loses it.
    check(isApples || copy.scaleType == .ln, "the copy's scale")
    axis.title = "Other"
    check(axis.attributedTitle.isEqual(to: NSAttributedString(string: "Other")) && copy.title == "Styled", "a copy is on its own")

    let names = AXCategoricalDataAxisDescriptor(title: "Fruit", categoryOrder: ["pear", "apple"])
    let namesCopy = names.copy() as! AXCategoricalDataAxisDescriptor
    check(namesCopy !== names && namesCopy.title == "Fruit" && namesCopy.categoryOrder == ["pear", "apple"], "categories")
    check(AXCategoricalDataAxisDescriptor(attributedTitle: styled, categoryOrder: []).title == "Styled", "attributed title")
}

func testSeries() {
    let number = AXDataPointValue(__number: 3), category = AXDataPointValue(__category: "pear")
    check(number.__number == 3 && number.value(forKey: "category") == nil && category.__number == 0 && category.__category == "pear", "values")
    let valueCopy = number.copy() as! AXDataPointValue
    check(valueCopy !== number && valueCopy.__number == 3 && !valueCopy.isEqual(number), "copy of a value")

    let point = AXDataPoint(__x: number, y: category, additionalValues: [number], label: "First")
    check(point.xValue === number && point.yValue === category && point.label == "First" && point.attributedLabel?.string == "First", "point")
    let copy = point.copy() as! AXDataPoint
    check(copy !== point && copy.xValue === number && copy.__additionalValues.count == 1 && copy.label == "First", "copy of a point")
    point.label = nil
    check(point.label == nil && point.attributedLabel == nil, "no label")
    let short = AXDataPoint(__x: number, y: nil)
    check(short.yValue == nil && short.label == nil && short.value(forKey: "additionalValues") == nil, "only x")

    let series = AXDataSeriesDescriptor(name: "All", isContinuous: true, dataPoints: [point])
    let seriesCopy = series.copy() as! AXDataSeriesDescriptor
    check(seriesCopy !== series && seriesCopy.name == "All" && seriesCopy.isContinuous && seriesCopy.dataPoints[0] === point, "series")
    series.name = nil
    check(series.name == "" && series.attributedName.length == 0, "a series always has a name")
}

func testCharts() {
    let x = AXCategoricalDataAxisDescriptor(title: "x", categoryOrder: ["pear"])
    let y = AXNumericDataAxisDescriptor(__title: "y", lowerBound: 0, upperBound: 1, gridlinePositions: []) { "\($0)" }
    let series = AXDataSeriesDescriptor(attributedName: styled, isContinuous: false, dataPoints: [])
    let chart = AXChartDescriptor(__title: nil, summary: nil, xAxisDescriptor: x, yAxisDescriptor: y, series: [series])
    check(chart.title == nil && chart.summary == nil && chart.contentDirection == .leftToRight && chart.contentFrame == .zero, "defaults")
    check(chart.__xAxis === x && chart.yAxis === y && chart.series[0] === series && chart.__additionalAxes == nil, "parts")
    chart.title = "Sales"
    chart.summary = "Up"
    chart.contentDirection = .bottomToTop
    chart.contentFrame = CGRect(x: 1, y: 2, width: 3, height: 4)
    chart.__additionalAxes = [y]
    let copy = chart.copy() as! AXChartDescriptor
    check(copy !== chart && copy.title == "Sales" && copy.summary == "Up" && copy.series[0] === series && copy.__additionalAxes?.count == 1, "copy")
    // Apple's loses them.
    check(isApples || (copy.contentDirection == .bottomToTop && copy.contentFrame == chart.contentFrame), "the copy's place")
    let titled = AXChartDescriptor(__attributedTitle: styled, summary: "s", xAxisDescriptor: x, yAxisDescriptor: nil, additionalAxes: nil, series: [])
    check(titled.title == "Styled" && titled.yAxis == nil, "attributed title")
}

@available(macOS 15.2, *)
func testMath() {
    let two = AXMathExpressionNumber(content: "2"), x = AXMathExpressionIdentifier(content: "x")
    check(two.content == "2" && x.content == "x" && !two.isEqual(AXMathExpressionNumber(content: "2")), "leaves")
    let fraction = AXMathExpressionFraction(numeratorExpression: two, denimonatorExpression: x)
    check(fraction.numeratorExpression === two && fraction.denimonatorExpression === x, "fraction")
    let fenced = AXMathExpressionFenced(expressions: [fraction, AXMathExpressionOperator(content: "+")], open: "(", close: ")")
    check(fenced.expressions.count == 2 && fenced.openString == "(" && fenced.closeString == ")", "fenced")
    let raised = AXMathExpressionSubSuperscript(baseExpression: [x], subscriptExpressions: [], superscriptExpressions: [two])
    check((raised.value(forKey: "baseExpression") as? [AXMathExpression])?.first === x && raised.superscriptExpressions[0] === two, "the base is an array")
    let scripts = AXMathExpressionMultiscript(baseExpression: x, prescriptExpressions: [raised], postscriptExpressions: [])
    check(scripts.baseExpression === x && scripts.prescriptExpressions[0] === raised, "scripts")
    let root = AXMathExpressionRoot(radicandExpressions: [x], rootIndexExpression: two)
    check(root.radicandExpressions[0] === x && root.rootIndexExpression === two, "root")
    let around = AXMathExpressionUnderOver(baseExpression: x, underExpression: two, overExpression: root)
    check(around.underExpression === two && around.overExpression === root, "under and over")
    let cell = AXMathExpressionTableCell(expressions: [AXMathExpressionText(content: "if")])
    let tableRow = AXMathExpressionTableRow(expressions: [cell])
    check(tableRow.expressions[0] === cell, "table row")
    let table = AXMathExpressionTable(expressions: [tableRow]), row = AXMathExpressionRow(expressions: [two, x])
    // Apple's have none.
    check(isApples || (table.expressions[0] === tableRow && row.expressions[1] === x), "table and row")
}

/// What the person at a Mac has set decides what Apple's says.
func testSettings() {
    guard !isApples else { return }
    // Swift knows these through the overlay, which this program isn't built with.
    func function<T>(_ name: String, as type: T.Type) -> T { unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), name)!, to: type) }
    typealias Setting = @convention(c) () -> Bool
    check(function("AXAnimatedImagesEnabled", as: Setting.self)() && !function("AXPrefersHorizontalTextLayout", as: Setting.self)(), "settings")
    check(!function("AXAssistiveAccessEnabled", as: Setting.self)() && !function("AXShowBordersEnabled", as: Setting.self)(), "more settings")
    var error: Error?, isCalled = false
    function("AXOpenSettingsFeature", as: (@convention(c) (Int, @escaping @convention(block) (Error?) -> Void) -> Void).self)(1) {
        error = $0
        isCalled = true
    }
    let end = Date(timeIntervalSinceNow: 60)
    while !isCalled, Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check((error as NSError?)?.code == NSFeatureUnsupportedError, "there are no settings to open")
}

try testCustomContent()
testAxes()
testSeries()
testCharts()
if #available(macOS 15.2, *) { testMath() }
check(AXCustomContent.supportsSecureCoding, "secure coding")
AXLiveAudioGraph.updateValue(0.5)
testSettings()
print("Accessibility tests passed")
