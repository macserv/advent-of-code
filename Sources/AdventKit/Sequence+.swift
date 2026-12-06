//
//  Sequence+.swift
//  AdventKit
//
//  Created by Matthew Judy on 2022-12-01.
//


extension Sequence where Element: AdditiveArithmetic
{
    /// Returns the sum of the sequence's elements, or `nil` if it's empty.
    /// (A single-element sequence returns that element.)
    package func sum() -> Element? { self.reduceFromFirstElement(+) }
}


extension Sequence where Element: Numeric
{
    /// Returns the product of the sequence's elements, or `nil` if it's
    /// empty.  (A single-element sequence returns that element.)
    package func product() -> Element? { self.reduceFromFirstElement(*) }
}


extension Sequence
{
    /// Combines the sequence's elements using the specified `combinedBy`
    /// function, starting from the first element instead of an identity
    /// value like `0` or `1`.
    ///
    /// - Returns: The combined value, or `nil` if the sequence is empty.
    fileprivate func reduceFromFirstElement(_ combinedBy: (Element, Element) -> Element) -> Element?
    {
        var iterator = self.makeIterator()
        guard let firstElement = iterator.next() else { return nil }
        return IteratorSequence(iterator).reduce(firstElement, combinedBy)
    }
}


extension Sequence where Element: Hashable
{
    /// Returns `true` if all elements in the sequence are unique.
    ///
    /// Creates a ``Set`` and inserts each element of the original ``Sequence``
    /// until a non-unique element is encountered.
    ///
    /// - Returns: `true` if all elements are distinct; `false` otherwise.
    package var isDistinct: Bool
    {
        var set = Set<Element>()

        return !(self.contains { !(set.insert($0).inserted) })
    }
}
