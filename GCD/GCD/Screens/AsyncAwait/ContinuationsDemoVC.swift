//
//  ContinuationsDemoVC.swift
//  GCD
//

import UIKit

final class ContinuationsDemoVC: UIViewController {

    private let statusLabel = UILabel()
    private let loadButton = UIButton(type: .system)
    private let logView = LogTextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Continuations"
        view.backgroundColor = .systemBackground

        statusLabel.text = "Legacy API → async через withCheckedContinuation"
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center

        loadButton.setTitle("Legacy API → async", for: .normal)
        loadButton.addTarget(self, action: #selector(loadWithContinuation), for: .touchUpInside)

        logView.heightAnchor.constraint(equalToConstant: 150).isActive = true

        let stack = UIStackView(arrangedSubviews: [statusLabel, loadButton, logView])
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

    @objc private func loadWithContinuation() {
        loadButton.isEnabled = false
        logView.clear()
        logView.append("Вызов legacy API (callback-based)...")

        Task { @MainActor in
            let result = await fetchWithLegacyAPI()
            logView.append("Результат: \(result)")
            loadButton.isEnabled = true
        }
    }

    private func fetchWithLegacyAPI() async -> String {
        await withCheckedContinuation { continuation in
            legacyFetchData { result in
                continuation.resume(returning: result)
            }
        }
    }

    private func legacyFetchData(completion: @escaping (String) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) {
            completion("Данные из legacy API")
        }
    }
}
