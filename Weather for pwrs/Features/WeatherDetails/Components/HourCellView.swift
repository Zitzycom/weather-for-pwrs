import UIKit

final class HourCellView: UIStackView {
    private let iconView = UIImageView()

    init(time: Date, temp: Double, description: String, iconURL: URL?, wind: Double, humidity: Int, imageLoader: ImageLoader, timeZone: TimeZone) {
        super.init(frame: .zero)
        axis = .vertical
        alignment = .center
        spacing = 6
        layoutMargins = UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
        isLayoutMarginsRelativeArrangement = true
        widthAnchor.constraint(equalToConstant: 130).isActive = true

        layer.cornerRadius = 12
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        backgroundColor = UIColor.black.withAlphaComponent(0.08)

        let timeLabel = UILabel()
        timeLabel.text = DateFormatting.hourString(from: time, timeZone: timeZone)
        timeLabel.font = .preferredFont(forTextStyle: .caption1)

        let tempLabel = UILabel()
        tempLabel.text = "\(Int(temp.rounded()))°"
        tempLabel.font = .preferredFont(forTextStyle: .headline)

        let descLabel = UILabel()
        descLabel.text = description
        descLabel.font = .preferredFont(forTextStyle: .caption2)
        descLabel.numberOfLines = 0
        descLabel.textAlignment = .center
        descLabel.lineBreakMode = .byWordWrapping

        let extraLabel = UILabel()
        extraLabel.text = L10n.windHumidityShort(windKph: wind, humidity: humidity)
        extraLabel.font = .preferredFont(forTextStyle: .caption2)
        extraLabel.textColor = .secondaryLabel
        extraLabel.numberOfLines = 0
        extraLabel.textAlignment = .center
        extraLabel.lineBreakMode = .byWordWrapping

        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 36).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 36).isActive = true
        imageLoader.load(from: iconURL, into: iconView, placeholder: nil)

        [timeLabel, iconView, tempLabel, descLabel, extraLabel].forEach { addArrangedSubview($0) }
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
