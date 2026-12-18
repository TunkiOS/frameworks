// WeatherKit's weather data: the values a forecast is made of. The
// declarations follow the iOS SDK's WeatherKit interface (frozen enums and
// their cases) so apps built against Apple's bind to them by the same
// symbols; the layouts of the others are this framework's, which the
// interface leaves to it.

public import CoreLocation
public import Foundation

// MARK: - Conditions

/// A kind of weather.
public enum WeatherCondition: String, CaseIterable, CustomStringConvertible, Hashable, Codable, Sendable {
    /// The weather is blizzard.
    case blizzard
    /// The weather is blowing dust.
    case blowingDust
    /// The weather is blowing snow.
    case blowingSnow
    /// The weather is breezy.
    case breezy
    /// The weather is clear.
    case clear
    /// The weather is cloudy.
    case cloudy
    /// The weather is drizzle.
    case drizzle
    /// The weather is flurries.
    case flurries
    /// The weather is foggy.
    case foggy
    /// The weather is freezing drizzle.
    case freezingDrizzle
    /// The weather is freezing rain.
    case freezingRain
    /// The weather is frigid.
    case frigid
    /// The weather is hail.
    case hail
    /// The weather is haze.
    case haze
    /// The weather is heavy rain.
    case heavyRain
    /// The weather is heavy snow.
    case heavySnow
    /// The weather is hot.
    case hot
    /// The weather is hurricane.
    case hurricane
    /// The weather is isolated thunderstorms.
    case isolatedThunderstorms
    /// The weather is mostly clear.
    case mostlyClear
    /// The weather is mostly cloudy.
    case mostlyCloudy
    /// The weather is partly cloudy.
    case partlyCloudy
    /// The weather is rain.
    case rain
    /// The weather is scattered thunderstorms.
    case scatteredThunderstorms
    /// The weather is sleet.
    case sleet
    /// The weather is smoky.
    case smoky
    /// The weather is snow.
    case snow
    /// The weather is strong storms.
    case strongStorms
    /// The weather is sun flurries.
    case sunFlurries
    /// The weather is sun showers.
    case sunShowers
    /// The weather is thunderstorms.
    case thunderstorms
    /// The weather is tropical storm.
    case tropicalStorm
    /// The weather is windy.
    case windy
    /// The weather is wintry mix.
    case wintryMix

    /// A readable name.
    public var description: String {
        switch self {
        case .blizzard: "Blizzard"
        case .blowingDust: "Blowing Dust"
        case .blowingSnow: "Blowing Snow"
        case .breezy: "Breezy"
        case .clear: "Clear"
        case .cloudy: "Cloudy"
        case .drizzle: "Drizzle"
        case .flurries: "Flurries"
        case .foggy: "Foggy"
        case .freezingDrizzle: "Freezing Drizzle"
        case .freezingRain: "Freezing Rain"
        case .frigid: "Frigid"
        case .hail: "Hail"
        case .haze: "Haze"
        case .heavyRain: "Heavy Rain"
        case .heavySnow: "Heavy Snow"
        case .hot: "Hot"
        case .hurricane: "Hurricane"
        case .isolatedThunderstorms: "Isolated Thunderstorms"
        case .mostlyClear: "Mostly Clear"
        case .mostlyCloudy: "Mostly Cloudy"
        case .partlyCloudy: "Partly Cloudy"
        case .rain: "Rain"
        case .scatteredThunderstorms: "Scattered Thunderstorms"
        case .sleet: "Sleet"
        case .smoky: "Smoky"
        case .snow: "Snow"
        case .strongStorms: "Strong Storms"
        case .sunFlurries: "Sun Flurries"
        case .sunShowers: "Sun Showers"
        case .thunderstorms: "Thunderstorms"
        case .tropicalStorm: "Tropical Storm"
        case .windy: "Windy"
        case .wintryMix: "Wintry Mix"
        }
    }

    /// A name suited to be spoken.
    public var accessibilityDescription: String { description }
}

