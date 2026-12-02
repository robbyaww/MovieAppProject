//
//  ListFooterView.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import SnapKit
import UIKit

enum FooterState: Equatable, Sendable {
    case hidden
    case loading
    case error(message: String)
    case end
}

final class ListFooterView: UICollectionReusableView {
    static let elementKind = UICollectionView.elementKindSectionFooter

    var onRetry: (() -> Void)?

    private let spinner = UIActivityIndicatorView(style: .medium)
    private let messageLabel = UILabel()
    private let retryButton = UIButton(configuration: .tinted())

    override init(frame: CGRect) {
        super.init(frame: frame)
        messageLabel.font = .preferredFont(forTextStyle: .footnote)
        messageLabel.adjustsFontForContentSizeCategory = true
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 2

        retryButton.configuration?.title = String(localized: "Retry")
        retryButton.addAction(UIAction { [weak self] _ in self?.onRetry?() }, for: .primaryActionTriggered)

        let stack = UIStackView(arrangedSubviews: [spinner, messageLabel, retryButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.s
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(Theme.Spacing.m)
        }
        configure(.hidden)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(_ state: FooterState) {
        spinner.stopAnimating()
        messageLabel.isHidden = true
        retryButton.isHidden = true

        switch state {
        case .hidden:
            break
        case .loading:
            spinner.startAnimating()
        case .error(let message):
            messageLabel.text = message
            messageLabel.isHidden = false
            retryButton.isHidden = false
        case .end:
            messageLabel.text = String(localized: "You've reached the end")
            messageLabel.isHidden = false
        }
    }
}

