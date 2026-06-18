//
//  Convertable.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/12.
//

import Foundation

public protocol Convertable {
	func `as`<T>(_ type: T.Type) -> T?
}

public extension Convertable {
	public func `as`<T>(_ type: T.Type) -> T? {
		self as? T
	}
}

extension NSObject: Convertable {}
extension Optional: Convertable {}

public extension Error {
	public func `as`<T>(_ type: T.Type) -> T? {
		self as? T
	}
}