/// A kind of precipitation.
public enum Precipitation: String, CaseIterable, CustomStringConvertible, Hashable, Codable, Sendable {
    /// No precipitation.
    case none
    /// Precipitation as hail.
    case hail
    /// Precipitation as mixed.
    case mixed
    /// Precipitation as rain.
    case rain
    /// Precipitation as sleet.
    case sleet
    /// Precipitation as snow.
    case snow

    /// A readable name.
    public var description: String {
        switch self {
        case .none: "None"
        case .hail: "Hail"
        case .mixed: "Mixed"
        case .rain: "Rain"
        case .sleet: "Sleet"
        case .snow: "Snow"
        }
    }

    /// A name suited to be spoken.
    public var accessibilityDescription: String { description }
}

/// The way air pressure is changing.
public enum PressureTrend: String, CaseIterable, CustomStringConvertible, Hashable, Codable, Sendable {
    /// Pressure is going up.
    case rising
    /// Pressure is going down.
    case falling
    /// Pressure is not changing.
    case steady

    /// A readable name.
    public var description: String {
        switch self {
        case .rising: "Rising"
        case .falling: "Falling"
        case .steady: "Steady"
        }
    }

    /// A name suited to be spoken.
    public var accessibilityDescription: String { description }
}

/// How serious a weather alert is.
public enum WeatherSeverity: String, CaseIterable, CustomStringConvertible, Hashable, Codable, Sendable {
    /// Minor severity.
    case minor
    /// Moderate severity.
    case moderate
    /// Severe severity.
    case severe
    /// Extreme severity.
    case extreme
    /// Unknown severity.
    case unknown

    /// A readable name.
    public var description: String {
        switch self {
        case .minor: "Minor"
        case .moderate: "Moderate"
        case .severe: "Severe"
        case .extreme: "Extreme"
        case .unknown: "Unknown"
        }
    }

    /// A name suited to be spoken.
    public var accessibilityDescription: String { description }
}

/// A phase of the moon.
@frozen public enum MoonPhase: String, CustomStringConvertible, CaseIterable, Codable, Sendable {
    /// The new moon.
    case new
    /// The waxing crescent moon.
    case waxingCrescent
    /// The first quarter moon.
    case firstQuarter
    /// The waxing gibbous moon.
    case waxingGibbous
    /// The full moon.
    case full
    /// The waning gibbous moon.
    case waningGibbous
    /// The last quarter moon.
    case lastQuarter
    /// The waning crescent moon.
    case waningCrescent

    /// A readable name.
    public var description: String {
        switch self {
        case .new: "New"
        case .waxingCrescent: "Waxing Crescent"
        case .firstQuarter: "First Quarter"
        case .waxingGibbous: "Waxing Gibbous"
        case .full: "Full"
        case .waningGibbous: "Waning Gibbous"
        case .lastQuarter: "Last Quarter"
        case .waningCrescent: "Waning Crescent"
        }
    }

    /// A name suited to be spoken.
    public var accessibilityDescription: String { description }

    /// The name of an SF Symbol that depicts the condition.
    public var symbolName: String {
        switch self {
        case .new: "moonphase.new.moon"
        case .waxingCrescent: "moonphase.waxing.crescent"
        case .firstQuarter: "moonphase.first.quarter"
        case .waxingGibbous: "moonphase.waxing.gibbous"
        case .full: "moonphase.full.moon"
        case .waningGibbous: "moonphase.waning.gibbous"
        case .lastQuarter: "moonphase.last.quarter"
        case .waningCrescent: "moonphase.waning.crescent"
        }
    }
}

// MARK: - Values

/// Wind speed, bearing and gusts.
public struct Wind: Codable, Equatable, Sendable {
    /// The wind direction as one of sixteen compass points.
    public var compassDirection: Wind.CompassDirection
    /// The bearing the wind blows from, as an angle.
    public var direction: Measurement<UnitAngle>
    /// The sustained wind speed.
    public var speed: Measurement<UnitSpeed>
    /// The peak gust speed, when known.
    public var gust: Measurement<UnitSpeed>?

