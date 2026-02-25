//
//  TaskAwaitDemoVC.swift
//  GCD
//

import UIKit

final class TaskAwaitDemoVC: UIViewController {

    private let explanationLabel = UILabel()
    private let statusLabel = UILabel()
    private let stepLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let loadButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let scrollContentLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Task + await"
        view.backgroundColor = .systemBackground

        explanationLabel.text = "Task { } — запуск async работы.\nawait — точка приостановки, поток не блокируется.\nПроверка: скролльте во время загрузки."
        explanationLabel.numberOfLines = 0
        explanationLabel.font = .systemFont(ofSize: 13)
        explanationLabel.textColor = .secondaryLabel

        statusLabel.text = "Нажмите «Загрузить»"
        statusLabel.font = .monospacedSystemFont(ofSize: 14, weight: .medium)

        stepLabel.text = "—"
        stepLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        stepLabel.textColor = .secondaryLabel

        loadButton.setTitle("Загрузить данные (3 сек)", for: .normal)
        loadButton.addTarget(self, action: #selector(loadData), for: .touchUpInside)

        scrollContentLabel.text = "Скролльте сюда ↓ Пока идёт загрузка, UI должен оставаться отзывчивым. Строка 2. Строка 3. Строка 4. Строка 5. Строка 6."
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
        statusLabel.text = "Загрузка... (скролльте — UI отзывчив)"
        stepLabel.text = "Шаг 0/10"

        Task { @MainActor in
            for i in 1...10 {
                stepLabel.text = "Шаг \(i)/10 — await Task.sleep(0.3 сек)"
                try? await Task.sleep(nanoseconds: 300_000_000)
                progressView.progress = Float(i) / 10
            }
            stepLabel.text = "Готово"
            statusLabel.text = "Готово! await приостанавливал, не блокировал"
            loadButton.isEnabled = true
        }
    }
}
