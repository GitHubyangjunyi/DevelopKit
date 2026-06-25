//
//  AVAuthorizationStatuss+Rx.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation
import Photos
import PhotosUI
import RxSwift
import RxCocoa

extension PHAuthorizationStatus {
	public var failureReason: String? {
		switch self {
		case .notDetermined:
			return "NOT DETERMINED."
		case .restricted:
			return "RESTRICTED"
		case .denied:
			return "DENIED"
		case .authorized:
			return "AUTHORIZED"
		case .limited:
			return "LIMITED"
		@unknown default:
			return "UNKNOWN STATUS"
		}
	}
	
	/// A localized message describing how one might recover from the failure.
	public var recoverySuggestion: String? {
		switch self {
		case .notDetermined:
			return "NOT DETERMINED."
		case .restricted:
			return "RESTRICTED"
		case .denied:
			return "DENIED"
		case .authorized:
			return "AUTHORIZED"
		case .limited:
			return "LIMITED"
		@unknown default:
			return "UNKNOWN STATUS"
		}
	}
	
	/// A localized message providing "help" text if the user requests help.
	public var helpAnchor: String? {
		switch self {
		case .notDetermined:
			return "NOT DETERMINED."
		case .restricted:
			return "RESTRICTED"
		case .denied:
			return "DENIED"
		case .authorized:
			return "AUTHORIZED"
		case .limited:
			return "LIMITED"
		@unknown default:
			return "UNKNOWN STATUS"
		}
	}
}

public extension PHPhotoLibrary {
	/// 检查或请求相册权限
	static var chekAuthorizationStatus: Single<PHAuthorizationStatus> {
		Single.create { observer in
			let status = PHPhotoLibrary.authorizationStatus
			switch status {
			case .notDetermined:
				/// 请求权限
				PHPhotoLibrary.compatibleRequestAuthorization { updatedStatus in
					observer(.success(updatedStatus))
				}
			default:
				observer(.success(status))
			}
			return Disposables.create()
		}
		.observe(on: MainScheduler.instance)
	}
	
	/// 当前相册权限
	static var authorizationStatus: PHAuthorizationStatus {
		return authorizationStatus(for: .readWrite)
	}
	
	/// 请求相册权限
	/// - Parameter handler: 处理回调
	static func compatibleRequestAuthorization(_ handler: @escaping (PHAuthorizationStatus) -> Void) {
		requestAuthorization(for: .readWrite, handler: handler)
	}
}
