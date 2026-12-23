// Measurement format styles against what Apple's Foundation writes, each
// expectation observed on macOS 27.0.1 with the same input. Run by
// Scripts/test-foundation-measurement-format.sh, against this project's
// Foundation or, with no build directory, the system's.
import Foundation

let us = Locale(identifier: "en_US"), gb = Locale(identifier: "en_GB"), fr = Locale(identifier: "fr_FR")
var failures = 0

func expect(_ actual: String, _ expected: String, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual.debugDescription), expected \(expected.debugDescription)")
    failures += 1
}

func wide<U: Dimension>(_ value: Double, _ unit: U, _ locale: Locale, _ usage: MeasurementFormatUnitUsage<U> = .general) -> String {
    Measurement(value: value, unit: unit).formatted(.measurement(width: .wide, usage: usage).locale(locale))
}

func short<U: Dimension>(_ value: Double, _ unit: U, _ locale: Locale, _ usage: MeasurementFormatUnitUsage<U> = .general) -> String {
    Measurement(value: value, unit: unit).formatted(.measurement(width: .abbreviated, usage: usage).locale(locale))
}

// Widths, and the general usage converting to the locale's unit with
// CLDR's rounding.
let fiveKilometers = Measurement(value: 5, unit: UnitLength.kilometers)
expect(fiveKilometers.formatted(.measurement(width: .abbreviated).locale(us)), "3.1 mi", "abbreviated, en_US")
expect(fiveKilometers.formatted(.measurement(width: .wide).locale(us)), "3.1 miles", "wide, en_US")
expect(fiveKilometers.formatted(.measurement(width: .narrow).locale(us)), "3.1mi", "narrow, en_US")
expect(fiveKilometers.formatted(.measurement(width: .wide).locale(fr)), "5\u{00A0}kilomètres", "wide, fr_FR")
expect(short(1.25, UnitLength.kilometers, us), "4,101 ft", "general length, short distance")
expect(short(0.000123456, UnitLength.miles, us), "7.8 in", "general length, tiny distance")
expect(short(1234.56789, UnitLength.kilometers, fr), "1\u{202F}235\u{202F}km", "general length, fr_FR")

// As provided: the measurement's own unit, ICU's default precision.
expect(short(3.14159265, UnitLength.miles, us, .asProvided), "3.141593 mi", "as provided, six digits")
expect(short(1234.56789, UnitLength.miles, us, .asProvided), "1,234.56789 mi", "as provided, grouping")
expect(short(0.000123456, UnitLength.miles, us, .asProvided), "0.000123 mi", "as provided, small value")

// Usages.
expect(short(5, UnitLength.kilometers, us, .road), "3.1 mi", "road")
expect(wide(1.5, UnitLength.feet, us, .personHeight), "18 inches", "person height")
expect(short(70, UnitMass.kilograms, us, .personWeight), "154 lb", "person weight")
expect(short(1013, UnitPressure.hectopascals, us, .barometric), "30 inHg", "barometric")
expect(short(10, UnitSpeed.metersPerSecond, us, .wind), "22 mph", "wind")
expect(short(2, UnitVolume.liters, us, .liquid), "2.1 qt", "liquid")
expect(wide(500, UnitEnergy.kilocalories, us, .food), "500 Calories", "food")
expect(wide(500, UnitEnergy.kilocalories, us, .workout), "500 Calories", "workout, en_US")
expect(wide(500, UnitEnergy.kilocalories, fr, .workout), "500\u{00A0}kilocalories", "workout, fr_FR")
expect(wide(2.345, UnitArea.acres, fr), "9\u{202F}490\u{00A0}mètres carrés", "general area")
expect(wide(12.345, UnitSpeed.knots, fr), "23\u{00A0}kilomètres par heure", "general speed")

// Durations and angles keep their units.
expect(wide(90, UnitDuration.minutes, us), "90 minutes", "duration")
expect(wide(1.23456, UnitDuration.hours, us), "1.23456 hours", "duration, fraction")
expect(wide(3, UnitAngle.degrees, us), "3 degrees", "angle")
expect(wide(1, UnitAngle.radians, us), "1 radian", "angle, singular")

// Temperatures convert to the locale's scale without rounding.
let warm = Measurement(value: 21.5, unit: UnitTemperature.celsius)
expect(warm.formatted(.measurement(width: .abbreviated, usage: .weather).locale(us)), "70.7°F", "weather")
expect(wide(21.537, UnitTemperature.celsius, us, .weather), "70.7666 degrees Fahrenheit", "weather, unrounded")
expect(short(3.10686, UnitTemperature.celsius, us), "37.592348°F", "general temperature")
expect(short(3.10686, UnitTemperature.celsius, us, .asProvided), "3.10686°C", "temperature as provided")
expect(wide(70.123, UnitTemperature.fahrenheit, fr, .person), "21,179444\u{00A0}degrés Celsius", "person temperature, fr_FR")
expect(wide(300, UnitTemperature.kelvin, fr), "26,85\u{00A0}degrés Celsius", "kelvins, fr_FR")
expect(warm.formatted(.measurement(width: .wide, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(1))).locale(gb)),
       "21.5 degrees Celsius", "number style")
expect(Measurement(value: 21.537, unit: UnitTemperature.celsius).formatted(.measurement(width: .abbreviated, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(0))).locale(us)),
       "71°F", "number style rounding")

// The scale's name hidden.
expect(warm.formatted(.measurement(usage: .weather, hidesScaleName: true).locale(us)), "70.7°", "hidden scale")
expect(warm.formatted(.measurement(usage: .asProvided, hidesScaleName: true).locale(gb)), "21.5°", "hidden scale, as provided")
expect(warm.formatted(.measurement(width: .wide, usage: .asProvided, hidesScaleName: true).locale(us)), "21.5 degrees", "hidden scale, wide")
expect(warm.formatted(.measurement(width: .wide, usage: .weather, hidesScaleName: true).locale(fr)), "21,5\u{00A0}degrés", "hidden scale, fr_FR")

// Units by name, and those CLDR does not name, by symbol.
expect(wide(2, UnitLength.scandinavianMiles, us, .asProvided), "2 miles-scandinavian", "Scandinavian miles")
expect(wide(2, UnitVolume.imperialGallons, us, .asProvided), "2 Imp. gallons", "imperial gallons")
expect(wide(2, UnitVolume.gallons, us, .asProvided), "2 gallons", "US gallons")
expect(wide(2, UnitVolume.pints, us, .asProvided), "2 metric pints", "pints")
expect(wide(2, UnitMass.ouncesTroy, us, .asProvided), "2 troy ounces", "troy ounces")
expect(wide(2, UnitLength.megameters, us, .asProvided), "2 Mm", "megameters")
expect(wide(2, UnitPressure.newtonsPerMetersSquared, us, .asProvided), "2 N/m²", "newtons per square meter")
expect(wide(2, UnitVolume.kiloliters, us, .asProvided), "2 kL", "kiloliters")

if failures > 0 {
    print("\(failures) failed")
    exit(1)
}
print("measurement format styles: all passed")
