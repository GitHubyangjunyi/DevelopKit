//
//  ObservableConvertibleType+Collection.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/9/29.
//

import Foundation
import RxSwift

public extension ObservableConvertibleType where Element: Collection {
	
	func removeDuplicates<Value>(at keyPath: KeyPath<Element.Element, Value>) -> Observable<[Element.Element]> where Value: Equatable {
		asObservable().map { collection in
			collection.removeDuplicates(at: keyPath)
		}
	}
	
	var isEmpty: Observable<Bool> {
		asObservable().map(\.isEmpty)
	}
	
	var isNotEmpty: Observable<Bool> {
		asObservable().map(\.isNotEmpty)
	}
	
	/// Emit filled elements only.
	var filled: Observable<Element> {
		asObservable().compactMap(\.filledOrNil)
	}
	
	/// Emit nil if the collection is empty.
	var filledOrNil: Observable<Element?> {
		asObservable().map(\.filledOrNil)
	}
}
