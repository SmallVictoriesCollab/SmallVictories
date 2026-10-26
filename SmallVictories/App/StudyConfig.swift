//
//  StudyConfig.swift
//  SmallVictories
//

import Foundation

/// Ajustes de cada build que se sube a TestFlight. Revísalos antes de archivar.
enum StudyConfig {
    /// true: build para participantes; su cuenta se crea con `is_participant = true`.
    /// false: build para los demás; sus datos se suben igual, con `is_participant = false`.
    static let isParticipantBuild = true

    /// Día en que la app pasa de la fase A (lineal) a la B (autonomía), desde las 00:00 en la hora del teléfono.
    /// nil: se queda en lineal y el modo solo se cambia desde el panel del investigador.
    /// Ejemplo: `DateComponents(year: 2026, month: 11, day: 10)`
    static let phaseBStart: DateComponents? = nil

    /// `phaseBStart` como fecha.
    static var phaseBStartDate: Date? {
        phaseBStart.flatMap { Calendar.current.date(from: $0) }
    }
}
