import UIKit

final class CitiesViewController: UIViewController {
    private let tableView = UITableView()
    private let viewModel: CityListViewModel
    private let dependencies: DependencyContainer
    private let gradientLayer = CAGradientLayer()
    private let geoLoader = UIActivityIndicatorView(style: .large)
    private let geoButton = UIButton(type: .system)
    private let emptyStateView = EmptyStateView()

    init(viewModel: CityListViewModel, dependencies: DependencyContainer) {
        self.viewModel = viewModel
        self.dependencies = dependencies
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.appTitle
        configureBackground()
        setupSearch()
        setupTable()
        bind()
        viewModel.loadInitial(names: AppConfig.seedCities)
        updateEmptyState()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func setupSearch() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addCity))

        geoLoader.hidesWhenStopped = true
        geoButton.setImage(UIImage(systemName: "location.fill"), for: .normal)
        geoButton.tintColor = .label
        geoButton.addTarget(self, action: #selector(loadLocation), for: .touchUpInside)
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: geoButton)
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(CityCell.self, forCellReuseIdentifier: CityCell.reuseId)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(refreshTriggered), for: .valueChanged)
        tableView.refreshControl = refresh
        view.addSubview(tableView)
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateView)
        geoLoader.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(geoLoader)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            geoLoader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            geoLoader.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func bind() {
        viewModel.onChange = { [weak self] _ in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        viewModel.onGeoLoading = { [weak self] loading in
            loading ? self?.geoLoader.startAnimating() : self?.geoLoader.stopAnimating()
            self?.geoButton.isUserInteractionEnabled = !loading
            self?.tableView.isUserInteractionEnabled = !loading
        }
        viewModel.onError = { [weak self] message in
            self?.presentErrorAlert(message: message)
        }
    }

    private func updateEmptyState() {
        let isEmpty = viewModel.cities.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    @objc private func refreshTriggered() {
        viewModel.refreshAll { [weak self] in
            self?.tableView.refreshControl?.endRefreshing()
        }
    }

    private func configureBackground() {
        gradientLayer.colors = [
            UIColor.systemCyan.withAlphaComponent(0.8).cgColor,
            UIColor.systemBlue.cgColor,
            UIColor.systemIndigo.withAlphaComponent(0.8).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func presentErrorAlert(message: String) {
        let alert = UIAlertController(title: NSLocalizedString("error_api_title", comment: ""), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.ok, style: .default))
        present(alert, animated: true)
    }

    @objc private func addCity() {
        let alert = UIAlertController(title: L10n.searchPlaceholder, message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = L10n.addCityExample }
        alert.addAction(UIAlertAction(title: L10n.ok, style: .default, handler: { [weak self] _ in
            guard let text = alert.textFields?.first?.text else { return }
//             print("Add city: \(text)")
            self?.handleCitySelection(text)
        }))
        alert.addAction(UIAlertAction(title: L10n.cancel, style: .cancel))
        present(alert, animated: true)
    }

    @objc private func loadLocation() {
        viewModel.loadCurrentLocation { [weak self] cityName in
            guard let self else { return }
            if let existing = viewModel.indexOfCity(name: cityName) {
                openCity(at: existing)
            }
        }
    }

    private func handleCitySelection(_ name: String) {
        if let existing = viewModel.indexOfCity(name: name) {
            openCity(at: existing)
        } else {
            viewModel.addCity(name)
        }
    }

    private func openCity(at index: Int) {
        guard viewModel.cities.indices.contains(index) else { return }
        let state = viewModel.cities[index]
        openCity(state: state)
    }

    private func openCity(state: CityListViewModel.CityState) {
        guard let snapshot = state.snapshot else { return }
        let vm = dependencies.weatherViewModel(initialSnapshot: snapshot, initialRequest: .city(snapshot.city))
        let vc = WeatherViewController(viewModel: vm, imageLoader: dependencies.imageLoaderService(), initialCity: snapshot.city)
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension CitiesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.cities.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CityCell.reuseId, for: indexPath) as? CityCell else {
            return UITableViewCell()
        }
        let state = viewModel.cities[indexPath.row]
        cell.configure(state: state)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let state = viewModel.cities[indexPath.row]
        guard let _ = state.snapshot else {
            viewModel.reloadCity(at: indexPath.row)
            presentErrorAlert(message: L10n.loading)
            return
        }
        openCity(state: state)
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            viewModel.removeCity(at: indexPath.row)
        }
    }
}
