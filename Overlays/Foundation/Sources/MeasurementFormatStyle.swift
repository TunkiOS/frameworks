// Measurement format styles: a measurement written by ICU's number
// formatter for units (swift-foundation's ICUMeasurementNumberFormatter),
// which takes the unit as its CLDR identifier, the width, and the usage.
// With a usage, ICU converts the value to the unit the locale prefers for
// it (miles on US roads, inches for a US person's height) and rounds it as
// CLDR's preferences say; with none (`.asProvided`) the value keeps its
// unit. A unit CLDR has no identifier for is written with its symbol.

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension Measurement where UnitType: Dimension {
    /// Writes a measurement as text: its value by a number style, its unit's
    /// name at a width, in a locale, converted to the unit preferred for a
    /// usage.
    public struct FormatStyle: Sendable {
        /// How much of the unit's name is written.
        public struct UnitWidth: Codable, Hashable, Sendable {
            /// The unit's whole name ("kilometers").
            public static var wide: Self { Self(option: .wide) }
            /// The unit's short name ("km").
            public static var abbreviated: Self { Self(option: .abbreviated) }
            /// The unit's shortest name, which may drop the space before it.
            public static var narrow: Self { Self(option: .narrow) }

            // swift-foundation's duration style reads the width as `option`.
            enum Option: Int, Codable, Hashable, Sendable {
                case wide, abbreviated, narrow
            }

            var option: Option

            var icuWidth: ICUMeasurementNumberFormatter.UnitWidth {
                switch option {
                case .wide: return .wide
                case .abbreviated: return .abbreviated
                case .narrow: return .narrow
                }
            }
        }

        /// How much of the unit's name is written.
        public var width: UnitWidth
        /// The locale the number and the unit's name are written in.
        public var locale: Locale
        /// The style the value is written with; nil leaves the precision to
        /// the usage's rounding.
        public var numberFormatStyle: FloatingPointFormatStyle<Double>?
        /// What the measurement is of, which picks the locale's unit for it;
        /// nil or `.asProvided` keeps the measurement's own unit.
        public var usage: MeasurementFormatUnitUsage<UnitType>?
        var hidesTemperatureScale: Bool

        /// A style with the given width, locale, usage and number style.
        public init(
            width: UnitWidth,
            locale: Locale = .autoupdatingCurrent,
            usage: MeasurementFormatUnitUsage<UnitType> = .general,
            numberFormatStyle: FloatingPointFormatStyle<Double>? = nil
        ) {
            self.width = width
            self.locale = locale
            self.usage = usage
            self.numberFormatStyle = numberFormatStyle
            self.hidesTemperatureScale = false
        }

        /// This style in another locale.
        public func locale(_ locale: Locale) -> Self {
            var style = self
            style.locale = locale
            return style
        }

        /// The measurement as text.
        public func format(_ measurement: Measurement<UnitType>) -> String {
            if let temperature = measurement.unit as? UnitTemperature {
                return formatTemperature(measurement.value, temperature)
            }
            // QUIRK: Apple's Foundation keeps durations and angles in their
            // own units whatever the usage ("90 minutes" for .general in
            // en_US), observed on macOS 27.0.1; ICU's default usage would
            // convert them. MeasurementFormatStyleTests pins it.
            let converts = !(measurement.unit is UnitDuration || measurement.unit is UnitAngle)
            let icuUsage = converts ? usage.flatMap(\.icuUsage) : nil
            if let identifier = MeasurementUnitIdentifiers.identifier(of: measurement.unit),
               let text = Self.icuFormat(measurement.value, unit: identifier, width: width, usage: icuUsage, numbers: numberFormatStyle, locale: locale) {
                return text
            }
            return formatBySymbol(measurement)
        }

        /// A temperature in the scale the locale uses for the usage.
        ///
        /// QUIRK: Apple's Foundation converts a temperature to the locale's
        /// scale for any usage but `.asProvided` (kelvins become degrees
        /// Celsius in fr_FR) and does not round it as ICU's usages do: 21.537
        /// °C for `.weather` in en_US is "70.7666°F", observed on macOS
        /// 27.0.1. MeasurementFormatStyleTests pins it. With the scale's
        /// name hidden, it is written with CLDR's generic temperature, the
        /// bare degree sign.
        private func formatTemperature(_ value: Double, _ unit: UnitTemperature) -> String {
            var shown = Measurement<UnitTemperature>(value: value, unit: unit)
            if let usage = usage as? MeasurementFormatUnitUsage<UnitTemperature>, usage != .asProvided {
                let scale = UnitTemperature(forLocale: locale, usage: usage)
                shown.convert(to: scale.symbol == UnitTemperature.fahrenheit.symbol ? .fahrenheit : .celsius)
            }
            let identifier = hidesTemperatureScale ? "temperature-generic" : MeasurementUnitIdentifiers.identifier(of: shown.unit)
            if let identifier,
               let text = Self.icuFormat(shown.value, unit: identifier, width: width, usage: nil, numbers: numberFormatStyle, locale: locale) {
                return text
            }
            return hidesTemperatureScale ? numbers.format(shown.value) + "°" : numbers.format(shown.value) + " " + shown.unit.symbol
        }

        /// A unit CLDR does not name: the value, a space and the unit's
        /// symbol, at every width.
        private func formatBySymbol(_ measurement: Measurement<UnitType>) -> String {
            numbers.format(measurement.value) + " " + measurement.unit.symbol
        }

        private var numbers: FloatingPointFormatStyle<Double> {
            (numberFormatStyle ?? FloatingPointFormatStyle<Double>()).locale(locale)
        }

        private static func icuFormat(_ value: Double, unit: String, width: UnitWidth,
                                      usage: ICUMeasurementNumberFormatter.Usage?,
                                      numbers: FloatingPointFormatStyle<Double>?, locale: Locale) -> String? {
            let skeleton = ICUMeasurementNumberFormatter.skeleton("measure-unit/" + unit, width: width.icuWidth, usage: usage, numberFormatStyle: numbers)
            return ICUMeasurementNumberFormatter.create(for: skeleton, locale: locale)?.format(value)
        }
    }

    /// The measurement written in the given style.
    public func formatted<S>(_ style: S) -> S.FormatOutput where S: Foundation.FormatStyle, S.FormatInput == Self {
        style.format(self)
    }

    /// The measurement written with the abbreviated unit name, in the
    /// current locale's unit for it.
    public func formatted() -> String {
        FormatStyle(width: .abbreviated).format(self)
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension Measurement.FormatStyle: Foundation.FormatStyle {}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension Measurement.FormatStyle where UnitType == UnitTemperature {
    /// Whether a temperature is written with a bare degree sign, without
    /// its scale ("21°" rather than "21°C").
    public var hidesScaleName: Bool {
        get { hidesTemperatureScale }
        set { hidesTemperatureScale = newValue }
    }

    /// A temperature style, which can leave the scale's name out.
    public init(
        width: UnitWidth = .abbreviated,
        locale: Locale = .autoupdatingCurrent,
        usage: MeasurementFormatUnitUsage<UnitType> = .general,
        hidesScaleName: Bool = false,
        numberFormatStyle: FloatingPointFormatStyle<Double>? = nil
    ) {
        self.init(width: width, locale: locale, usage: usage, numberFormatStyle: numberFormatStyle)
        hidesTemperatureScale = hidesScaleName
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension FormatStyle {
    /// A measurement style with the given width, usage and number style.
    public static func measurement<UnitType: Dimension>(
        width: Measurement<UnitType>.FormatStyle.UnitWidth,
        usage: MeasurementFormatUnitUsage<UnitType> = .general,
        numberFormatStyle: FloatingPointFormatStyle<Double>? = nil
    ) -> Self where Self == Measurement<UnitType>.FormatStyle {
        Self(width: width, usage: usage, numberFormatStyle: numberFormatStyle)
    }

    /// A temperature style, which can leave the scale's name out.
    public static func measurement(
        width: Measurement<UnitTemperature>.FormatStyle.UnitWidth = .abbreviated,
        usage: MeasurementFormatUnitUsage<UnitTemperature> = .general,
        hidesScaleName: Bool = false,
        numberFormatStyle: FloatingPointFormatStyle<Double>? = nil
    ) -> Self where Self == Measurement<UnitTemperature>.FormatStyle {
        Self(width: width, usage: usage, hidesScaleName: hidesScaleName, numberFormatStyle: numberFormatStyle)
    }
}

extension MeasurementFormatUnitUsage {
    /// The usage as ICU names it; nil keeps the measurement's unit.
    var icuUsage: ICUMeasurementNumberFormatter.Usage? {
        switch option {
        case .asProvided: return nil
        case .general: return .general
        // Workouts burn food energy: Calories in en_US, as Apple's
        // Foundation writes them (observed on macOS 27.0.1).
        case .workout: return .food
        case .person, .personWeight: return .person
        case .weather: return .weather
        case .road: return .road
        case .personHeight: return .personHeight
        case .food: return .food
        case .focalLength: return .focalLength
        case .rainfall: return .rainfall
        case .snowfall: return .snowfall
        case .liquid: return .fluid
        case .wind: return .wind
        case .visibility: return .visibility
        case .barometric: return .barometric
        }
    }
}

/// The CLDR identifiers ("length-kilometer") of Foundation's units. A unit
/// is known by its class, its symbol and its conversion, as two units can
/// share a symbol (the US and imperial gallons).
enum MeasurementUnitIdentifiers {
    private struct Entry: @unchecked Sendable {
        let unit: Dimension
        let identifier: String
    }

    private static func entries(_ category: String, _ units: [(Dimension, String)]) -> [Entry] {
        units.map { Entry(unit: $0.0, identifier: category + "-" + $0.1) }
    }

    // Megameters, hectometers, decameters, newtons per square meter,
    // gigapascals and kiloliters are not here: Apple's Foundation writes
    // them with their symbols at every width (observed on macOS 27.0.1).
    private static let all: [Entry] =
        entries("length", [
            (UnitLength.kilometers, "kilometer"), (UnitLength.meters, "meter"),
            (UnitLength.decimeters, "decimeter"), (UnitLength.centimeters, "centimeter"),
            (UnitLength.millimeters, "millimeter"), (UnitLength.micrometers, "micrometer"),
            (UnitLength.nanometers, "nanometer"), (UnitLength.picometers, "picometer"),
            (UnitLength.inches, "inch"), (UnitLength.feet, "foot"), (UnitLength.yards, "yard"),
            (UnitLength.miles, "mile"), (UnitLength.scandinavianMiles, "mile-scandinavian"),
            (UnitLength.lightyears, "light-year"), (UnitLength.nauticalMiles, "nautical-mile"),
            (UnitLength.fathoms, "fathom"), (UnitLength.furlongs, "furlong"),
            (UnitLength.astronomicalUnits, "astronomical-unit"), (UnitLength.parsecs, "parsec"),
        ])
        + entries("temperature", [
            (UnitTemperature.celsius, "celsius"), (UnitTemperature.fahrenheit, "fahrenheit"),
            (UnitTemperature.kelvin, "kelvin"),
        ])
        + entries("speed", [
            (UnitSpeed.metersPerSecond, "meter-per-second"), (UnitSpeed.kilometersPerHour, "kilometer-per-hour"),
            (UnitSpeed.milesPerHour, "mile-per-hour"), (UnitSpeed.knots, "knot"),
        ])
        + entries("pressure", [
            (UnitPressure.megapascals, "megapascal"), (UnitPressure.kilopascals, "kilopascal"),
            (UnitPressure.hectopascals, "hectopascal"), (UnitPressure.inchesOfMercury, "inch-ofhg"),
            (UnitPressure.bars, "bar"), (UnitPressure.millibars, "millibar"),
            (UnitPressure.millimetersOfMercury, "millimeter-ofhg"),
            (UnitPressure.poundsForcePerSquareInch, "pound-force-per-square-inch"),
        ])
        + entries("mass", [
            (UnitMass.kilograms, "kilogram"), (UnitMass.grams, "gram"), (UnitMass.milligrams, "milligram"),
            (UnitMass.micrograms, "microgram"), (UnitMass.metricTons, "tonne"), (UnitMass.shortTons, "ton"),
            (UnitMass.pounds, "pound"), (UnitMass.ounces, "ounce"), (UnitMass.stones, "stone"),
            (UnitMass.carats, "carat"), (UnitMass.ouncesTroy, "ounce-troy"),
        ])
        + entries("energy", [
            (UnitEnergy.kilojoules, "kilojoule"), (UnitEnergy.joules, "joule"),
            (UnitEnergy.kilocalories, "kilocalorie"), (UnitEnergy.calories, "calorie"),
            (UnitEnergy.kilowattHours, "kilowatt-hour"),
        ])
        + entries("duration", [
            (UnitDuration.hours, "hour"), (UnitDuration.minutes, "minute"), (UnitDuration.seconds, "second"),
            (UnitDuration.milliseconds, "millisecond"), (UnitDuration.microseconds, "microsecond"),
            (UnitDuration.nanoseconds, "nanosecond"),
        ])
        + entries("volume", [
            (UnitVolume.liters, "liter"), (UnitVolume.milliliters, "milliliter"),
            (UnitVolume.centiliters, "centiliter"), (UnitVolume.deciliters, "deciliter"),
            (UnitVolume.megaliters, "megaliter"), (UnitVolume.cubicMeters, "cubic-meter"),
            (UnitVolume.cubicCentimeters, "cubic-centimeter"), (UnitVolume.cubicKilometers, "cubic-kilometer"),
            (UnitVolume.cubicInches, "cubic-inch"), (UnitVolume.cubicFeet, "cubic-foot"),
            (UnitVolume.cubicYards, "cubic-yard"), (UnitVolume.cubicMiles, "cubic-mile"),
            (UnitVolume.acreFeet, "acre-foot"), (UnitVolume.bushels, "bushel"),
            (UnitVolume.teaspoons, "teaspoon"), (UnitVolume.tablespoons, "tablespoon"),
            (UnitVolume.fluidOunces, "fluid-ounce"), (UnitVolume.cups, "cup"),
            // QUIRK: Apple's Foundation writes UnitVolume.pints (the US pint)
            // with CLDR's metric pint names ("2 metric pints"), observed on
            // macOS 27.0.1; MeasurementFormatStyleTests pins it.
            (UnitVolume.pints, "pint-metric"),
            (UnitVolume.quarts, "quart"), (UnitVolume.gallons, "gallon"),
            (UnitVolume.imperialGallons, "gallon-imperial"), (UnitVolume.metricCups, "cup-metric"),
        ])
        + entries("area", [
            (UnitArea.squareKilometers, "square-kilometer"), (UnitArea.squareMeters, "square-meter"),
            (UnitArea.squareCentimeters, "square-centimeter"), (UnitArea.squareInches, "square-inch"),
            (UnitArea.squareFeet, "square-foot"), (UnitArea.squareYards, "square-yard"),
            (UnitArea.squareMiles, "square-mile"), (UnitArea.acres, "acre"), (UnitArea.hectares, "hectare"),
        ])
        + entries("angle", [
            (UnitAngle.degrees, "degree"), (UnitAngle.radians, "radian"), (UnitAngle.arcMinutes, "arc-minute"),
            (UnitAngle.arcSeconds, "arc-second"), (UnitAngle.revolutions, "revolution"),
        ])

    static func identifier(of unit: Dimension) -> String? {
        let zero = unit.converter.baseUnitValue(fromValue: 0)
        let one = unit.converter.baseUnitValue(fromValue: 1)
        return all.first { entry in
            type(of: entry.unit) == type(of: unit) && entry.unit.symbol == unit.symbol
                && entry.unit.converter.baseUnitValue(fromValue: 0) == zero
                && entry.unit.converter.baseUnitValue(fromValue: 1) == one
        }?.identifier
    }
}
