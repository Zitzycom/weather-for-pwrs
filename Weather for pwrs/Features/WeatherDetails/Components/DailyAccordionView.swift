import UIKit

final class DailyAccordionView: UIStackView {
    private let iconView = UIImageView()
    private let dateLabel = UILabel()
    private let descLabel = UILabel()
    private let tempLabel = UILabel()
    private let extraLabel = UILabel()
    private let chevron = UIImageView()
    private let detailsStack = UIStackView()
    private var isExpanded = false
    private let imageLoader: ImageLoader

    init(item: WeatherSnapshot.DailyItem, imageLoader: ImageLoader, timeZone: TimeZone) {
        self.imageLoader = imageLoader
        super.init(frame: .zero)
        axis = .vertical
        spacing = 8
        layoutMargins = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        isLayoutMarginsRelativeArrangement = true
        layer.cornerRadius = 14
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        backgroundColor = UIColor.black.withAlphaComponent(0.06)

        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 32).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 32).isActive = true
        imageLoader.load(from: item.iconURL, into: iconView, placeholder: nil)

        dateLabel.text = DateFormatting.dayString(from: item.date, timeZone: timeZone)
        dateLabel.font = .preferredFont(forTextStyle: .body)

        descLabel.text = item.description
        descLabel.font = .preferredFont(forTextStyle: .subheadline)
        descLabel.numberOfLines = 2
        descLabel.lineBreakMode = .byWordWrapping

        tempLabel.text = "\(Int(item.minTemp.rounded()))° / \(Int(item.maxTemp.rounded()))°"
        tempLabel.font = .preferredFont(forTextStyle: .body)
        tempLabel.textAlignment = .right
        tempLabel.setContentHuggingPriority(.required, for: .horizontal)

        extraLabel.text = L10n.windHumidityShort(windKph: item.maxWind, humidity: Int(item.avgHumidity.rounded()))
        extraLabel.font = .preferredFont(forTextStyle: .caption1)
        extraLabel.textColor = .secondaryLabel
        extraLabel.numberOfLines = 1
        extraLabel.lineBreakMode = .byTruncatingTail

        chevron.image = UIImage(systemName: "chevron.down")
        chevron.tintColor = .secondaryLabel
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let textStack = UIStackView(arrangedSubviews: [descLabel, extraLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.alignment = .leading

        let headerStack = UIStackView(arrangedSubviews: [iconView, dateLabel, textStack, tempLabel, chevron])
        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center
        headerStack.distribution = .fill
        headerStack.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(toggle))
        headerStack.addGestureRecognizer(tap)

        detailsStack.axis = .vertical
        detailsStack.spacing = 6
        detailsStack.isHidden = true

        item.hours.forEach { hour in
            detailsStack.addArrangedSubview(HourRowView(item: hour, imageLoader: imageLoader, timeZone: timeZone))
        }

        addArrangedSubview(headerStack)
        if !item.hours.isEmpty {
            addArrangedSubview(detailsStack)
        }
    }

    @objc private func toggle() {
        guard !detailsStack.arrangedSubviews.isEmpty else { return }
        isExpanded.toggle()
        detailsStack.isHidden = !isExpanded
        chevron.transform = isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class HourRowView: UIStackView {
    private let iconView = UIImageView()

    init(item: WeatherSnapshot.HourlyItem, imageLoader: ImageLoader, timeZone: TimeZone) {
        super.init(frame: .zero)
        axis = .horizontal
        spacing = 8
        alignment = .center

        let timeLabel = UILabel()
        timeLabel.text = DateFormatting.hourString(from: item.time, timeZone: timeZone)
        timeLabel.font = .preferredFont(forTextStyle: .caption1)
        timeLabel.setContentHuggingPriority(.required, for: .horizontal)

        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 24).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 24).isActive = true
        imageLoader.load(from: item.iconURL, into: iconView, placeholder: nil)

        let tempLabel = UILabel()
        tempLabel.text = "\(Int(item.temperature.rounded()))°"
        tempLabel.font = .preferredFont(forTextStyle: .body)
        tempLabel.setContentHuggingPriority(.required, for: .horizontal)

        let descLabel = UILabel()
        descLabel.text = item.description
        descLabel.font = .preferredFont(forTextStyle: .caption1)
        descLabel.numberOfLines = 1

        addArrangedSubview(timeLabel)
        addArrangedSubview(iconView)
        addArrangedSubview(descLabel)
        addArrangedSubview(tempLabel)
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
