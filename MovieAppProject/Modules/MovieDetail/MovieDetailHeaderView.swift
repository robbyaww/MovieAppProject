//
//  MovieDetailHeaderView.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class MovieDetailHeaderView: UIView {
    private let backdropView = UIImageView()
    private let posterView = UIImageView()
    private let titleLabel = UILabel.make(.title2)
    private let taglineLabel = UILabel.make(.subheadline, color: .secondaryLabel)

    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel.font = .preferredFont(forTextStyle: .title2).withTraits(.traitBold)
        taglineLabel.font = .preferredFont(forTextStyle: .subheadline).withTraits(.traitItalic)

        for imageView in [backdropView, posterView] {
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.isAccessibilityElement = false
        }
        posterView.layer.cornerRadius = Theme.Radius.poster
        posterView.layer.cornerCurve = .continuous
        posterView.layer.borderWidth = 2
        posterView.layer.borderColor = UIColor.white.cgColor

        for subview in [backdropView, posterView, titleLabel, taglineLabel] {
            addSubview(subview)
        }

        backdropView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(backdropView.snp.width).multipliedBy(9.0 / 16.0)
        }
        posterView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(Theme.Spacing.m)
            make.centerY.equalTo(backdropView.snp.bottom)
            make.width.equalTo(100)
            make.height.equalTo(posterView.snp.width).multipliedBy(1.5)
            make.bottom.lessThanOrEqualToSuperview()
            make.bottom.equalToSuperview().priority(.low)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(backdropView.snp.bottom).offset(Theme.Spacing.s)
            make.leading.equalTo(posterView.snp.trailing).offset(Theme.Spacing.m)
            make.trailing.equalToSuperview().inset(Theme.Spacing.m)
        }
        taglineLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(Theme.Spacing.xs)
            make.leading.trailing.equalTo(titleLabel)
            make.bottom.lessThanOrEqualToSuperview()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String, tagline: String?, backdropURL: URL?, posterURL: URL?) {
        titleLabel.text = title
        taglineLabel.text = tagline
        taglineLabel.isHidden = tagline == nil
        backdropView.setRemoteImage(backdropURL, placeholderSymbol: "photo")
        posterView.setRemoteImage(posterURL)
    }
}
