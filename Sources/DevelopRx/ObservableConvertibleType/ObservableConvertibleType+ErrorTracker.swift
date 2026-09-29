//
//  ObservableConvertibleType+ErrorTracker.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/9/29.
//

import Foundation
import RxSwift

public extension ObservableConvertibleType {
	/// 跟踪错误
	/// - Parameters:
	///   - tracker: 错误跟踪者
	///   - respondDepth: 响应深度 | nextResponder的深度, 如UIView的父视图
	/// - Returns: 观察序列
	func trackError(_ tracker: ErrorTracker?, isFatal: Bool = true, respondDepth: Int = 0) -> Observable<Element> {
		asObservable().do { _ in } onError: {
			[weak tracker] error in
			/// 初值设置为tracker
			var responder = tracker
			/// 确保传入参数(响应深度)合法
			guard respondDepth >= 0 else {
				responder?.trackError(error, isFatal: isFatal)
				return
			}
			for _ in 0 ..< respondDepth {
				// if let nextTracker = responder.flatMap(\.next) as? ErrorTracker {
				if let nextTracker = nextErrorTracker(after: responder) {
					responder = nextTracker
				}
			}
			responder?.trackError(error, isFatal: isFatal)
		}
	}
	
	/// 沿响应者链向下查找错误跟踪者 | UIResponder.next 为主 actor 隔离属性需在主线程访问
	private func nextErrorTracker(after responder: ErrorTracker?) -> ErrorTracker? {
		if Thread.isMainThread {
			return MainActor.assumeIsolated { responder.flatMap(\.next) as? ErrorTracker }
		}
		return DispatchQueue.main.sync {
			MainActor.assumeIsolated { responder.flatMap(\.next) as? ErrorTracker }
		}
	}
}

// MARK: - 扩展事件类型为EventConvertible的事件序列
public extension ObservableConvertibleType where Element: EventConvertible {
	/// 跟踪错误事件
	/// - Parameters:
	///   - tracker: 错误跟踪者
	///   - respondDepth: 响应深度 | nextResponder的深度, 如UIView的父视图
	/// - Returns: 观察序列
	func trackErrorEvent(_ tracker: ErrorTracker?, respondDepth: Int = 0) -> Observable<Event<Element.Element>> {
		asObservable()
			.dematerialize()
			.trackError(tracker, respondDepth: respondDepth)
			.materialize()
	}
}
