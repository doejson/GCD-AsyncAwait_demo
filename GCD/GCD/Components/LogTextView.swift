//
//  LogTextView.swift
//  GCD
//

import UIKit

final class LogTextView: UITextView {

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        isEditable = false
        isSelectable = true
        font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 8
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isEditable = false
        font = .monospacedSystemFont(ofSize: 11, weight: .regular)
    }

    func append(_ text: String) {
        DispatchQueue.main.async {
            let timestamp = ISO8601DateFormatter().string(from: Date()).suffix(12)
            self.text += "[\(timestamp)] \(text)\n"
            let bottom = NSMakeRange(self.text.count - 1, 1)
            self.scrollRangeToVisible(bottom)
        }
    }

    func clear() {
        DispatchQueue.main.async {
            self.text = ""
        }
    }
}
