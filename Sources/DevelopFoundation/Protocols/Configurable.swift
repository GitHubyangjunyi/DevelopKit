//
//  Configurable.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

/// 初始化协议，必须要初始化的地方都可以使用
public protocol SimpleInitializer {
	init()
}

public protocol Configurable {
	@discardableResult
	mutating func configure(_ configurator: (inout Self) -> Void) -> Self
}

public protocol ClassConfigurable: AnyObject {}
public protocol ClassNewInstanceConfigurable: SimpleClassConfigurable {}

/// 协议组合
public typealias SimpleConfigurable = SimpleInitializer & Configurable
public typealias SimpleClassConfigurable = SimpleInitializer & ClassConfigurable

public protocol InstanceFactory {
	static func make(_ configurator: (inout Self) -> Void) -> Self
}

public extension Configurable {
	@discardableResult
	public mutating func configure(_ configurator: (inout Self) -> Void) -> Self {
		configurator(&self)
		return self
	}
}

public extension InstanceFactory where Self: SimpleConfigurable {
	static func make(_ configurator: (inout Self) -> Void) -> Self {
		var retval = Self()
		return retval.configure(configurator)
	}
}

public extension ClassConfigurable {
	@discardableResult
	public func configure(_ configurator: (Self) -> Void) -> Self {
		configurator(self)
		return self
	}
}

public extension ClassNewInstanceConfigurable {
	/// 工厂类方法，创建对象
	public static func make(_ configurator: (inout Self) -> Void) -> Self {
		var retval = Self()
		configurator(&retval)
		return retval
	}
}

extension NSObject: ClassNewInstanceConfigurable {}
