//
//  main.swift
//  structabl-mcp
//
//  stdio MCP bridge for Claude. It ships inside Structabl.app (Contents/Helpers, sandboxed with the app group)
//  and the Claude plugin starts it from there. Claude launches this executable and speaks MCP
//  (newline-delimited JSON-RPC) over stdin/stdout. The bridge holds no Structabl logic:
//  it answers the protocol handshake itself (incl. the server instructions) and forwards `tools/*`, `resources/*` (ui:// pages) and `prompts/*`
//  to the running Structabl macOS app over a Unix socket in the app-group container.
//  stdout is reserved for protocol messages — all diagnostics go to stderr.
//

import AppKit
import Foundation

// MARK: Configuration

/// Must match `MCPBridgeConstants.appGroupIdentifier` in the app (Features/MCP/macOS).
let appGroupIdentifier = "JPP9728NL8.structabl.mcp"
let appBundleIdentifier = "structabl.erp.mac"
/// The shared app-group container. The bridge is sandboxed, so NSHomeDirectory() would point into its own
/// container; the group container API returns the real path, sandboxed or not.
let socketPath = (FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier)
    ?? URL(fileURLWithPath: NSHomeDirectory() + "/Library/Group Containers/\(appGroupIdentifier)"))
    .appendingPathComponent("mcp.sock").path

let serverName = "structabl"
let serverVersion = "0.8.5"

/// Sent once at connection: global rules and glossary only (≤ 2,000 chars, see the structabl-mcp-design skill).
/// Step-by-step workflows are MCP prompts in the app (`MCPPromptRegistry`); keep this text in sync with the tools.
let serverInstructions = """
    Structabl ERP for manufacturing: parts, assemblies, inventory, purchasing, projects, production.
    Rules:
    - Never guess. Status "needs_input" means nothing was written: ask the user in your question dialog (suggestions as choices) and end your turn until they answer; then call again. Never answer a question or set confirm=true yourself.
    - Write tools change real company data: confirm the plan with the user first. pick_items, receive_purchase_order and add_reservations: dryRun first; the page shows the plan and its button books exactly that plan.
    - Offer suggestions (shortages, nextSteps) to the user; never execute them unasked.
    - To see, show or view data call `show` (view table to compare or sort); to work with data use search/get; to see or edit in the app use `open`. create_* results already show a page.
    - Exports: ask which folder, subfolder and file name (suggest the default); never guess a path.
    - BOM → assembly: match_bom_lines, resolve questions, create sub-assemblies bottom-up, then create_assembly_from_bom.
    Units:
    - Quantities and prices are in the item's unit. Raw `get` fields (measure, rawAmount, rawInventory, maxMeasure, rawOrderQuantity) are in the base unit (m, kg, m³, pcs).
    - Partial Unit of Measure (parts with inventoryCategoriesEnabled): ordered and stocked as whole pieces of a fixed size but used by m, kg or l (cable reels, hose rolls, steel bars and tubes, wooden planks). Quantities, prices and component quantity count pieces; sizes, measure per piece and stock totals are in breakdownUnit. Creating such material: ask whether it is Partial UoM and which sizes, never unit m. Concept and setup: workflow partial_unit_of_measure.
    - A purchase line orders one size (inventorySectionId), changeable while the order is todo.
    - Stock is stored as lots (quantity × piece measure); serialized pieces are single, with a trace (search/get type inventory).
    """
let defaultProtocolVersion = "2025-06-18"
/// How long to wait for the app to start listening after launching it
let appLaunchTimeout: TimeInterval = 30
/// How long to wait for a running app to listen again (it checks its socket every 2 s, see MCPBridgeListener)
let appRelistenTimeout: TimeInterval = 8

// MARK: Output

func log(_ message: String) {
    FileHandle.standardError.write(Data("[structabl-mcp] \(message)\n".utf8))
} // end func

/// Writes one JSON-RPC message to stdout as a single line
func writeMessage(_ object: [String: Any]) {
    guard var data = try? JSONSerialization.data(withJSONObject: object) else {
        log("failed to encode outgoing message")
        return
    } // end guard
    data.append(0x0A)
    FileHandle.standardOutput.write(data)
} // end func

func respond(id: Any, result: [String: Any]) {
    writeMessage(["jsonrpc": "2.0", "id": id, "result": result])
} // end func