    /// A point of the compass.
    @frozen public enum CompassDirection: String, Codable, CaseIterable, CustomStringConvertible, Sendable {
        /// The north point.
        case north
        /// The north northeast point.
        case northNortheast
        /// The northeast point.
        case northeast
        /// The east northeast point.
        case eastNortheast
        /// The east point.
        case east
        /// The east southeast point.
        case eastSoutheast
        /// The southeast point.
        case southeast
        /// The south southeast point.
        case southSoutheast
        /// The south point.
        case south
        /// The south southwest point.
        case southSouthwest
        /// The southwest point.
        case southwest
        /// The west southwest point.
        case westSouthwest
        /// The west point.
        case west
        /// The west northwest point.
        case westNorthwest
        /// The northwest point.
        case northwest
        /// The north northwest point.
        case northNorthwest

        /// The short letters for the compass point.
        public var abbreviation: String {
            switch self {
            case .north: "N"
            case .northNortheast: "NNE"
            case .northeast: "NE"
            case .eastNortheast: "ENE"
            case .east: "E"
            case .eastSoutheast: "ESE"
            case .southeast: "SE"
            case .southSoutheast: "SSE"
            case .south: "S"
            case .southSouthwest: "SSW"
            case .southwest: "SW"
            case .westSouthwest: "WSW"
            case .west: "W"
            case .westNorthwest: "WNW"
            case .northwest: "NW"
            case .northNorthwest: "NNW"
            }
        }

        /// A readable name.
        public var description: String {
            switch self {
            case .north: "North"
            case .northNortheast: "North-Northeast"
            case .northeast: "Northeast"
            case .eastNortheast: "East-Northeast"
            case .east: "East"
            case .eastSoutheast: "East-Southeast"
            case .southeast: "Southeast"
            case .southSoutheast: "South-Southeast"
            case .south: "South"
            case .southSouthwest: "South-Southwest"
            case .southwest: "Southwest"
            case .westSouthwest: "West-Southwest"
            case .west: "West"
            case .westNorthwest: "West-Northwest"
            case .northwest: "Northwest"
            case .northNorthwest: "North-Northwest"
            }
        }

        /// A name suited to be spoken.
        public var accessibilityDescription: String { description }
    }
}

/// An ultraviolet index and its exposure band.
public struct UVIndex: Codable, Equatable, Sendable {
    /// The index as a whole number.
    public var value: Int
    /// The exposure band the value falls in.
    public var category: UVIndex.ExposureCategory

    /// A band of ultraviolet exposure.
    @frozen public enum ExposureCategory: String, Codable, Comparable, CustomStringConvertible, CaseIterable, Sendable {
        /// Low exposure.
        case low
        /// Moderate exposure.
        case moderate
        /// High exposure.
        case high
        /// Very high exposure.
        case veryHigh
        /// Extreme exposure.
        case extreme

        /// The index values in this category.
        public var rangeValue: ClosedRange<Int> {
            switch self {
            case .low: 0...2
            case .moderate: 3...5
            case .high: 6...7
            case .veryHigh: 8...10
            case .extreme: 11...Int.max
            }
        }

        /// A readable name.
        public var description: String {
            switch self {
            case .low: "Low"
            case .moderate: "Moderate"
            case .high: "High"
            case .veryHigh: "Very High"
            case .extreme: "Extreme"
            }
        }

        /// A name suited to be spoken.
        public var accessibilityDescription: String { description }

        /// Orders categories from lowest to highest.
        public static func < (lhs: ExposureCategory, rhs: ExposureCategory) -> Bool {
            allCases.firstIndex(of: lhs)! < allCases.firstIndex(of: rhs)!
        }
    }
}

/// Cloud cover in each of three layers.
public struct CloudCoverByAltitude: Codable, Equatable, Sendable {
    /// Cloud cover in the low layer, from 0 to 1.
    public var low: Double
    /// Cloud cover in the middle layer, from 0 to 1.
    public var medium: Double
    /// Cloud cover in the high layer, from 0 to 1.
    public var high: Double
}

