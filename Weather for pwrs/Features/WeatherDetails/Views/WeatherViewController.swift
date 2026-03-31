import UIKit

final class WeatherViewController: UIViewController {
    private let viewModel: WeatherViewModel
    private let imageLoader: ImageLoader
    private let initialCity: String?
    private let gradientLayer = CAGradientLayer()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let refreshControl = UIRefreshControl()

    private let headerView = WeatherHeaderView()
    private let hourlyView = HourlyForecastView()
    private let dailyView = DailyForecastView()

    private let activity = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    private let retryButton = UIButton(type: .system)
    private let errorContainer = UIStackView()

    init(viewModel: WeatherViewModel, imageLoader: ImageLoader, initialCity: String? = nil) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        self.initialCity = initialCity
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureBackground()
        title = L10n.appTitle
        setupUI()
        bind()
        if let city = initialCity {
            viewModel.search(city: city)
        } else {
            viewModel.load()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func bind() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }
            switch state {
            case .idle, .loading:
                self.showLoading()
            case .loaded(let snapshot):
                self.showContent(snapshot)
            case .failed(let error):
                self.showError(error)
            }
        }
        viewModel.onStateChange?(viewModel.state)
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        let hourlyTitle = sectionTitle(L10n.hourlyTitle)
        let dailyTitle = sectionTitle(L10n.dailyTitle)

        contentStack.addArrangedSubview(headerView)
        contentStack.addArrangedSubview(hourlyTitle)
        contentStack.addArrangedSubview(hourlyView)
        contentStack.addArrangedSubview(dailyTitle)
        contentStack.addArrangedSubview(dailyView)

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        refreshControl.addTarget(self, action: #selector(refreshDetail), for: .valueChanged)
        scrollView.refreshControl = refreshControl

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32),

            hourlyView.heightAnchor.constraint(equalToConstant: 140)
        ])

        activity.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activity)
        NSLayoutConstraint.activate([
            activity.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activity.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        retryButton.setTitle(L10n.retry, for: .normal)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)

        errorContainer.axis = .vertical
        errorContainer.spacing = 12
        errorContainer.alignment = .center
        errorContainer.translatesAutoresizingMaskIntoConstraints = false
        errorContainer.addArrangedSubview(errorLabel)
        errorContainer.addArrangedSubview(retryButton)
        view.addSubview(errorContainer)
        NSLayoutConstraint.activate([
            errorContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorContainer.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            errorContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])

        showLoading()
    }

    private func sectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        return label
    }

    private func showLoading() {
        activity.startAnimating()
        scrollView.isHidden = true
        errorContainer.isHidden = true
    }

    private func showContent(_ snapshot: WeatherSnapshot) {
        activity.stopAnimating()
        refreshControl.endRefreshing()
        scrollView.isHidden = false
        errorContainer.isHidden = true

        headerView.configure(with: snapshot)
        hourlyView.render(items: snapshot.hourly, imageLoader: imageLoader, timeZone: snapshot.timeZone)
        dailyView.render(items: snapshot.daily, imageLoader: imageLoader, timeZone: snapshot.timeZone)
    }

    private func showError(_ error: String) {
        activity.stopAnimating()
        refreshControl.endRefreshing()
        scrollView.isHidden = true
        errorContainer.isHidden = false
        errorLabel.text = "\(L10n.errorMessage) \(error)"
    }

    @objc private func retryTapped() {
        viewModel.retry()
    }

    @objc private func refreshDetail() {
        viewModel.retry()
    }

    private func configureBackground() {
        gradientLayer.colors = [
            UIColor.systemTeal.withAlphaComponent(0.8).cgColor,
            UIColor.systemBlue.cgColor,
            UIColor.systemIndigo.withAlphaComponent(0.8).cgColor
        ]
//         gradientLayer.locations = [0.0, 0.6, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)

        let animation = CABasicAnimation(keyPath: "colors")
        animation.fromValue = gradientLayer.colors
        animation.toValue = [
            UIColor.systemIndigo.withAlphaComponent(0.8).cgColor,
            UIColor.systemBlue.cgColor,
            UIColor.systemTeal.withAlphaComponent(0.8).cgColor
        ]
        animation.duration = 8
        animation.autoreverses = true
        animation.repeatCount = .infinity
        gradientLayer.add(animation, forKey: "colorShift")
    }
}
