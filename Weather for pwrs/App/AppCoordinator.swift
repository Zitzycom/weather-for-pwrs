import UIKit

protocol Coordinator {
    func start()
}

final class AppCoordinator: Coordinator {
    private let window: UIWindow
    private let navigationController: UINavigationController
    private let dependencies: DependencyContainer

    init(window: UIWindow, dependencies: DependencyContainer = DependencyContainer()) {
        self.window = window
        self.dependencies = dependencies
        self.navigationController = UINavigationController()
        navigationController.navigationBar.prefersLargeTitles = true
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController.navigationBar.standardAppearance = appearance
        navigationController.navigationBar.scrollEdgeAppearance = appearance
        navigationController.navigationBar.tintColor = .white
    }

    func start() {
        let citiesVC = CitiesViewController(
            viewModel: dependencies.cityListViewModel(),
            dependencies: dependencies
        )
        navigationController.viewControllers = [citiesVC]

        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }
}
