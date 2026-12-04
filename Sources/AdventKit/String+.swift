//
//  String+.swift
//  AdventKit
//
//  Created by Matthew Judy on 12/4/23.
//


extension String
{
    package var integers: [Int]
    {
        self.compactMap(\.wholeNumberValue)
    }


    package func applying(replacements: [(searchString: String, replacement: String)]) -> String
    {
        replacements.reduce(self) { $0.replacing($1.searchString, with: $1.replacement) }
    }
}
