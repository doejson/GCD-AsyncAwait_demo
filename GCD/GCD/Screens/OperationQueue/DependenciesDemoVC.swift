//
//  DependenciesDemoVC.swift
//  GCD
//

import UIKit

final class DependenciesDemoVC: UIViewController {

    private let stepLabels: [UILabel] = (0..<4).map { _ in UILabel() }
    private let stepNames = ["Download", "Decode", "Persist", "Update UI"]
    private let runButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Dependencies Pipeline"
        view.backgroundColor = .systemBackground

        runButton.setTitle("Запустить pipeline", for: .normal)
        runButton.addTarget(self, action: #selector(runPipeline), for: .touchUpInside)

        let stepsStack = UIStackView(arrangedSubviews: stepLabels.enumerated().map { i, label in
            label.text = "\(stepNames[i]): waiting"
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
            label.text = "\(stepNames[i]): waiting"
        }
        runButton.isEnabled = false

        let queue = OperationQueue()

        let downloadOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[0].text = "Download: running" }
            Thread.sleep(forTimeInterval: 1)
            DispatchQueue.main.async { self?.stepLabels[0].text = "Download: done" }
        }

        let decodeOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[1].text = "Decode: running" }
            Thread.sleep(forTimeInterval: 0.8)
            DispatchQueue.main.async { self?.stepLabels[1].text = "Decode: done" }
        }
        decodeOp.addDependency(downloadOp)

        let persistOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[2].text = "Persist: running" }
            Thread.sleep(forTimeInterval: 0.6)
            DispatchQueue.main.async { self?.stepLabels[2].text = "Persist: done" }
        }
        persistOp.addDependency(decodeOp)

        let updateUIOp = BlockOperation { [weak self] in
            DispatchQueue.main.async { self?.stepLabels[3].text = "Update UI: running" }
            Thread.sleep(forTimeInterval: 0.3)
            DispatchQueue.main.async {
                self?.stepLabels[3].text = "Update UI: done"
                self?.runButton.isEnabled = true
            }
        }
        updateUIOp.addDependency(persistOp)

        queue.addOperations([downloadOp, decodeOp, persistOp, updateUIOp], waitUntilFinished: false)
    }
}