/// The times of the sun's events in a day.
public struct SunEvents: Codable, Equatable, Sendable {
    /// When the sun reaches 18 degrees below the horizon before sunrise.
    public var astronomicalDawn: Date?
    /// When the sun reaches 12 degrees below the horizon before sunrise.
    public var nauticalDawn: Date?
    /// When the sun reaches 6 degrees below the horizon before sunrise.
    public var civilDawn: Date?
    /// When the upper edge of the sun crosses the horizon going up.
    public var sunrise: Date?
    /// When the sun is highest in the sky.
    public var solarNoon: Date?
    /// When the upper edge of the sun crosses the horizon going down.
    public var sunset: Date?
    /// When the sun reaches 6 degrees below the horizon after sunset.
    public var civilDusk: Date?
    /// When the sun reaches 12 degrees below the horizon after sunset.
    public var nauticalDusk: Date?
    /// When the sun reaches 18 degrees below the horizon after sunset.
    public var astronomicalDusk: Date?
    /// When the sun is lowest below the horizon.
    public var solarMidnight: Date?
}

/// The moon's phase and its rise and set.
public struct MoonEvents: Codable, Equatable, Sendable {
    /// The moon's phase.
    public var phase: MoonPhase
    /// When the moon rises, if it does that day.
    public var moonrise: Date?
    /// When the moon sets, if it does that day.
    public var moonset: Date?
}

/// Snow, measured as depth of snow and as water.
public struct SnowfallAmount: Codable, Equatable, Sendable {
    /// The depth of snow lying as it fell, as a length.
    public var amount: Measurement<UnitLength>
    /// The snowfall, as a depth of snow.
    public var snowfallAmount: Measurement<UnitLength>
}

/// Precipitation amounts, one per kind.
public struct PrecipitationAmountByType: Codable, Equatable, Sendable {
    /// The hail, as a depth of water.
    public var hail: Measurement<UnitLength>
    /// The mixed precipitation, as a depth of water.
    public var mixed: Measurement<UnitLength>
    /// The rain, as a depth of water.
    public var rainfall: Measurement<UnitLength>
    /// The sleet, as a depth of water.
    public var sleet: Measurement<UnitLength>
    /// The kind of precipitation expected.
    public var precipitation: Measurement<UnitLength>
    /// The snowfall, as a depth of snow.
    public var snowfallAmount: SnowfallAmount
}

// MARK: - Metadata and attribution

/// When data was fetched and where it is for.
public struct WeatherMetadata: Codable, Equatable, Sendable {
    /// The time the values are for.
    public var date: Date
    /// When the data should be fetched again.
    public var expirationDate: Date
    var latitude: Double
    var longitude: Double

    /// The place the data is for.
    public var location: CLLocation { CLLocation(latitude: latitude, longitude: longitude) }
}

/// The credit a data provider asks apps to show.
public struct WeatherAttribution: Codable, Equatable, Sendable {
    /// The name of the data provider to show.
    public var serviceName: String
    /// A page with the provider's legal terms.
    public var legalPageURL: URL
    /// An image of the provider's square mark.
    public var squareMarkURL: URL
    /// An image of the provider's combined mark for dark backgrounds.
    public var combinedMarkDarkURL: URL
    /// An image of the provider's combined mark for light backgrounds.
    public var combinedMarkLightURL: URL

    /// A line of text crediting the provider.
    public var legalAttributionText: String { "Weather data by \(serviceName)" }
}

/// A failure to load weather.
public enum WeatherError: LocalizedError, Hashable, Sendable {
    /// The app may not use the weather service.
    case permissionDenied
    /// The weather could not be loaded.
    case unknown

    /// A short description of the failure.
    public var errorDescription: String? {
        switch self {
        case .permissionDenied: "Weather data isn't available to this app."
        case .unknown: "The weather couldn't be loaded."
        }
    }

    /// Why the failure happened.
    public var failureReason: String? {
        switch self {
        case .permissionDenied: "The app isn't allowed to use the weather service."
        case .unknown: "The weather service didn't answer."
        }
    }

    /// A help anchor for the failure; always nil.
    public var helpAnchor: String? { nil }

    /// What the user might try next.
    public var recoverySuggestion: String? {
        switch self {
        case .permissionDenied: "Check the app's WeatherKit access."
        case .unknown: "Try again later."
        }
    }
}

// MARK: - Weather by the minute, hour and day

