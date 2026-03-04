//
//  DependenciesDemoVC.swift
//  GCD
//

import UIKit

final class DependenciesDemoVC: LocalizedViewController {

    private let stepLabels: [UILabel] = (0..<4).map { _ in UILabel() }
    private let stepNames = [
        "screen.dependencies.step.download",
        "screen.dependencies.step.decode",
        "screen.dependencies.step.persist",
        "screen.dependencies.step.updateUI"
    ]
    private let runButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.dependencies.title")
        view.backgroundColor = .systemBackground

        runButton.setTitle(L10n.t("screen.dependencies.runButton"), for: .normal)
        runButton.addTarget(self, action: #selector(runPipeline), for: .touchUpInside)

        let stepsStack = UIStackView(arrangedSubviews: stepLabels.enumerated().map { i, label in
            label.text = L10n.f("screen.dependencies.step.status", L10n.t(stepNames[i]), L10n.t("status.waiting"))
            label.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
            return label
        })
        stepsStack.axis = .vertical
        stepsStack.spacing = 12

        let stack = UIStackView(arrangedSubviews: [stepsStack, runButton])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func runPipeline() {
        for (i, label) in stepLabels.enumerated() {
            label.text = L10n.f("screen.dependencies.step.status", L10n.t(stepNames[i]), L10n.t("status.waiting"))
        }
        runButton.isEnabled = false

        let queue = OperationQueue()

        let downloadOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[0].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[0] ?? ""), L10n.t("status.running")) }
            Thread.sleep(forTimeInterval: 1)
            DispatchQueue.main.async { self?.stepLabels[0].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[0] ?? ""), L10n.t("status.done")) }
        }

        let decodeOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[1].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[1] ?? ""), L10n.t("status.running")) }
            Thread.sleep(forTimeInterval: 0.8)
            DispatchQueue.main.async { self?.stepLabels[1].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[1] ?? ""), L10n.t("status.done")) }
        }
        decodeOp.addDependency(downloadOp)

        let persistOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[2].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[2] ?? ""), L10n.t("status.running")) }
            Thread.sleep(forTimeInterval: 0.6)
            DispatchQueue.main.async { self?.stepLabels[2].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[2] ?? ""), L10n.t("status.done")) }
        }
        persistOp.addDependency(decodeOp)

        let updateUIOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[3].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[3] ?? ""), L10n.t("status.running")) }
            Thread.sleep(forTimeInterval: 0.3)
            DispatchQueue.main.async {
                self?.stepLabels[3].text = L10n.f("screen.dependencies.step.status", L10n.t(self?.stepNames[3] ?? ""), L10n.t("status.done"))
                self?.runButton.isEnabled = true
            }
        }
        updateUIOp.addDependency(persistOp)

        queue.addOperations([downloadOp, decodeOp, persistOp, updateUIOp], waitUntilFinished: false)
    }
}