func respond(id: Any, errorCode: Int, message: String) {
    writeMessage(["jsonrpc": "2.0", "id": id, "error": ["code": errorCode, "message": message]])
} // end func

// MARK: Unix socket

/// Connects to the app's socket, or returns nil when nothing is listening
func connectToSocket() -> Int32? {
    let fd = socket(AF_UNIX, SOCK_STREAM, 0)
    guard fd >= 0 else { return nil }

    var address = sockaddr_un()
    address.sun_family = sa_family_t(AF_UNIX)
    let pathBytes = Array(socketPath.utf8)
    guard pathBytes.count < MemoryLayout.size(ofValue: address.sun_path) else {
        log("socket path too long: \(socketPath)")
        close(fd)
        return nil
    } // end guard
    withUnsafeMutableBytes(of: &address.sun_path) { buffer in
        buffer.copyBytes(from: pathBytes)
        buffer[pathBytes.count] = 0
    } // end withUnsafeMutableBytes

    let result = withUnsafePointer(to: &address) { pointer in
        pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
            connect(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
        } // end withMemoryRebound
    } // end withUnsafePointer
    guard result == 0 else {
        let reason = errno
        close(fd)
        // ENOENT: no socket file (app never listened); ECONNREFUSED: a file left behind with nobody listening
        if reason != ENOENT && reason != ECONNREFUSED { log("connect failed — errno \(reason)") }
        return nil
    } // end guard
    return fd
} // end func

/// retries the socket until `timeout`
func waitForSocket(_ timeout: TimeInterval) -> Int32? {
    let deadline = Date().addingTimeInterval(timeout)
    while Date() < deadline {
        Thread.sleep(forTimeInterval: 0.5)
        if let fd = connectToSocket() { return fd }
    } // end while
    return nil
} // end func

/// The Structabl app this bridge ships in (…/Structabl.app/Contents/Helpers/structabl-mcp), else the installed app
func hostAppURL() -> URL? {
    let executable = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
    let bundle = executable.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    if bundle.pathExtension == "app" { return bundle }
    return NSWorkspace.shared.urlForApplication(withBundleIdentifier: appBundleIdentifier)
} // end func

/// Connects to the app; when it is not running, launches it in the background and retries until it listens.
/// A running app that doesn't answer is waited for (it re-listens by itself), never launched a second time.
func connectToApp() throws -> Int32 {
    if let fd = connectToSocket() { return fd }

    if !NSRunningApplication.runningApplications(withBundleIdentifier: appBundleIdentifier).isEmpty {
        log("app running but its socket does not answer, waiting")
        if let fd = waitForSocket(appRelistenTimeout) { return fd }
        throw ForwardError.appUnreachable
    } // end if

    guard let appURL = hostAppURL() else {
        log("Structabl app not found (\(appBundleIdentifier)); install it in /Applications")
        throw ForwardError.appNotInstalled
    } // end guard
    log("app not running, launching \(appURL.path)")
    // NSWorkspace works from the sandbox (running /usr/bin/open does not); launch in the background
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.activates = false
    NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { _, error in
        if let error { log("failed to launch app: \(error.localizedDescription)") }
    } // end openApplication

    if let fd = waitForSocket(appLaunchTimeout) { return fd }
    throw ForwardError.appNotRunning
} // end func

func writeAll(_ fd: Int32, _ data: Data) -> Bool {
    var offset = 0
    return data.withUnsafeBytes { buffer in
        while offset < data.count {
            let written = write(fd, buffer.baseAddress! + offset, data.count - offset)
            if written <= 0 { return false }
            offset += written
        } // end while
        return true
    } // end withUnsafeBytes
} // end func

/// Reads up to the first newline (one frame per connection)
func readFrame(from fd: Int32) -> Data? {
    var data = Data()
    var chunk = [UInt8](repeating: 0, count: 4096)
    while true {
        let count = read(fd, &chunk, chunk.count)
        if count <= 0 { return data.isEmpty ? nil : data }
        if let newline = chunk[0..<count].firstIndex(of: 0x0A) {
            data.append(contentsOf: chunk[0..<newline])
            return data
        } // end if
        data.append(contentsOf: chunk[0..<count])
    } // end while
} // end func

// MARK: Forwarding

