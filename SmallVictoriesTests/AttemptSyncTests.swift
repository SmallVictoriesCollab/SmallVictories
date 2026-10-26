//
//  AttemptSyncTests.swift
//  SmallVictoriesTests
//
//  Qué errores detienen la cola de subida: solo los de conexión. Si Supabase rechaza un intento,
//  ese se queda pendiente y los demás se siguen subiendo.
//

import Foundation
import Testing
import Supabase
@testable import SmallVictories

@MainActor
struct AttemptSyncTests {
    private func httpError(status: Int) throws -> HTTPError {
        let url = try #require(URL(string: "https://example.supabase.co/rest/v1/attempts"))
        let response = try #require(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
        return HTTPError(data: Data(), response: response)
    }

    @Test func noNetworkStopsTheQueue() {
        #expect(AttemptSync.isConnectionError(URLError(.notConnectedToInternet)))
        #expect(AttemptSync.isConnectionError(URLError(.timedOut)))
    }

    @Test func serverDownStopsTheQueue() throws {
        #expect(AttemptSync.isConnectionError(try httpError(status: 503)))
    }

    @Test func rejectedAttemptDoesNotStopTheQueue() throws {
        // p. ej. una columna que ya no existe o un valor que rompe un check.
        #expect(!AttemptSync.isConnectionError(PostgrestError(code: "42703", message: "column does not exist")))
        #expect(!AttemptSync.isConnectionError(try httpError(status: 400)))
    }
}
