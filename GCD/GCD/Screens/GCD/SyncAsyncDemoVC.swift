//
//  SyncAsyncDemoVC.swift
//  GCD
//

import UIKit

final class SyncAsyncDemoVC: UIViewController {

    private let statusLabel = UILabel()
    private let syncButton = UIButton(type: .system)
    private let asyncButton = UIButton(type: .system)
    private let deadlockButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let contentLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "sync vs async"
        view.backgroundColor = .systemBackground

        statusLabel.text = "UI responsive: —"
        statusLabel.font = .monospacedSystemFont(ofSize: 16, weight: .medium)
        statusLabel.textAlignment = .center

        syncButton.setTitle("sync (блокирует UI)", for: .normal)
        syncButton.addTarget(self, action: #selector(runSync), for: .touchUpInside)

        asyncButton.setTitle("async (UI отзывчив)", for: .normal)
        asyncButton.addTarget(self, action: #selector(runAsync), for: .touchUpInside)

        deadlockButton.setTitle("Deadlock (sync на main)", for: .normal)
        deadlockButton.setTitleColor(.systemRed, for: .normal)
        deadlockButton.addTarget(self, action: #selector(runDeadlock), for: .touchUpInside)

        contentLabel.text = """
        Скролльте вниз во время демо.

        При sync: UI заблокирован — скролл не работает 2–3 секунды.

        При async: UI отзывчив — можно скроллить пока идёт загрузка.

        Строка 5. Ещё текст для прокрутки.
        Строка 6. Продолжаем.
        Строка 7. Длинный контент.
        Строка 8. Чтобы скролл был заметен.
        """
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
        statusLabel.text = "UI responsive: NO (блокирован)"
        syncButton.isEnabled = false
        asyncButton.isEnabled = false

        DispatchQueue.global().sync {
            Thread.sleep(forTimeInterval: 2.5)
        }

        statusLabel.text = "UI responsive: YES"
        syncButton.isEnabled = true
        asyncButton.isEnabled = true
    }

    @objc private func runAsync() {
        statusLabel.text = "UI responsive: YES"
        syncButton.isEnabled = false
        asyncButton.isEnabled = false

        DispatchQueue.global().async { [weak self] in
            Thread.sleep(forTimeInterval: 2.5)
            DispatchQueue.main.async {
                self?.statusLabel.text = "Готово! UI responsive: YES"
                self?.syncButton.isEnabled = true
                self?.asyncButton.isEnabled = true
            }
        }
    }

    @objc private func runDeadlock() {
        let alert = UIAlertController(
            title: "Внимание",
            message: "Приложение зависнет. DispatchQueue.main.sync из main thread = deadlock. Перезапустите приложение после демо.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Запустить deadlock", style: .destructive) { [weak self] _ in
            DispatchQueue.main.sync {
                self?.statusLabel.text = "Сюда не дойдём"
            }
        })
        present(alert, animated: true)
    }
}
