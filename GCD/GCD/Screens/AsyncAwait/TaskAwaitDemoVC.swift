//
//  TaskAwaitDemoVC.swift
//  GCD
//

import UIKit

final class TaskAwaitDemoVC: LocalizedViewController {

    private let explanationLabel = UILabel()
    private let statusLabel = UILabel()
    private let stepLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let loadButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let scrollContentLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.taskAwait.title")
        view.backgroundColor = .systemBackground

        explanationLabel.text = L10n.t("screen.taskAwait.explanation")
        explanationLabel.numberOfLines = 0
        explanationLabel.font = .systemFont(ofSize: 13)
        explanationLabel.textColor = .secondaryLabel

        statusLabel.text = L10n.t("screen.taskAwait.status.idle")
        statusLabel.font = .monospacedSystemFont(ofSize: 14, weight: .medium)

        stepLabel.text = L10n.t("screen.taskAwait.step.idle")
        stepLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        stepLabel.textColor = .secondaryLabel

        loadButton.setTitle(L10n.t("screen.taskAwait.loadButton"), for: .normal)
        loadButton.addTarget(self, action: #selector(loadData), for: .touchUpInside)

        scrollContentLabel.text = L10n.t("screen.taskAwait.scrollHint")
        scrollContentLabel.numberOfLines = 0
        scrollView.addSubview(scrollContentLabel)
        scrollView.backgroundColor = .secondarySystemBackground
        scrollView.alwaysBounceVertical = true
        scrollContentLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [
            explanationLabel,
            statusLabel,
            stepLabel,
            progressView,
            loadButton,
            scrollView
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 100),
            scrollContentLabel.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 8),
            scrollContentLabel.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 8),
            scrollContentLabel.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -8),
            scrollContentLabel.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -8),
            scrollContentLabel.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -16)
        ])
    }

    @objc private func loadData() {
        loadButton.isEnabled = false
        progressView.progress = 0
        statusLabel.text = L10n.t("screen.taskAwait.status.loading")
        stepLabel.text = L10n.f("screen.taskAwait.step.progress", 0)

        Task { @MainActor in
            for i in 1...10 {
                stepLabel.text = L10n.f("screen.taskAwait.step.progressWithAwait", i)
                try? await Task.sleep(nanoseconds: 300_000_000)
                progressView.progress = Float(i) / 10
            }
            stepLabel.text = L10n.t("screen.taskAwait.step.done")
            statusLabel.text = L10n.t("screen.taskAwait.status.done")
            loadButton.isEnabled = true
        }
    }
}
