//
//  SyncAsyncDemoVC.swift
//  GCD
//

import UIKit

final class SyncAsyncDemoVC: LocalizedViewController {

    private let statusLabel = UILabel()
    private let syncButton = UIButton(type: .system)
    private let asyncButton = UIButton(type: .system)
    private let deadlockButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let contentLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.syncAsync.title")
        view.backgroundColor = .systemBackground

        statusLabel.text = L10n.t("screen.syncAsync.status.idle")
        statusLabel.font = .monospacedSystemFont(ofSize: 16, weight: .medium)
        statusLabel.textAlignment = .center

        syncButton.setTitle(L10n.t("screen.syncAsync.syncButton"), for: .normal)
        syncButton.addTarget(self, action: #selector(runSync), for: .touchUpInside)

        asyncButton.setTitle(L10n.t("screen.syncAsync.asyncButton"), for: .normal)
        asyncButton.addTarget(self, action: #selector(runAsync), for: .touchUpInside)

        deadlockButton.setTitle(L10n.t("screen.syncAsync.deadlockButton"), for: .normal)
        deadlockButton.setTitleColor(.systemRed, for: .normal)
        deadlockButton.addTarget(self, action: #selector(runDeadlock), for: .touchUpInside)

        contentLabel.text = L10n.t("screen.syncAsync.content")
        contentLabel.numberOfLines = 0
        contentLabel.textAlignment = .center

        let buttonsStack = UIStackView(arrangedSubviews: [syncButton, asyncButton, deadlockButton])
        buttonsStack.axis = .vertical
        buttonsStack.spacing = 12

        scrollView.backgroundColor = .secondarySystemBackground
        scrollView.alwaysBounceVertical = true
        scrollView.addSubview(contentLabel)
        contentLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [statusLabel, buttonsStack, scrollView])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 150),
            contentLabel.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            contentLabel.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 12),
            contentLabel.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -12),
            contentLabel.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -12),
            contentLabel.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -24)
        ])
    }

    @objc private func runSync() {
        statusLabel.text = L10n.t("screen.syncAsync.status.blocked")
        syncButton.isEnabled = false
        asyncButton.isEnabled = false

        DispatchQueue.global().sync {
            Thread.sleep(forTimeInterval: 2.5)
        }

        statusLabel.text = L10n.t("screen.syncAsync.status.ready")
        syncButton.isEnabled = true
        asyncButton.isEnabled = true
    }

    @objc private func runAsync() {
        statusLabel.text = L10n.t("screen.syncAsync.status.ready")
        syncButton.isEnabled = false
        asyncButton.isEnabled = false

        DispatchQueue.global().async { [weak self] in
            Thread.sleep(forTimeInterval: 2.5)
            DispatchQueue.main.async {
                self?.statusLabel.text = L10n.t("screen.syncAsync.status.done")
                self?.syncButton.isEnabled = true
                self?.asyncButton.isEnabled = true
            }
        }
    }

    @objc private func runDeadlock() {
        let alert = UIAlertController(
            title: L10n.t("screen.syncAsync.deadlockAlert.title"),
            message: L10n.t("screen.syncAsync.deadlockAlert.message"),
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.t("common.cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: L10n.t("screen.syncAsync.deadlockAlert.run"), style: .destructive) { [weak self] _ in
            DispatchQueue.main.sync {
                self?.statusLabel.text = L10n.t("screen.syncAsync.deadlockAlert.unreachable")
            }
        })
        present(alert, animated: true)
    }
}
