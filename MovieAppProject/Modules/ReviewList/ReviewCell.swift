//
//  ReviewCell.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class ReviewCell: UICollectionViewListCell {
    var onToggle: (() -> Void)?
    var onOpen: (() -> Void)?

    private static let avatarSize: CGFloat = 40
    private static let collapsibleLength = 300
    private static let collapsedLines = 6

    private let avatarView = UIImageView()
    private let initialsLabel = UILabel.make(.subheadline, lines: 1)
    private let nameLabel = UILabel.make(.headline)
    private let metaLabel = UILabel.make(.caption1, color: .secondaryLabel)
    private let contentLabel = UILabel.make(.body)
    private let toggleButton = UIButton(configuration: .plain())
    private let openButton = UIButton(configuration: .plain())
    private let buttonRow = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)

        avatarView.contentMode = .scaleAspectFill
        avatarView.layer.cornerRadius = Self.avatarSize / 2
        avatarView.clipsToBounds = true
        avatarView.isAccessibilityElement = false

        initialsLabel.textAlignment = .center
        initialsLabel.adjustsFontSizeToFitWidth = true
        initialsLabel.minimumScaleFactor = 0.5
        initialsLabel.isAccessibilityElement = false
        avatarView.addSubview(initialsLabel)

        for button in [toggleButton, openButton] {
            button.configuration?.contentInsets.leading = 0
        }
        openButton.configuration?.title = String(localized: "Read on TMDB")
        toggleButton.addAction(UIAction { [weak self] _ in self?.onToggle?() }, for: .primaryActionTriggered)
        openButton.addAction(UIAction { [weak self] _ in self?.onOpen?() }, for: .primaryActionTriggered)

        buttonRow.addArrangedSubview(toggleButton)
        buttonRow.addArrangedSubview(openButton)
        buttonRow.addArrangedSubview(UIView())
        buttonRow.axis = .horizontal
        buttonRow.spacing = Theme.Spacing.m

        let textStack = UIStackView(arrangedSubviews: [nameLabel, metaLabel, contentLabel, buttonRow])
        textStack.axis = .vertical
        textStack.spacing = Theme.Spacing.xs
        textStack.setCustomSpacing(Theme.Spacing.s, after: metaLabel)

        contentView.addSubview(avatarView)
        contentView.addSubview(textStack)

        let margins = contentView.layoutMarginsGuide
        avatarView.snp.makeConstraints { make in
            make.top.leading.equalTo(margins)
            make.size.equalTo(Self.avatarSize)
            make.bottom.lessThanOrEqualTo(margins)
        }
        initialsLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.lessThanOrEqualToSuperview().inset(Theme.Spacing.xs)
        }
        textStack.snp.makeConstraints { make in
            make.top.trailing.bottom.equalTo(margins)
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
        }
        // Start the separator under the text, not under the avatar.
        separatorLayoutGuide.leadingAnchor.constraint(equalTo: textStack.leadingAnchor).isActive = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarView.cancelRemoteImage()
        onToggle = nil
        onOpen = nil
    }

    func configure(with item: ReviewCellViewModel) {
        if let avatarURL = item.avatarURL {
            initialsLabel.isHidden = true
            avatarView.backgroundColor = nil
            avatarView.setRemoteImage(avatarURL, placeholderSymbol: "person.crop.circle")
        } else {
            initialsLabel.isHidden = false
            initialsLabel.text = item.initials
            avatarView.backgroundColor = tintColor.withAlphaComponent(0.2)
        }

        nameLabel.text = item.author
        let meta = [item.rating, item.date].compactMap { $0 }.joined(separator: " · ")
        metaLabel.text = meta
        metaLabel.isHidden = meta.isEmpty

        contentLabel.text = item.content
        contentLabel.numberOfLines = item.isExpanded ? 0 : Self.collapsedLines

        let isCollapsible = item.content.count > Self.collapsibleLength
        toggleButton.isHidden = !isCollapsible
        toggleButton.configuration?.title = item.isExpanded
            ? String(localized: "Show less")
            : String(localized: "Read more")
        openButton.isHidden = !item.canOpenOnTMDB
        buttonRow.isHidden = !isCollapsible && !item.canOpenOnTMDB
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        if !initialsLabel.isHidden {
            avatarView.backgroundColor = tintColor.withAlphaComponent(0.2)
        }
    }
}
