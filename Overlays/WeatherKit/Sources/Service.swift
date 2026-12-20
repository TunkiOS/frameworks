// WeatherService, the queries it answers and the forecasts it returns. The
// data comes from Open-Meteo, which needs no account or key (its terms ask
// for attribution, which `WeatherService.attribution` carries).

public import CoreLocation
public import Foundation

// MARK: - Forecasts

/// A time-ordered list of weather entries with their metadata.
public struct Forecast<Element>: RandomAccessCollection, Codable, Equatable, Sendable
    where Element: Decodable, Element: Encodable, Element: Equatable, Element: Sendable {
    /// The type of a position.
    public typealias Index = Int
    /// The entries, in time order.
    public var forecast: [Element]
    /// Where and when the data came from.
    public var metadata: WeatherMetadata
    /// The first position.
    public var startIndex: Int { forecast.startIndex }
    /// One past the last position.
    public var endIndex: Int { forecast.endIndex }
    /// The entry at a position.
    public subscript(position: Int) -> Element { forecast[position] }
}

extension Forecast where Element == MinuteWeather {
    /// A text summary; empty, as no minute data is offered.
    public var summary: String { "" }
}

/// All the weather data for a place.
public struct Weather: Codable, Equatable, Sendable {
    /// The weather now.
    public var currentWeather: CurrentWeather
    /// The minute-by-minute forecast, when available.
    public var minuteForecast: Forecast<MinuteWeather>?
    /// The hour-by-hour forecast.
    public var hourlyForecast: Forecast<HourWeather>
    /// The day-by-day forecast.
    public var dailyForecast: Forecast<DayWeather>
    /// Active alerts, when available.
    public var weatherAlerts: [WeatherAlert]?
    /// What kinds of data are available.
    public var availability: WeatherAvailability
}

// MARK: - Queries

/// A choice of one part of the weather to fetch.
public struct WeatherQuery<T> {
    let extract: @Sendable (Weather) -> T

    /// Selects the current data.
    public static var current: WeatherQuery<CurrentWeather> { WeatherQuery<CurrentWeather> { $0.currentWeather } }
    /// Selects the minute data.
    public static var minute: WeatherQuery<Forecast<MinuteWeather>?> { WeatherQuery<Forecast<MinuteWeather>?> { $0.minuteForecast } }
    /// Selects the hourly data.
    public static var hourly: WeatherQuery<Forecast<HourWeather>> { WeatherQuery<Forecast<HourWeather>> { $0.hourlyForecast } }
    /// Selects the daily data.
    public static var daily: WeatherQuery<Forecast<DayWeather>> { WeatherQuery<Forecast<DayWeather>> { $0.dailyForecast } }
    /// Selects the alerts data.
    public static var alerts: WeatherQuery<[WeatherAlert]?> { WeatherQuery<[WeatherAlert]?> { $0.weatherAlerts } }
    /// Selects the availability data.
    public static var availability: WeatherQuery<WeatherAvailability> { WeatherQuery<WeatherAvailability> { $0.availability } }
}

extension WeatherQuery: Sendable {}

extension WeatherQuery where T == Forecast<DayWeather> {
    /// Selects the days that start in the given range.
    public static func daily(startDate: Date, endDate: Date) -> WeatherQuery<T> {
        WeatherQuery<T> { weather in
            var days = weather.dailyForecast
            days.forecast = days.forecast.filter { $0.date >= startDate && $0.date <= endDate }
            return days
        }
    }
}

extension WeatherQuery where T == Forecast<HourWeather> {
    /// Selects the hours that start in the given range.
    public static func hourly(startDate: Date, endDate: Date) -> WeatherQuery<T> {
        WeatherQuery<T> { weather in
            var hours = weather.hourlyForecast
            hours.forecast = hours.forecast.filter { $0.date >= startDate && $0.date <= endDate }
            return hours
        }
    }
}

// MARK: - The service

