import UIKit

final class DailyForecastView: UIStackView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        axis = .vertical
        spacing = 12
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func render(items: [WeatherSnapshot.DailyItem], imageLoader: ImageLoader, timeZone: TimeZone) {
        arrangedSubviews.forEach { $0.removeFromSuperview() }
        items.prefix(3).forEach { item in
            addArrangedSubview(DailyAccordionView(item: item, imageLoader: imageLoader, timeZone: timeZone))
        }
    }
}
