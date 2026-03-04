//
//  WorkItemCancelDemoVC.swift
//  GCD
//

import UIKit

final class WorkItemCancelDemoVC: LocalizedViewController {

    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let statusLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    private var workItem: DispatchWorkItem?
    private let queue = DispatchQueue.global(qos: .userInitiated)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.workItemCancel.title")
        view.backgroundColor = .systemBackground

        statusLabel.text = L10n.t("screen.workItemCancel.status.idle")
        statusLabel.textAlignment = .center

        startButton.setTitle(L10n.t("screen.workItemCancel.startButton"), for: .normal)
        startButton.addTarget(self, action: #selector(startTask), for: .touchUpInside)

        cancelButton.setTitle(L10n.t("screen.workItemCancel.cancelButton"), for: .normal)
        cancelButton.isEnabled = false
        cancelButton.addTarget(self, action: #selector(cancelTask), for: .touchUpInside)

        let buttonsStack = UIStackView(arrangedSubviews: [startButton, cancelButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 16
        buttonsStack.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [progressView, statusLabel, buttonsStack])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func startTask() {
        progressView.progress = 0
        statusLabel.text = L10n.t("screen.workItemCancel.status.running")
        startButton.isEnabled = false
        cancelButton.isEnabled = true

        workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            for i in 1...100 {
                if self.workItem?.isCancelled == true {
                    DispatchQueue.main.async {
                        self.statusLabel.text = L10n.f("screen.workItemCancel.status.cancelledAt", i)
                        self.startButton.isEnabled = true
                        self.cancelButton.isEnabled = false
                    }
                    return
                }
                Thread.sleep(forTimeInterval: 0.05)
                let progress = Float(i) / 100
                DispatchQueue.main.async {
                    self.progressView.progress = progress
                }
            }
            DispatchQueue.main.async {
                self.statusLabel.text = L10n.t("screen.workItemCancel.status.done")
                self.startButton.isEnabled = true
                self.cancelButton.isEnabled = false
            }
        }

        queue.async(execute: workItem!)
    }

    @objc private func cancelTask() {
        workItem?.cancel()
    }
}
