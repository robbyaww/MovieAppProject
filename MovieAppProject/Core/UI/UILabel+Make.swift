//
//  UILabel+Make.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

extension UILabel {
    static func make(_ style: UIFont.TextStyle, color: UIColor = .label, lines: Int = 0) -> UILabel {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = color
        label.numberOfLines = lines
        return label
    }
}

extension UIFont {
    func withTraits(_ traits: UIFontDescriptor.SymbolicTraits) -> UIFont {
        guard let descriptor = fontDescriptor.withSymbolicTraits(traits) else { return self }
        return UIFont(descriptor: descriptor, size: 0)
    }
}
