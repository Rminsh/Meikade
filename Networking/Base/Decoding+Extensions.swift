//
//  Decoding+Extensions.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import Foundation

extension KeyedDecodingContainer {
    func decodeIntOrString(forKey key: Key) throws -> Int {
        if let value = try? decode(Int.self, forKey: key) {
            return value
        }
        
        if let string = try? decode(String.self, forKey: key),
           let value = Int(string) {
            return value
        }
        
        throw DecodingError.dataCorruptedError(
            forKey: key,
            in: self,
            debugDescription: "Expected Int or numeric String"
        )
    }
    
    func decodeIntOrStringIfPresent(forKey key: Key) throws -> Int? {
        guard contains(key), try decodeNil(forKey: key) == false else {
            return nil
        }
        return try decodeIntOrString(forKey: key)
    }
}
