import UIKit

final class ContentHealthViewController: UIViewController {
    private let container: AppContainer
    private let header = ScreenHeaderView(title: "Content Health", subtitle: "A quiet check before the worlds open")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(container: AppContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("ContentHealthViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildReport()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildReport() {
        let catalog = ContentCatalog(repository: container.levels)
        let diagnostics = catalog.diagnostics()
        let health = ReflectionCardView(accent: diagnostics.isHealthy ? .mirrorPrimary : .mirrorDanger)
        health.addTitle("CAMPAIGN STATUS")
        health.addHeadline(diagnostics.isHealthy ? "READY TO REFLECT" : "NEEDS ATTENTION", color: diagnostics.isHealthy ? .mirrorPrimary : .mirrorDanger, size: 24)
        health.addCaption(diagnostics.summary)
        stack.addArrangedSubview(health)
        let metrics = UIStackView()
        metrics.axis = .horizontal
        metrics.spacing = 10
        metrics.distribution = .fillEqually
        let levels = ReflectionMetricView(title: "LEVELS", value: "\(diagnostics.levelCount)", detail: "loaded", tint: .mirrorPrimary)
        levels.setProgress(1)
        let errors = ReflectionMetricView(title: "ERRORS", value: "\(diagnostics.errorLevels)", detail: "blocking", tint: .mirrorDanger)
        errors.setProgress(diagnostics.errorLevels == 0 ? 1 : 0.35)
        let warnings = ReflectionMetricView(title: "WARNINGS", value: "\(diagnostics.warningCount)", detail: "review", tint: .mirrorGold)
        warnings.setProgress(diagnostics.warningCount == 0 ? 1 : 0.72)
        [levels, errors, warnings].forEach(metrics.addArrangedSubview)
        stack.addArrangedSubview(metrics)
        let simulator = SolutionSimulator()
        let allLevels = container.levels.allLevels()
        let simulations = simulator.simulateAll(levels: allLevels)
        let valid = simulations.filter(\.isValid).count
        let solutionCard = ReflectionCardView(accent: .mirrorSecondary)
        solutionCard.addTitle("AUTHORED ROUTES")
        solutionCard.addHeadline("\(valid) / \(simulations.count)", color: .mirrorSecondary, size: 28)
        solutionCard.addCaption("Authored solutions are simulated through the same dual-world engine used by the player. This helps catch rule, collision and data regressions before release.")
        stack.addArrangedSubview(solutionCard)
        let report = ReflectionCardView(accent: .mirrorMutedText)
        report.addTitle("DIAGNOSTIC NOTES")
        let detail = diagnostics.missingSolutionLevelIDs.isEmpty ? "Every campaign level includes a solution thread. The remaining checks focus on board reachability and mechanism channels." : "Levels without solution threads: \(diagnostics.missingSolutionLevelIDs.map(String.init).joined(separator: ", "))."
        report.addCaption(detail)
        stack.addArrangedSubview(report)
    }
}
