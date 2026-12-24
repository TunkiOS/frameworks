# WeatherKit

The `WeatherKit` framework, in part: `WeatherService`, the
queries it answers (`.current`, `.hourly`, `.daily`, `.minute`, `.alerts`,
`.availability`, and `daily(startDate:endDate:)` and
`hourly(startDate:endDate:)`) and the weather types they return, for apps
that show the weather. WeatherKit is Swift only, so programs bind to its
Swift symbols; the declarations follow the SDK's WeatherKit interface
(frozen enums and their cases), and the code behind them is this project's
own.

It is compiled as the module `WeatherKit`:

    FRAMEWORK_TARGET=arm64-apple-macos15.0 Scripts/build-implemented-framework.sh WeatherKit <output directory>

which writes `WeatherKit.framework`, with the Swift module inside. Its
binary has the install name of the SDK's stub:
`/System/Library/Frameworks/WeatherKit.framework/Versions/A/WeatherKit` on
macOS and Mac Catalyst,
`/System/Library/Frameworks/WeatherKit.framework/WeatherKit` on iOS and its
simulator. It builds for macOS (x86_64 and arm64), iOS and the iOS
simulator.

How it works:

- The data comes from [Open-Meteo](https://open-meteo.com), which needs no
  account or key. `WeatherService.attribution` names it, as its terms ask.
  The environment variable `WEATHERKIT_OPEN_METEO_URL` points the service
  at another server speaking the same forecast API.
- What Open-Meteo has no answer for is left as WeatherKit leaves what it
  does not have: `.minute` and `.alerts` are nil and `availability` says
  they are unsupported; the moon's phase is worked out; the parts of a day
  are made from the hours.
- `Astronomy.swift` works out the sun's twilights, solar noon and midnight,
  and the moon's rise and set. The sun follows the NOAA solar calculator;
  the moon's position uses the low-precision formulas of the SunCalc
  library by Vladimir Agafonkin (BSD 2-Clause), whose method that code
  follows. The license text of SunCalc is not included in this module.
- `SFSymbols.txt` lists the SF Symbol names `symbolName` can return (and
  their `.fill` forms), for tools that need to know which symbols an app
  uses.

`Scripts/check-overlay.sh` compares the symbols of the framework's binary,
`<output directory>/WeatherKit.framework/WeatherKit`, with the SDK's
`WeatherKit.tbd`; about five thousand are missing. What it still lacks:

- statistics (`dailyStatistics`, `hourlyStatistics`, `monthlyStatistics`,
  `dailySummary`), `.changes`, `.historicalComparisons`, air quality, tides
  and next-hour summaries, with the types they use (`AirQuality`,
  `HistoricalComparisons`, `WeatherChanges`, `TideEvent`, `NextHourSummary`
  and their relatives);
- the service's fetch and cache options (`WeatherServiceFetchOptions`,
  `WeatherServiceCacheReadConfig`, `WeatherServiceOptions`), network
  activity reporting and `WeatherDataModel`;
- the members of the types that are here beyond the ones declared (the
  SDK's types carry many more accessors, descriptions and protocol
  conformances than these);
- Apple's own REST service with a signed token (a service identifier and
  key from a developer account).
