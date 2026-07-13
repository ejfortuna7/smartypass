//
//  UnlockActivityAttributes.swift
//  ReadGate — shared between the app and the ReadGateWidgets extension.
//  Both targets compile an identical copy; ActivityKit matches them by
//  type name and Codable layout, so keep the copies byte-identical.
//

import ActivityKit
import Foundation

public struct ReadGateUnlockAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// When the reward window began (fixed anchor for the countdown).
        public var start: Date
        /// When apps re-lock.
        public var expiry: Date

        public init(start: Date, expiry: Date) {
            self.start = start
            self.expiry = expiry
        }
    }

    public init() {}
}