/// The weather for one minute.
public struct MinuteWeather: Codable, Equatable, Sendable {
    /// The time the values are for.
    public var date: Date
    /// The kind of precipitation expected.
    public var precipitation: Precipitation
    /// The chance of precipitation, from 0 to 1.
    public var precipitationChance: Double
    /// How hard it is precipitating, as a rate.
    public var precipitationIntensity: Measurement<UnitSpeed>
}

/// The weather for one hour.
public struct HourWeather: Codable, Equatable, Sendable {
    /// The time the values are for.
    public var date: Date
    /// The fraction of sky covered by cloud, from 0 to 1.
    public var cloudCover: Double
    /// Cloud cover split by layer.
    public var cloudCoverByAltitude: CloudCoverByAltitude
    /// The overall weather condition.
    public var condition: WeatherCondition
    /// The name of an SF Symbol that depicts the condition.
    public var symbolName: String
    /// The dew point temperature.
    public var dewPoint: Measurement<UnitTemperature>
    /// The relative humidity, from 0 to 1.
    public var humidity: Double
    /// Whether the sun is up.
    public var isDaylight: Bool
    /// The kind of precipitation expected.
    public var precipitation: Precipitation
    /// The chance of precipitation, from 0 to 1.
    public var precipitationChance: Double
    /// The amount of precipitation, as a depth of water.
    public var precipitationAmount: Measurement<UnitLength>
    /// The snowfall, as a depth of snow.
    public var snowfallAmount: Measurement<UnitLength>
    /// The sea-level air pressure.
    public var pressure: Measurement<UnitPressure>
    /// Which way the pressure is moving.
    public var pressureTrend: PressureTrend
    /// The air temperature.
    public var temperature: Measurement<UnitTemperature>
    /// The temperature as it feels.
    public var apparentTemperature: Measurement<UnitTemperature>
    /// The ultraviolet index.
    public var uvIndex: UVIndex
    /// How far one can see.
    public var visibility: Measurement<UnitLength>
    /// The wind.
    public var wind: Wind
}

/// The forecast for part of a day.
public struct DayPartForecast: Codable, Equatable, Sendable {
    /// The fraction of sky covered by cloud, from 0 to 1.
    public var cloudCover: Double
    /// Cloud cover split by layer.
    public var cloudCoverByAltitude: CloudCoverByAltitude
    /// The overall weather condition.
    public var condition: WeatherCondition
    /// The highest temperature.
    public var highTemperature: Measurement<UnitTemperature>
    /// The lowest temperature.
    public var lowTemperature: Measurement<UnitTemperature>
    /// The kind of precipitation expected.
    public var precipitation: Precipitation
    /// The precipitation split by kind.
    public var precipitationAmountByType: PrecipitationAmountByType
    /// The chance of precipitation, from 0 to 1.
    public var precipitationChance: Double
    /// The highest relative humidity, from 0 to 1.
    public var maximumHumidity: Double
    /// The lowest relative humidity, from 0 to 1.
    public var minimumHumidity: Double
    /// The greatest visibility.
    public var maximumVisibility: Measurement<UnitLength>
    /// The least visibility.
    public var minimumVisibility: Measurement<UnitLength>
    /// The wind.
    public var wind: Wind
    /// The strongest wind speed.
    public var highWindSpeed: Measurement<UnitSpeed>
}

