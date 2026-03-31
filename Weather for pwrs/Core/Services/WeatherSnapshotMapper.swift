import Foundation

struct WeatherSnapshotMapper {
    func makeSnapshot(current: CurrentResponse, forecast: ForecastResponse) -> WeatherSnapshot {
        let tz = TimeZone(identifier: current.location.tzId) ?? .current
        let nowLocalEpoch = current.location.localtimeEpoch
        let currentHourEpoch = (nowLocalEpoch / 3600) * 3600

        var selectedHours: [Hour] = []
        if let today = forecast.forecast.forecastday.first {
            selectedHours.append(contentsOf: today.hour.filter { $0.timeEpoch >= currentHourEpoch })
        }
        if forecast.forecast.forecastday.count > 1 {
            selectedHours.append(contentsOf: forecast.forecast.forecastday[1].hour)
        }

        let hourlyItems: [WeatherSnapshot.HourlyItem] = selectedHours.map {
            WeatherSnapshot.HourlyItem(
                time: Date(timeIntervalSince1970: TimeInterval($0.timeEpoch)),
                temperature: $0.tempC,
                description: $0.condition.text,
                iconURL: URL(string: "https:\($0.condition.icon)"),
                wind: $0.windKph,
                humidity: $0.humidity
            )
        }

        let dailyItems: [WeatherSnapshot.DailyItem] = forecast.forecast.forecastday.map { day in
            let dayHours: [WeatherSnapshot.HourlyItem] = day.hour.map { hour in
                WeatherSnapshot.HourlyItem(
                    time: Date(timeIntervalSince1970: TimeInterval(hour.timeEpoch)),
                    temperature: hour.tempC,
                    description: hour.condition.text,
                    iconURL: URL(string: "https:\(hour.condition.icon)"),
                    wind: hour.windKph,
                    humidity: hour.humidity
                )
            }

            return WeatherSnapshot.DailyItem(
                date: Date(timeIntervalSince1970: TimeInterval(day.dateEpoch)),
                minTemp: day.day.mintempC,
                maxTemp: day.day.maxtempC,
                description: day.day.condition.text,
                iconURL: URL(string: "https:\(day.day.condition.icon)"),
                hours: dayHours,
                maxWind: day.day.maxwindKph,
                avgHumidity: day.day.avghumidity
            )
        }

        return WeatherSnapshot(
            city: current.location.name,
            temperature: current.current.tempC,
            condition: current.current.condition.text,
            feelsLike: current.current.feelsLikeC,
            humidity: current.current.humidity,
            wind: current.current.windKph,
            hourly: hourlyItems,
            daily: dailyItems,
            timeZone: tz
        )
    }
}
