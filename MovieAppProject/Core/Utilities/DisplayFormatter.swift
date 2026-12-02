//
//  DisplayFormatter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

enum DisplayFormatter {
    static func runtime(minutes: Int?) -> String? {
        guard let minutes, minutes > 0 else { return nil }
        let hours = minutes / 60
        let rest = minutes % 60
        switch (hours, rest) {
        case (0, _): return "\(rest)m"
        case (_, 0): return "\(hours)h"
        default: return "\(hours)h \(rest)m"
        }
    }

    static func year(_ date: Date?) -> String {
        guard let date else { return String(localized: "TBA") }
        return date.formatted(Date.FormatStyle(timeZone: .gmt).year())
    }

    static func releaseDate(_ date: Date?) -> String {
        guard let date else { return String(localized: "TBA") }
        return date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, timeZone: .gmt))
    }

    static func shortDate(_ date: Date?) -> String? {
        date?.formatted(date: .abbreviated, time: .omitted)
    }

    static func rating(average: Double, votes: Int) -> String {
        guard votes > 0 else { return String(localized: "Not rated") }
        return "★ " + String(format: "%.1f", average)
    }

    static func votes(_ count: Int) -> String {
        String(localized: "\(count.formatted()) votes")
    }
}

