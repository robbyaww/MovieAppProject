//
//  ReviewsPreviewView.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class ReviewsPreviewView: UIView {
    var onSeeAll: (() -> Void)?

    private static let maxSnippets = 2

    private let stack = UIStackView()
    private let emptyLabel = UILabel.make(.subheadline, color: .secondaryLabel)
    private let seeAllButton = UIButton(configuration: .plain())
    private let snippetLabels: [(author: UILabel, excerpt: UILabel)] = (0..<ReviewsPreviewView.maxSnippets).map { _ in
        let author = UILabel.make(.subheadline)
        author.font = .preferredFont(forTextStyle: .subheadline).withTraits(.traitBold)
        let excerpt = UILabel.make(.subheadline, color: .secondaryLabel, lines: 3)
        return (author, excerpt)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let titleLabel = UILabel.make(.headline)
        titleLabel.text = String(localized: "Reviews")
        titleLabel.accessibilityTraits = .header
        emptyLabel.text = String(localized: "No reviews yet.")

        seeAllButton.contentHorizontalAlignment = .leading
        seeAllButton.configuration?.contentInsets.leading = 0
        seeAllButton.addAction(UIAction { [weak self] _ in self?.onSeeAll?() }, for: .primaryActionTriggered)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.s
        stack.addArrangedSubview(titleLabel)
        for (author, excerpt) in snippetLabels {
            stack.addArrangedSubview(author)
            stack.addArrangedSubview(excerpt)
            stack.setCustomSpacing(Theme.Spacing.xs, after: author)
            stack.setCustomSpacing(Theme.Spacing.m, after: excerpt)
        }
        stack.addArrangedSubview(emptyLabel)
        stack.addArrangedSubview(seeAllButton)

        addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(reviews: [ReviewSnippetViewModel], seeAllTitle: String?) {
        for (index, labels) in snippetLabels.enumerated() {
            let review = reviews.indices.contains(index) ? reviews[index] : nil
            labels.author.text = review?.author
            labels.excerpt.text = review?.excerpt
            labels.author.isHidden = review == nil
            labels.excerpt.isHidden = review == nil
        }
        emptyLabel.isHidden = !reviews.isEmpty

        seeAllButton.configuration?.title = seeAllTitle
        seeAllButton.isHidden = seeAllTitle == nil
    }
}
