import UIKit

final class CityCell: UITableViewCell {
    static let reuseId = "CityCell"

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let tempLabel = UILabel()
    private let activity = UIActivityIndicatorView(style: .medium)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        accessoryType = .disclosureIndicator
        backgroundColor = .clear

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        subtitleLabel.lineBreakMode = .byWordWrapping

        tempLabel.font = .preferredFont(forTextStyle: .title2)
        tempLabel.setContentHuggingPriority(.required, for: .horizontal)

        let vStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        vStack.axis = .vertical
        vStack.spacing = 2

        let hStack = UIStackView(arrangedSubviews: [vStack, tempLabel, activity])
        hStack.axis = .horizontal
        hStack.alignment = .center
        hStack.spacing = 8
        hStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(hStack)

        NSLayoutConstraint.activate([
            hStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            hStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            hStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            hStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(state: CityListViewModel.CityState) {
        titleLabel.text = state.name
        if let snapshot = state.snapshot {
            subtitleLabel.text = "\(snapshot.condition) · \(L10n.windHumidityShort(windKph: snapshot.wind, humidity: snapshot.humidity))"
            tempLabel.text = "\(Int(snapshot.temperature.rounded()))°C"
        } else if let error = state.error {
            subtitleLabel.text = error.localizedDescription
            tempLabel.text = nil
        } else {
            subtitleLabel.text = L10n.loading
            tempLabel.text = nil
        }

        if state.isLoading {
            activity.startAnimating()
        } else {
            activity.stopAnimating()
        }
    }
}
