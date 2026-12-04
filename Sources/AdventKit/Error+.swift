//
//  Error+.swift
//
//  Created by Matthew Judy on 7/25/19.
//  Copyright © 2019 NibFile.com. All rights reserved.
//

package import protocol Foundation.LocalizedError


/// Utility for improved expressiveness when intentionally using an exception
/// to break the iteration loop of a higher-order function, e.g., when
/// implementing ``AsyncIteratorProtocol.next()``.
package struct StopIterating: Error, Sendable { package init() {} }


/// A highly-expressive, general purpose error type that can be used to
/// represent most things that go wrong in a data-driven application
///
/// - Parameters:
///     - whilst:
///         The general category of fuckery in which the app was engaged
///         when it ate shit
///     - grimDetails:
///         A description of the specific clusterfuck that has caused the
///         app to eat shit, or an object you want to tattle on about it.
///
/// - Example:
///     ```
///     throw AteShit(whilst: .parsing,)
///     throw AteShit(
///         whilst: .initializing,
///         "We done f-ed up."
///     )
///     ```
///
/// - Remark:
///     I'm making a note here: your code ate shit.
package struct AteShit: LocalizedError, Sendable
{
    package enum Fuckery : String, Sendable
    {
        // Loading
        case initializing
        case downloading
        case reading

        // Processing
        case decoding
        case parsing
        case converting
        case encoding

        // Storing
        case writing
        case uploading
    }


    package let whilst      : Fuckery
    package let cause       : (any Error)?
    package let grimDetails : String?



    package init(whilst: Fuckery, becauseOf cause: (any Error)? = nil, _ grimDetails: String? = nil)
    {
        self.whilst      = whilst
        self.cause       = cause
        self.grimDetails = grimDetails
    }


    package var errorDescription: String?
    {
        return [
            "[ERROR] Your code ate shit whilst \(self.whilst).",
            self.grimDetails.map { "“\($0)”." },
            self.cause.map { "Caused by \(type(of: $0)): [ \($0) ]." },
        ]
            .compactMap { $0 }
            .joined(separator: "  ")
    }
}