/// The forecast for one day.
public struct DayWeather: Codable, Equatable, Sendable {
    /// The time the values are for.
    public var date: Date
    /// The overall weather condition.
    public var condition: WeatherCondition
    /// The name of an SF Symbol that depicts the condition.
    public var symbolName: String
    /// The highest temperature.
    public var highTemperature: Measurement<UnitTemperature>
    /// When the highest temperature occurs.
    public var highTemperatureTime: Date?
    /// The lowest temperature.
    public var lowTemperature: Measurement<UnitTemperature>
    /// When the lowest temperature occurs.
    public var lowTemperatureTime: Date?
    /// The highest relative humidity, from 0 to 1.
    public var maximumHumidity: Double
    /// The lowest relative humidity, from 0 to 1.
    public var minimumHumidity: Double
    /// The kind of precipitation expected.
    public var precipitation: Precipitation
    /// The chance of precipitation, from 0 to 1.
    public var precipitationChance: Double
    /// The amount of precipitation, as a depth of water.
    public var precipitationAmount: Measurement<UnitLength> { rainfallAmount }
    /// The rain, as a depth of water.
    public var rainfallAmount: Measurement<UnitLength>
    /// The snowfall, as a depth of snow.
    public var snowfallAmount: Measurement<UnitLength>
    /// The precipitation split by kind.
    public var precipitationAmountByType: PrecipitationAmountByType
    /// The sun's events that day.
    public var sun: SunEvents
    /// The moon's events that day.
    public var moon: MoonEvents
    /// The ultraviolet index.
    public var uvIndex: UVIndex
    /// The greatest visibility.
    public var maximumVisibility: Double
    /// The least visibility.
    public var minimumVisibility: Double
    /// The wind.
    public var wind: Wind
    /// The strongest wind speed.
    public var highWindSpeed: Measurement<UnitSpeed>?
    /// The forecast for the daytime part of the day.
    public var daytimeForecast: DayPartForecast
    /// The forecast for the night that follows.
    public var overnightForecast: DayPartForecast
    /// The forecast for what remains of the day, when it is today.
    public var restOfDayForecast: DayPartForecast?

    private enum CodingKeys: String, CodingKey {
        case date, condition, symbolName, highTemperature, highTemperatureTime, lowTemperature, lowTemperatureTime
        case maximumHumidity, minimumHumidity, precipitation, precipitationChance, rainfallAmount, snowfallAmount
        case precipitationAmountByType, sun, moon, uvIndex, maximumVisibility, minimumVisibility, wind, highWindSpeed
        case daytimeForecast, overnightForecast, restOfDayForecast
    }
}

/// The weather at the present time.
public struct CurrentWeather: Codable, Equatable, Sendable {
    /// The time the values are for.
    public var date: Date
    /// The fraction of sky covered by cloud, from 0 to 1.
    public var cloudCover: Double
    /// Cloud cover split by layer.
    public var cloudCoverByAltitude: CloudCoverByAltitude
    /// The overall weather condition.
    public var condition: WeatherCondition
    /// The name of an SF Symbol that depicts the condition.
    public var symbolName: String
    /// The dew point temperature.
    public var dewPoint: Measurement<UnitTemperature>
    /// The relative humidity, from 0 to 1.
    public var humidity: Double
    /// How hard it is precipitating, as a rate.
    public var precipitationIntensity: Measurement<UnitSpeed>
    /// The sea-level air pressure.
    public var pressure: Measurement<UnitPressure>
    /// Which way the pressure is moving.
    public var pressureTrend: PressureTrend
    /// Whether the sun is up.
    public var isDaylight: Bool
    /// The air temperature.
    public var temperature: Measurement<UnitTemperature>
    /// The temperature as it feels.
    public var apparentTemperature: Measurement<UnitTemperature>
    /// The ultraviolet index.
    public var uvIndex: UVIndex
    /// How far one can see.
    public var visibility: Measurement<UnitLength>
    /// The wind.
    public var wind: Wind
    /// Where and when the data came from.
    public var metadata: WeatherMetadata
}

/// A weather alert for a region.
public struct WeatherAlert: Codable, Equatable, Sendable {
    /// A page with the alert's details.
    public var detailsURL: URL
    /// Who issued the alert.
    public var source: String
    /// A text summary; empty, as no minute data is offered.
    public var summary: String
    /// The area the alert covers.
    public var region: String?
    /// How serious the alert is.
    public var severity: WeatherSeverity
    /// Where and when the data came from.
    public var metadata: WeatherMetadata
}

/// Which kinds of weather data are available for a place.
public struct WeatherAvailability: Codable, Equatable, Sendable {
    /// Whether minute forecasts are available.
    public var minuteAvailability: WeatherAvailability.AvailabilityKind
    /// Whether weather alerts are available.
    public var alertAvailability: WeatherAvailability.AvailabilityKind

    /// Whether a kind of data can be had.
    public enum AvailabilityKind: String, Codable, Hashable, Equatable, Sendable {
        /// The data can be had.
        case available
        /// The data cannot be had right now.
        case temporarilyUnavailable
        /// The data is not offered here.
        case unsupported
        /// It is not known whether the data is offered.
        case unknown
    }
}
