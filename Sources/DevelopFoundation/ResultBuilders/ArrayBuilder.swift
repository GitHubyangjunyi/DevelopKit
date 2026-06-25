//
//  ArrayBuilder.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

@resultBuilder
public enum ArrayBuilder<E> {
	
	public static func buildEither(first component: [E]) -> [E] {
		component
	}
	
	public static func buildEither(second component: [E]) -> [E] {
		component
	}
	
	public static func buildOptional(_ component: [E]?) -> [E] {
		component ?? []
	}
	
	public static func buildExpression(_ expression: E) -> [E] {
		[expression]
	}
	
	public static func buildExpression(_ expression: [E]) -> [E] {
		expression
	}
	
	public static func buildExpression(_ expression: ()) -> [E] {
		[]
	}
	
	public static func buildExpression(_ expression: E?) -> [E] {
		if let e = expression {
			return [e]
		}
		return []
	}
	
	public static func buildBlock(_ components: [E]...) -> [E] {
		components.flatMap { $0 }
	}
	
	public static func buildArray(_ components: [[E]]) -> [E] {
		Array(components.joined())
	}
}

public extension ArrayBuilder where E: Hashable {
	public static func buildExpression(_ expression: Set<E>) -> [E] {
		expression.array
	}
}
