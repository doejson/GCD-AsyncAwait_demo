//
//  DemoProgressView.swift
//  GCD
//

import UIKit

final class DemoProgressView: UIView {

    private let stackView = UIStackView()
    private var progressViews: [UIProgressView] = []
    private var labels: [UILabel] = []

    var taskCount: Int = 0 {
        didSet {
            setupTasks(count: taskCount)
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func setupTasks(count: Int) {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        progressViews = []
        labels = []

        for i in 0..<count {
            let label = UILabel()
            label.text = L10n.f("common.taskStatus", i + 1, L10n.t("status.waiting"))
            label.font = .monospacedSystemFont(ofSize: 12, weight: .regular)

            let progress = UIProgressView(progressViewStyle: .default)
            progress.progress = 0

            let row = UIStackView(arrangedSubviews: [label, progress])
            row.axis = .vertical
            row.spacing = 4

            stackView.addArrangedSubview(row)
            progressViews.append(progress)
            labels.append(label)
        }
    }

    func updateTask(id: Int, progress: Float, status: String? = nil) {
        guard id >= 0, id < progressViews.count else { return }
        DispatchQueue.main.async {
            self.progressViews[id].progress = progress
            if let status = status {
                self.labels[id].text = L10n.f("common.taskStatus", id + 1, status)
            }
        }
    }

    func setTaskStatus(id: Int, status: String) {
        guard id >= 0, id < labels.count else { return }
        DispatchQueue.main.async {
            self.labels[id].text = L10n.f("common.taskStatus", id + 1, status)
        }
    }

    func reset() {
        for i in 0..<progressViews.count {
            progressViews[i].progress = 0
            labels[i].text = L10n.f("common.taskStatus", i + 1, L10n.t("status.waiting"))
        }
    }
}
