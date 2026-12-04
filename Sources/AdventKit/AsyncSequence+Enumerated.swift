//
//  AsyncSequence+Enumerated.swift
//  AdventKit
//
//  Created by Matthew Judy on 12/21/23.
//
//  TODO: Use the implementation found in swift-async-algorithms when this PR is merged:
//  https://github.com/apple/swift-async-algorithms/pull/261
//


/// An enumeration of the elements of an AsyncSequence.
///
/// `AsyncEnumeratedSequence` generates a sequence of pairs (*n*, *x*), where *n*s are
/// consecutive `Int` values starting at zero, and *x*s are the elements from a
/// base AsyncSequence.
///
/// To create an instance of `AsyncEnumeratedSequence`, call `enumerated()` on an
/// AsyncSequence.
package struct AsyncEnumeratedSequence<Base: AsyncSequence>
{
    let base: Base

    init(_ base: Base)
    {
        self.base = base
    }
}


extension AsyncEnumeratedSequence: AsyncSequence
{
    package typealias Element = (offset: Int, element: Base.Element)
    package typealias Failure = Base.Failure

    package struct AsyncIterator: AsyncIteratorProtocol
    {
        var baseIterator : Base.AsyncIterator
        var nextOffset   : Int = 0

        init(baseIterator: Base.AsyncIterator)
        {
            self.baseIterator = baseIterator
        }

        /// Forwards the caller's isolation to the base iterator, so iteration
        /// stays on the caller's actor, and propagates the base's typed error.
        package mutating func next(isolation actor: isolated (any Actor)? = #isolation) async throws(Failure) -> Element?
        {
            guard let element = try await self.baseIterator.next(isolation: actor) else { return nil }
            defer { self.nextOffset += 1 }
            return (self.nextOffset, element)
        }
    }

    package consuming func makeAsyncIterator() -> AsyncIterator
    {
        return .init(baseIterator: self.base.makeAsyncIterator())
    }
}


extension AsyncEnumeratedSequence: Sendable where Base: Sendable {}


extension AsyncSequence
{
    /// Returns an AsyncSequence of `(offset, element)` pairs, where `offset`
    /// counts up from zero.
    package func enumerated() -> AsyncEnumeratedSequence<Self> { return AsyncEnumeratedSequence(self) }
}
