import UIKit

final class WeatherHeaderView: UIStackView {
    private let cityLabel = UILabel()
    private let temperatureLabel = UILabel()
    private let conditionLabel = UILabel()
    private let feelsLikeLabel = UILabel()
    private let extraLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        axis = .vertical
        spacing = 8
        alignment = .center

        cityLabel.font = .preferredFont(forTextStyle: .title1)
        temperatureLabel.font = .systemFont(ofSize: 48, weight: .bold)
        conditionLabel.font = .preferredFont(forTextStyle: .title2)
        conditionLabel.numberOfLines = 0
        conditionLabel.lineBreakMode = .byWordWrapping
        feelsLikeLabel.font = .preferredFont(forTextStyle: .body)
        feelsLikeLabel.numberOfLines = 0
        feelsLikeLabel.lineBreakMode = .byWordWrapping
        extraLabel.font = .preferredFont(forTextStyle: .subheadline)
        extraLabel.numberOfLines = 0

        [cityLabel, temperatureLabel, conditionLabel, feelsLikeLabel, extraLabel].forEach {
            $0.textAlignment = .center
            addArrangedSubview($0)
        }
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with snapshot: WeatherSnapshot) {
        cityLabel.text = snapshot.city
        temperatureLabel.text = "\(Int(snapshot.temperature.rounded()))°C"
        conditionLabel.text = snapshot.condition
        feelsLikeLabel.text = "\(L10n.feelsLikePrefix) \(Int(snapshot.feelsLike.rounded()))°C"
        extraLabel.text = L10n.windHumidity(windKph: snapshot.wind, humidity: snapshot.humidity)
    }
}