/// The entry point for fetching weather.
final public class WeatherService: @unchecked Sendable {
    /// A shared service.
    public static let shared = WeatherService()

    /// Creates a service.
    public convenience init() { self.init(backend: OpenMeteo()) }

    private let backend: OpenMeteo

    private init(backend: OpenMeteo) { self.backend = backend }

    /// The provider's attribution to show with the data.
    final public var attribution: WeatherAttribution {
        get async throws { backend.attribution }
    }

    /// Fetches all the weather for a location.
    final public func weather(for location: CLLocation) async throws -> Weather {
        try await backend.weather(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T>(for location: CLLocation, including dataSet: WeatherQuery<T>) async throws -> T where T: Sendable {
        dataSet.extract(try await weather(for: location))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T1, T2>(for location: CLLocation, including dataSet1: WeatherQuery<T1>, _ dataSet2: WeatherQuery<T2>) async throws
        -> (T1, T2) where T1: Sendable, T2: Sendable {
        let weather = try await weather(for: location)
        return (dataSet1.extract(weather), dataSet2.extract(weather))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T1, T2, T3>(for location: CLLocation, including dataSet1: WeatherQuery<T1>, _ dataSet2: WeatherQuery<T2>,
                                          _ dataSet3: WeatherQuery<T3>) async throws -> (T1, T2, T3)
        where T1: Sendable, T2: Sendable, T3: Sendable {
        let weather = try await weather(for: location)
        return (dataSet1.extract(weather), dataSet2.extract(weather), dataSet3.extract(weather))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T1, T2, T3, T4>(for location: CLLocation, including dataSet1: WeatherQuery<T1>, _ dataSet2: WeatherQuery<T2>,
                                              _ dataSet3: WeatherQuery<T3>, _ dataSet4: WeatherQuery<T4>) async throws -> (T1, T2, T3, T4)
        where T1: Sendable, T2: Sendable, T3: Sendable, T4: Sendable {
        let weather = try await weather(for: location)
        return (dataSet1.extract(weather), dataSet2.extract(weather), dataSet3.extract(weather), dataSet4.extract(weather))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T1, T2, T3, T4, T5>(for location: CLLocation, including dataSet1: WeatherQuery<T1>, _ dataSet2: WeatherQuery<T2>,
                                                  _ dataSet3: WeatherQuery<T3>, _ dataSet4: WeatherQuery<T4>,
                                                  _ dataSet5: WeatherQuery<T5>) async throws -> (T1, T2, T3, T4, T5)
        where T1: Sendable, T2: Sendable, T3: Sendable, T4: Sendable, T5: Sendable {
        let weather = try await weather(for: location)
        return (dataSet1.extract(weather), dataSet2.extract(weather), dataSet3.extract(weather), dataSet4.extract(weather),
                dataSet5.extract(weather))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<T1, T2, T3, T4, T5, T6>(for location: CLLocation, including dataSet1: WeatherQuery<T1>,
                                                      _ dataSet2: WeatherQuery<T2>, _ dataSet3: WeatherQuery<T3>,
                                                      _ dataSet4: WeatherQuery<T4>, _ dataSet5: WeatherQuery<T5>,
                                                      _ dataSet6: WeatherQuery<T6>) async throws -> (T1, T2, T3, T4, T5, T6)
        where T1: Sendable, T2: Sendable, T3: Sendable, T4: Sendable, T5: Sendable, T6: Sendable {
        let weather = try await weather(for: location)
        return (dataSet1.extract(weather), dataSet2.extract(weather), dataSet3.extract(weather), dataSet4.extract(weather),
                dataSet5.extract(weather), dataSet6.extract(weather))
    }

    /// Fetches the weather for a location and returns the parts the queries pick.
    @preconcurrency
    final public func weather<each T>(for location: CLLocation, including dataSet: repeat WeatherQuery<each T>) async throws
        -> (repeat each T) where repeat each T: Sendable {
        let weather = try await weather(for: location)
        return (repeat (each dataSet).extract(weather))
    }
}
