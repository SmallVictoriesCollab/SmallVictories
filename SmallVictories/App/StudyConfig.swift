//
//  StudyConfig.swift
//  SmallVictories
//

/// Ajustes de cada build que se sube a TestFlight. Revísalos antes de archivar.
enum StudyConfig {
    /// true: build para participantes; su cuenta se crea con `is_participant = true`.
    /// false: build para los demás; sus datos se suben igual, con `is_participant = false`.
    static let isParticipantBuild = true
}
