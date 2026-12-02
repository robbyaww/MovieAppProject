//
//  UIImageView+Remote.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Kingfisher
import SnapKit
import UIKit

extension UIImageView {
    func setRemoteImage(_ url: URL?, placeholderSymbol: String = "film") {
        kf.setImage(
            with: url,
            placeholder: SymbolPlaceholderView(systemName: placeholderSymbol),
            options: [.transition(.fade(0.2))]
        )
    }

    func cancelRemoteImage() {
        kf.cancelDownloadTask()
        image = nil
    }
}

final class SymbolPlaceholderView: UIView, Placeholder {
    init(systemName: String) {
        super.init(frame: .zero)
        backgroundColor = .secondarySystemFill

        let icon = UIImageView(image: UIImage(systemName: systemName))
        icon.tintColor = .tertiaryLabel
        icon.contentMode = .scaleAspectFit
        addSubview(icon)
        icon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.3)
            make.height.equalTo(icon.snp.width)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

