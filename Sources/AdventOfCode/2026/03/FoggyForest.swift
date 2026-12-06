//
//  FoggyForest.swift
//  AdventOfCode
//
//  Created by Matthew Judy on 2026-12-05.
//


import Foundation
import Algorithms
import ArgumentParser
import AdventKit


/// # Day 3 : Foggy Forest
///
/// ## Part One
///
/// The train comes to a stop in a large, misty forest.  The Elves are here for
/// *petrichor*, and they need the highest quality petrichor possible.  The
/// best petrichor comes from natural forests, but the Elves are having trouble
/// remembering whether this part of the forest is [natural](https://en.wikipedia.org/wiki/Old-growth_forest)
/// or [artificial](https://en.wikipedia.org/wiki/Tree_plantation).
///
/// The local [afforestation](https://en.wikipedia.org/wiki/Afforestation)
/// protocols call for trees in artificial forests to be somewhat evenly
/// spaced, causing them to sometimes appear in predictable arrangements.  Even
/// if the forest has been left unattended for a while, these predictable
/// arrangements can sometimes still be detected.
///
/// That's where you come in.  The Elves hand you a map of all of the trees in
/// the area (your puzzle input).
///
/// The map is a grid where each position either contains a tree (`#`) or just
/// ground (`.`).  Your job is to count the number of times that four trees
/// occur exactly at the four corners of a grid-aligned [square](https://en.wikipedia.org/wiki/Square).
///
/// For example, each of these small maps contains one square:
///
/// ```
/// #...#
/// .....
/// .....
/// .....
/// #...#
/// ```
///
/// ```
/// .#..#
/// .....
/// .....
/// .#..#
/// .....
/// ```
///
/// ```
/// .....
/// .....
/// .##..
/// .##..
/// .....
/// ```
///
/// ```
/// #.###
/// .##.#
/// ##.##
/// .#.#.
/// .##.#
/// ```
///
/// These maps each contain two squares:
///
/// ```
/// #..#
/// .##.
/// .##.
/// #..#
/// ```
///
/// ```
/// #...#
/// .....
/// ..#.#
/// .....
/// #.#.#
/// ```
///
/// ```
/// #...#..
/// .......
/// ..#...#
/// .......
/// #...#..
/// .......
/// ..#...#
/// ```
///
/// ```
/// .##..
/// .##.#
/// .....
/// #.##.
/// ..##.
/// ```
///
/// This map contains *`5`* squares (four small and one large):
///
/// ```
/// #.#.#
/// .....
/// #.#.#
/// .....
/// #.#.#
/// ```
///
/// This map contains *`30`* squares:
///
/// ```
/// #####
/// #####
/// #####
/// #####
/// #####
/// ```
///
/// Analyze your map of all the trees in the area.  *How many squares does the
/// map contain?*
///
/// ## Part Two
///
/// As you're finishing your analysis, one of the Elves points out that the
/// local afforestation protocols don't actually require that the trees be
/// planted in a grid-aligned way.  The resulting squares might be *rotated*!
///
/// Your job is once again to count squares, but now, you'll need to include
/// squares at any rotation.  For example, these maps each contain one square:
///
/// ```
/// #...#
/// .....
/// .....
/// .....
/// #...#
/// ```
///
/// ```
/// .#...
/// ....#
/// .....
/// #....
/// ...#.
/// ```
///
/// ```
/// ..#..
/// .....
/// #...#
/// .....
/// ..#..
/// ```
///
/// ```
/// ....#..
/// .......
/// #......
/// .......
/// ......#
/// .......
/// ..#....
/// ```
///
/// These maps each contain *`6`* squares (four small squares, a medium[^1]
/// square, and a large square):
///
/// ```
/// #..#..#
/// .......
/// .......
/// #..#..#
/// .......
/// .......
/// #..#..#
/// ```
///
/// ```
/// ..#....
/// ....#..
/// .#....#
/// ...#...
/// #....#.
/// ..#....
/// ....#..
/// ```
///
/// This map contains *`5`* squares:
///
/// ```
/// #.###
/// .##.#
/// ##.##
/// .#.#.
/// .##.#
/// ```
///
/// This map contains *`196`* squares:
///
/// ```
/// #######
/// #######
/// #######
/// #######
/// #######
/// #######
/// #######
/// ```
///
/// Analyze your map again.  Allowing for rotated squares, *how many squares
/// does the map contain?*
///
/// - Remark: [^1] What do you call a psychic Dwarf who has escaped from prison?  A small medium at large!
///
@main
struct FoggyForest: AsyncParsableCommand
{
    /// The orientations of square that count toward the total.
    enum Alignment: String, ExpressibleByArgument, CaseIterable
    {
        /// Only squares whose sides line up with the grid (Part One).
        case fixed

