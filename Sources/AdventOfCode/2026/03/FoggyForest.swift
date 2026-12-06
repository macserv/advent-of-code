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


/// Day 3 : Foggy Forest
///
/// # Part One
///
/// The train comes to a stop in a large, misty forest.  The Elves are here for
/// *petrichor*, and they need the highest quality petrichor possible.  The
/// best petrichor comes from natural forests, but the Elves are having trouble
/// remembering whether this part of the forest is [natural](https://en.wikipedia.org/wiki/Old-growth_forest) or
/// [artificial](https://en.wikipedia.org/wiki/Tree_plantation).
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
/// occur exactly at the four corners of a grid-aligned[square](https://en.wikipedia.org/wiki/Square).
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
/// This map contains`*5*`squares (four small and one large):
///
/// ```
/// #.#.#
/// .....
/// #.#.#
/// .....
/// #.#.#
/// ```
///
/// This map contains`*30*`squares:
///
/// ```
/// #####
/// #####
/// #####
/// #####
/// #####
/// ```
///
/// Analyze your map of all the trees in the area.*How many squares does the map contain?*
///
@main
struct FoggyForest: AsyncParsableCommand
{
//    /// Adds a positional argument to the command.  When `@Argument` is
//    /// applied to an enum type, its value must match one of the cases.
//    /// This can be used to create a "sub-command" for selecting "Part One"
//    /// or "Part Two" logic, with the cases named for each part's objective.
//    enum <#Mode#>: String, ExpressibleByArgument, CaseIterable
//    {
//        case <#partOneObjective#>
//        case <#partTwoObjective#>
//    }
//    @Argument(help: "<#Operating mode in which the command should be run.#>")
//    var <#modeArgument#>: <#Mode#>

//    /// Adds a flag to the command.  For most exercises, this would be named
//    /// for the behavioral difference in "Part Two," and its value will be
//    /// used to switch the logic flow to handle that behavior. Note: the name
//    /// will be converted to kebab-case (e.g., `--part-two-logic-flag``).
//    @Flag(help: "<#Do the thing differently for Part Two.#>")
//    var <#partTwoLogicFlag#>: Bool = false

//    /// Adds an option to the command, which is a flag paired with a trailing
//    /// argument.  This is useful when the difference between "Part One" and
//    /// "Part Two" can be represented with a single scalar value.  Note: the
//    /// name will be converted to kebab-case (e.g., `--modifier-option``).
//    @Option(help: "<#A value which modifes the command's behavior for Part Two#>")
//    var <#modifierOption#>: Int = 1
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

        // Evaluate each cell containing a tree as a potential "top-left" of a tree-square.
        let squareCount: Int = forest.cells.filter(\.value).reduce(into: 0)
        {
            result, topLeft in

            // Check all trees downward from the top-left to find a potential bottom-left.
            topLeft.cells(toward: .down).filter(\.value).forEach
            {
                bottomLeft in

                // We've found a "bottom-left" tree.  Its distance from the top-left is our square size.
                let squareSize = (bottomLeft.row - topLeft.row)

                // Check the cells a "squareSize" to the right of the topLeft and bottomLeft.
                // If both have a tree, we have a square!
                if [topLeft, bottomLeft].allSatisfy({ $0.offsetBy(columns: squareSize)?.value ?? false }) { result += 1 }
            }
        }

        print(squareCount)
    }
}

