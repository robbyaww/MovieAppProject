//
//  MoviePosterCell.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import SnapKit
import UIKit

final class MoviePosterCell: UICollectionViewCell {
    private let posterView = UIImageView()
    private let titleLabel = UILabel()
    private let metaLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        posterView.contentMode = .scaleAspectFill
        posterView.clipsToBounds = true
        posterView.layer.cornerRadius = Theme.Radius.poster
        posterView.layer.cornerCurve = .continuous

        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 2

        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.adjustsFontForContentSizeCategory = true
        metaLabel.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [posterView, titleLabel, metaLabel])
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.setCustomSpacing(Theme.Spacing.s, after: posterView)
        contentView.addSubview(stack)

        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        posterView.snp.makeConstraints { $0.height.equalTo(posterView.snp.width).multipliedBy(1.5) }

        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        posterView.cancelRemoteImage()
    }

    func configure(with item: MovieCellViewModel) {
        titleLabel.text = item.title
        metaLabel.text = "\(item.year) · \(item.rating)"
        accessibilityLabel = item.accessibilityLabel
        posterView.setRemoteImage(item.posterURL)
    }
}