        /// Squares at any rotation (Part Two).
        case free
    }

    @Option(help: "Count only grid-aligned squares, or squares at any rotation.")
    var squareAlignment: Alignment = .fixed
}


// MARK: - Command Execution

extension FoggyForest
{
    mutating func run() async throws
    {
        let thisFolder       = URL(filePath: #filePath).deletingLastPathComponent()
        let inputNameDefault = thisFolder.appending(path: "Input.txt").path()
        let inputName        = FileManager.default.fileExists(atPath: inputNameDefault) ? "Input.txt" : "Sample.txt"

        let input: AsyncLineSequence = thisFolder.appending(path: inputName).lines
        let forest: Grid<Bool> = try await Grid(lines: input) { $0 == "#" }

        // Collected once, because the free-alignment count walks this list again for every tree.
        let trees: [Grid<Bool>.Cell] = Array(forest.cells.filter(\.value))

        let countSquares: (inout Int, Grid<Bool>.Cell) -> Void = switch self.squareAlignment
        {
            case .fixed : Self.countFixedSquares
            case .free  : Self.countFreeSquares(among: trees)
        }

        print(trees.reduce(into: 0, countSquares))
    }
}


// MARK: - Square Counting

extension FoggyForest
{
    /// Adds the number of grid-aligned squares whose top-left corner is
    /// `topLeft` to `result`.  Passed to `reduce(into:)` over all trees.
    static func countFixedSquares(_ result: inout Int, topLeft: Grid<Bool>.Cell)
    {
        // Check all trees downward from the top-left to find a potential bottom-left.
        topLeft.cells(toward: .down).filter(\.value).forEach
        {
            bottomLeft in

            // We've found a "bottom-left" tree.  Its distance from the top-left is our square size.
            let squareSize = (bottomLeft.row - topLeft.row)

            // Check the cells a "squareSize" to the right of the topLeft and bottomLeft.
            // If both contain a tree, we have a square!
            if [topLeft, bottomLeft].allSatisfy({
                $0.offsetBy(columns: squareSize)?.value ?? false
            }) { result += 1 }
        }
    }


    /// Returns a `reduce(into:)` function that adds the number of squares, at
    /// any rotation, having one corner at the given tree.
    ///
    /// Any square is fixed by one of its sides.  The returned function pairs
    /// the given tree (the side's start) with every other tree in `trees`
    /// (the side's end), and checks the two corners that sit one 90°-turned
    /// step away from each end of that side.  Only sides that point right
    /// (and level or down) are tried, because exactly one of a square's four
    /// sides points that way.  That way, each square is counted once.
    static func countFreeSquares(among trees: [Grid<Bool>.Cell]) -> (inout Int, Grid<Bool>.Cell) -> Void
    {
        // The closure is this function's only expression, so it's returned implicitly.  (An
        // explicit `return` followed by an Allman-style brace on the next line draws a warning.)
        {
            result, sideStart in

            trees.forEach
            {
                sideEnd in

                // The step along the side, kept only if it points rightward
                // (and level or downward).
                let sideRowStep    = (sideEnd.row    - sideStart.row)
                let sideColumnStep = (sideEnd.column - sideStart.column)
                guard (sideColumnStep >= 1), (sideRowStep >= 0) else { return }

                // Turning that step 90° leads from each end of the side to one
                // of the other two corners.
                let turnedRowStep    = (-sideColumnStep)
                let turnedColumnStep = sideRowStep

                // If both have a tree, we have a square!
                if [sideStart, sideEnd].allSatisfy({
                    $0.offsetBy(rows: turnedRowStep, columns: turnedColumnStep)?.value ?? false
                }) { result += 1 }
            }
        }
    }
}

