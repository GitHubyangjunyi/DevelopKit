//
//  FileLogger.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/11/19.
//

import Foundation

public final class FileLogger: @unchecked Sendable {
	
	public static let shared = FileLogger()
	
	public let fileURL: URL
	public let alsoPrints: Bool
	public let maxFileSize: UInt64
	
	/// 最低记录级别低于该级别的日志直接丢弃
	public var minimumLevel: LogLevel {
		get { executeSync { _minimumLevel } }
		set { executeSync { _minimumLevel = newValue } }
	}
	
	private let formatter = DateFormatter()
	private static let queueKey = DispatchSpecificKey<Void>()
	private let queue = DispatchQueue(label: "com.developkit.filelogger")
	
	private var didMarkSession = false
	private var didWarnOpenFailure = false
	private var currentFileSize: UInt64 = 0
	private var _minimumLevel: LogLevel = .debug
	
	private var fileHandle: FileHandle?
	
	/// - Parameters:
	///   - fileURL: 日志文件完整路径，`nil` 时使用默认位置 `Logs/Log.log`
	///   - alsoPrints: 是否同时输出到控制台
	///   - maxFileSize: 文件大小上限默认 100 MB，超限后轮转到 `.old` 文件
	public init(fileURL: URL? = nil, alsoPrints: Bool = true, maxFileSize: UInt64 = 100 * 1024 * 1024) {
		self.fileURL = fileURL ?? FileManager.default
			.urls(for: .documentDirectory, in: .userDomainMask)[0]
			.appendingPathComponent("Logs/Log.log")
		self.alsoPrints = alsoPrints
		self.maxFileSize = maxFileSize
		formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
		formatter.locale = Locale(identifier: "en_US_POSIX")
		queue.setSpecific(key: Self.queueKey, value: ())
	}
	
	deinit {
		try? fileHandle?.close()
	}
	
	/// 以文件名创建
	/// - Parameters:
	///   - fileName: 日志文件名，例如 `"XXXX.log"`
	///   - alsoPrints: 是否同时输出到控制台
	///   - maxFileSize: 文件大小上限（字节），默认 100MB
	public convenience init(fileName: String, alsoPrints: Bool = true, maxFileSize: UInt64 = 100 * 1024 * 1024) {
		let fileURL = FileManager.default
			.urls(for: .documentDirectory, in: .userDomainMask)[0]
			.appendingPathComponent("Logs/\(fileName)")
		self.init(fileURL: fileURL, alsoPrints: alsoPrints, maxFileSize: maxFileSize)
	}
	
	// MARK: - 以下仅允许在 queue 上执行
	/// 若调用方已在本队列上则直接执行避免串行队列对自身 sync 造成断言崩溃
	private func executeSync<T>(_ work: () -> T) -> T {
		if DispatchQueue.getSpecific(key: Self.queueKey) != nil {
			work()
		} else {
			queue.sync(execute: work)
		}
	}
	
	/// 提取文件路径最后的文件名
	private static func fileName(of fileID: StaticString) -> String {
		"\(fileID)".split(separator: "/").last.map(String.init) ?? "\(fileID)"
	}
	
	private func closeHandle() {
		try? fileHandle?.close()
		fileHandle = nil
	}
	
	/// 记录一条日志：消息与时间戳在调用点事件发生时刻同步求值再转入串行队列按提交顺序落盘
	/// - Parameters:
	///   - fileID: 调用点文件，默认自动捕获
	///   - line: 调用点行号，默认自动捕获
	///   - source: 日志来源，支持字符串字面量
	///   - level: 日志级别，默认 `.info`
	///   - message: 日志内容
	public func log(fileID: StaticString = #fileID, line: UInt = #line, source: LogSource, level: LogLevel = .info,
					_ message: sending @autoclosure () -> String) {
		let text = message()
		let timestamp = formatter.string(from: Date())
		let fileName = Self.fileName(of: fileID)
		queue.async { [self] in
			guard level >= _minimumLevel else { return }
			append(text, timestamp: timestamp, level: level, source: source, fileName: fileName, line: line)
		}
	}
	
	/// 记录一条日志并等待落盘：`await` 返回时本条及此前全部日志均已写入文件
	public func logAndWait(fileID: StaticString = #fileID, line: UInt = #line, source: LogSource, level: LogLevel = .info,
						   _ message: sending @autoclosure () -> String) async {
		let text = message()
		let timestamp = formatter.string(from: Date())
		let fileName = Self.fileName(of: fileID)
		await withCheckedContinuation { continuation in
			queue.async { [self] in
				if level >= _minimumLevel {
					append(text, timestamp: timestamp, level: level, source: source, fileName: fileName, line: line)
				}
				continuation.resume()
			}
		}
	}
	
