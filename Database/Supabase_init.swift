//
//  Supabase_init.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 20/10/26.
//

import Foundation
import Supabase

let supabaseURL: URL = {
    guard let urlString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
          let url = URL(string: urlString) else {
        fatalError("SUPABASE_URL must contain a valid URL.")
    }
    return url
}()

let supabaseKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_KEY") as? String ?? ""

let client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseKey)
