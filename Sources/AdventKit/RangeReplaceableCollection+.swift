//
//  RangeReplaceableCollection+.swift
//  AdventKit
//
//  Created by Matthew Judy on 12/26/22.
//


extension RangeReplaceableCollection
{
    package var rotatedLeft: SubSequence { self.rotatedLeft(by: 1) }

    package var rotatedRight: SubSequence { self.rotatedRight(by: 1) }


    package func rotatedLeft(by distance: Int) -> SubSequence
    {
        // Handle subarrays, which don't necessarily start at 0.
        let spliceIndex = self.index(self.startIndex, offsetBy: distance, limitedBy: self.endIndex) ?? self.endIndex

        // Create two new slices using the splice index, and join them.
        return (self[spliceIndex...] + self[..<spliceIndex])
    }


    package func rotatedRight(by distance: Int) -> SubSequence
    {
        // As above, so below.
        let spliceIndex = self.index(self.endIndex, offsetBy: (-(distance)), limitedBy: self.startIndex) ?? self.startIndex
        return (self[spliceIndex...] + self[..<spliceIndex])
    }
}

