//
//  SingleValueBuilder.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

@resultBuilder
public enum SingleValueBuilder<E> {
	public static func buildBlock(_ components: E) -> E {
		components
	}
	
	public static func buildEither(first component: E) -> E {
		component
	}
	
	public static func buildEither(second component: E) -> E {
		component
	}
	
	public static func buildOptional(_ component: E) -> E {
		component
	}
	
	public static func buildLimitedAvailability(_ component: E) -> E {
		component
	}
}
