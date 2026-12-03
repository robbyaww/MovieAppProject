//
//  TrailerCardView.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class TrailerCardView: UIView {
    var onTap: (() -> Void)?

    private let thumbnailView = UIImageView()
    private let playIcon = UIImageView(image: UIImage(systemName: "play.circle.fill"))
    private let nameLabel = UILabel.make(.subheadline)
    private let emptyLabel = UILabel.make(.subheadline, color: .secondaryLabel)

    override init(frame: CGRect) {
        super.init(frame: frame)
        let headerLabel = UILabel.make(.headline)
        headerLabel.text = String(localized: "Trailer")
        emptyLabel.text = String(localized: "No trailer available")

        thumbnailView.contentMode = .scaleAspectFill
        thumbnailView.clipsToBounds = true
        thumbnailView.layer.cornerRadius = Theme.Radius.card
        thumbnailView.layer.cornerCurve = .continuous
        playIcon.tintColor = .white
        playIcon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 48)
        thumbnailView.addSubview(playIcon)

        let stack = UIStackView(arrangedSubviews: [headerLabel, thumbnailView, nameLabel, emptyLabel])
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.s
        addSubview(stack)

        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        thumbnailView.snp.makeConstraints { $0.height.equalTo(thumbnailView.snp.width).multipliedBy(9.0 / 16.0) }
        playIcon.snp.makeConstraints { $0.center.equalToSuperview() }

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        isAccessibilityElement = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func handleTap() {
        onTap?()
    }

    func configure(_ trailer: TrailerViewModel?) {
        let hasTrailer = trailer != nil
        thumbnailView.isHidden = !hasTrailer
        nameLabel.isHidden = !hasTrailer
        emptyLabel.isHidden = hasTrailer
        isUserInteractionEnabled = hasTrailer

        nameLabel.text = trailer?.title
        thumbnailView.setRemoteImage(trailer?.thumbnailURL, placeholderSymbol: "play.rectangle")
        accessibilityLabel = trailer.map { String(localized: "Play trailer: \($0.title)") } ?? emptyLabel.text
        accessibilityTraits = hasTrailer ? .button : .staticText
    }
}