	// MARK: - 内部实现追加日志
	private func append(_ text: String, timestamp: String, level: LogLevel, source: LogSource, fileName: String, line: UInt) {
		if !didMarkSession {
			didMarkSession = true
			appendLine("\n===== App重新启动后新一轮日志开始 \(timestamp) =====\n")
		}
		let levelTag = level.tag.isEmpty ? "" : "\(level.tag) "
		let formatted = "\(timestamp) [\(source.name)] \(levelTag)\(text) (\(fileName):\(line))"
		appendLine(formatted)
		if alsoPrints {
			print(formatted)
		}
	}
	
	private func appendLine(_ line: String) {
		guard let data = (line + "\n").data(using: .utf8) else { return }
		rotateIfNeeded()
		guard let handle = currentHandle() else { return }
		try? handle.write(contentsOf: data)
		currentFileSize += UInt64(data.count)
	}
	
	/// 超限后滚动：旧文件重命名为 `.old` 只保留最近一份
	private func rotateIfNeeded() {
		guard currentFileSize > maxFileSize else { return }
		closeHandle()
		let fileManager = FileManager.default
		// 移除目前存在的老的备份
		try? fileManager.removeItem(at: rotatedFileURL)
		do {
			// 将当前满的日志文件重命名为旧的日志保存
			try fileManager.moveItem(at: fileURL, to: rotatedFileURL)
		} catch {
			// 滚动失败退化为截断重建防止文件无限增长
			try? fileManager.removeItem(at: fileURL)
		}
		// 创建新的空日志文件
		_ = fileManager.createFile(atPath: fileURL.path, contents: nil)
		currentFileSize = 0
		guard let marker = "===== 日志超过大小上限，历史内容已轮转到 \(rotatedFileURL.lastPathComponent) =====\n".data(using: .utf8),
			  let handle = currentHandle() else { return }
		try? handle.write(contentsOf: marker)
		currentFileSize = UInt64(marker.count)
	}
	
	/// 滚动目标路径：`Log.log` -> `Log.old.log`
	private var rotatedFileURL: URL {
		let ext = fileURL.pathExtension
		if ext.isEmpty {
			return fileURL.appendingPathExtension("old")
		}
		return fileURL.deletingPathExtension().appendingPathExtension("old.\(ext)")
	}
	
	private func currentHandle() -> FileHandle? {
		if let fileHandle {
			return fileHandle
		}
		let fileManager = FileManager.default
		if !fileManager.fileExists(atPath: fileURL.path) {
			// 自定义路径可能位于不存在的子目录补齐中间目录
			try? fileManager.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
			guard fileManager.createFile(atPath: fileURL.path, contents: nil) else {
				warnOpenFailureOnce()
				return nil
			}
		}
		guard let handle = try? FileHandle(forWritingTo: fileURL) else {
			warnOpenFailureOnce()
			return nil
		}
		currentFileSize = (try? handle.seekToEnd()) ?? 0
		fileHandle = handle
		didWarnOpenFailure = false
		return handle
	}
	
	/// 文件无法创建/打开时每轮失败只告警一次
	private func warnOpenFailureOnce() {
		guard !didWarnOpenFailure else { return }
		didWarnOpenFailure = true
		print("[FileLogger] 无法打开日志文件 \(fileURL.path)，后续日志将被丢弃")
	}
	
	/// 等待所有已提交的写入落盘
	/// - Note: 串行队列同步屏障保证：`flush()` 返回时此前所有的内容均已写入文件
	public func flush() {
		executeSync {}
	}
	
	/// 读取全部日志内容
	public func readLog() -> String? {
		executeSync {
			(try? Data(contentsOf: fileURL)).flatMap { String(data: $0, encoding: .utf8) }
		}
	}
	
	/// 读取日志末尾内容（默认最近 256KB）从最近的完整行开始返回
	public func readTail(maxBytes: Int = 256 * 1024) -> String? {
		executeSync {
			guard let handle = try? FileHandle(forReadingFrom: fileURL) else { return nil }
			defer { try? handle.close() }
			guard let size = try? handle.seekToEnd() else { return nil }
			let offset = size > UInt64(maxBytes) ? size - UInt64(maxBytes) : 0
			if offset > 0 {
				try? handle.seek(toOffset: offset)
			}
			guard let data = try? handle.readToEnd() else { return nil }
			var text = String(decoding: data, as: UTF8.self)
			// 偏移起点可能落在某行中间,丢弃到首个换行符为止
			if offset > 0, let firstNewline = text.firstIndex(of: "\n") {
				text = String(text[firstNewline...].dropFirst())
			}
			return text
		}
	}
	
	/// 清空日志文件
	public func clear() {
		executeSync {
			closeHandle()
			try? FileManager.default.removeItem(at: fileURL)
			try? FileManager.default.removeItem(at: rotatedFileURL)
			currentFileSize = 0
			didMarkSession = false
			didWarnOpenFailure = false
		}
	}
}