enum ForwardError: Error {
    /// no Structabl app on this Mac
    case appNotInstalled
    /// not running, and launching it did not bring it up in time
    case appNotRunning
    /// running, but its connector socket does not answer
    case appUnreachable
    /// connected, but the app closed the connection before answering (quit or crashed during the call)
    case connectionLost
    case invalidResponse

    /// what Claude tells the user (signed out / wrong organization is answered by the app itself)
    var message: String {
        switch self {
        case .appNotInstalled: "Structabl for Mac is not installed on this Mac. Install it in /Applications, open it and sign in."
        case .appNotRunning: "Structabl for Mac is not running on this Mac and did not start within \(Int(appLaunchTimeout)) s. Open Structabl and sign in, then try again."
        case .appUnreachable: "Structabl for Mac is running on this Mac but its Claude connector does not answer. Quit Structabl (also any second copy, e.g. one started from Xcode) and open it again, then try again."
        case .connectionLost: "Structabl closed the connection before answering (it quit or crashed during the call). Open Structabl; if the call changed data, check the result with get before retrying."
        case .invalidResponse: "Could not read the response from Structabl."
        } // end switch
    } // end var
} // end enum

/// Sends one request to the app and returns its response object (`result` or `error`)
func forwardToApp(method: String, params: [String: Any]) throws -> [String: Any] {
    let fd = try connectToApp()
    defer { close(fd) }

    // the app refuses tool calls from a bridge older than it supports (`MCPBridgeListener.minimumBridgeVersion`)
    var request = try JSONSerialization.data(withJSONObject: ["method": method, "params": params, "bridgeVersion": serverVersion])
    request.append(0x0A)
    guard writeAll(fd, request), let frame = readFrame(from: fd) else { throw ForwardError.connectionLost }
    guard let response = try? JSONSerialization.jsonObject(with: frame) as? [String: Any] else { throw ForwardError.invalidResponse }
    return response
} // end func

/// Relays the app's answer to Claude, or reports why the app could not be reached
func forward(id: Any, method: String, params: [String: Any]) {
    do {
        let response = try forwardToApp(method: method, params: params)
        if let result = response["result"] as? [String: Any] {
            respond(id: id, result: result)
        } else if let error = response["error"] as? [String: Any] {
            respond(id: id, errorCode: error["code"] as? Int ?? -32603, message: error["message"] as? String ?? "Structabl returned an error")
        } else {
            respond(id: id, errorCode: -32603, message: "Structabl returned an empty response")
        } // end if
    } catch let error as ForwardError where error != .invalidResponse {
        log("forward failed: \(error)")
        let message = error.message
        if method == "tools/call" {
            // a tool-level error lets Claude explain the problem to the user
            respond(id: id, result: ["isError": true, "content": [["type": "text", "text": message]]])
        } else {
            respond(id: id, errorCode: -32000, message: message)
        } // end if
    } catch {
        log("forward failed: \(error)")
        respond(id: id, errorCode: -32603, message: ForwardError.invalidResponse.message)
    } // end do catch
} // end func

// MARK: Protocol loop

func handle(_ message: [String: Any]) {
    // notifications (no id) need no response
    guard let id = message["id"], let method = message["method"] as? String else { return }
    let params = message["params"] as? [String: Any] ?? [:]

    switch method {
    case "initialize":
        // echo the client's protocol version so any supported revision is accepted
        let version = params["protocolVersion"] as? String ?? defaultProtocolVersion
        respond(id: id, result: [
            "protocolVersion": version,
            // resources: the ui:// pages (MCP Apps) the app serves; prompts: the workflows in MCPPromptRegistry
            "capabilities": ["tools": ["listChanged": false], "resources": ["listChanged": false], "prompts": ["listChanged": false]],
            "serverInfo": ["name": serverName, "version": serverVersion],
            "instructions": serverInstructions
        ])
    case "ping":
        respond(id: id, result: [:])
    case "tools/list", "tools/call", "resources/list", "resources/read", "prompts/list", "prompts/get":
        forward(id: id, method: method, params: params)
    default:
        respond(id: id, errorCode: -32601, message: "Method not found: \(method)")
    } // end switch
} // end func

signal(SIGPIPE, SIG_IGN)
log("started, app socket: \(socketPath)")

while let line = readLine(strippingNewline: true) {
    guard !line.isEmpty,
          let object = try? JSONSerialization.jsonObject(with: Data(line.utf8)) as? [String: Any]
    else { continue }
    handle(object)
} // end while

log("stdin closed, exiting")
