//
//  StudyConfig.swift
//  SmallVictories
//

import Foundation

/// Ajustes de cada build que se sube a TestFlight. Revísalos antes de archivar.
enum StudyConfig {
    /// true: build del estudio. Pide el consentimiento y sube los intentos a Supabase.
    /// false: build pública. Nada sale del teléfono: sin consentimiento, sin Configuración y sin intentos guardados.
    static let usesDatabase = false

    /// Día en que la app pasa de la fase A (lineal) a la B (autonomía), desde las 00:00 en la hora del teléfono.
    /// nil: se queda en lineal y el modo solo se cambia desde el panel del investigador.
    /// Ejemplo: `DateComponents(year: 2026, month: 11, day: 10)`
    static let phaseBStart: DateComponents? = DateComponents(year: 2026, month: 10, day: 25)

    /// `phaseBStart` como fecha.
    static var phaseBStartDate: Date? {
        phaseBStart.flatMap { Calendar.current.date(from: $0) }
    }
}
