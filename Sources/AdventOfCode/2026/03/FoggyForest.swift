//
//  FoggyForest.swift
//  AdventOfCode
//
//  Created by Matthew Judy on <#YYYY-MM-DD#>.
//


import Foundation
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
    /// Asynchronously read each line from `Input.txt` in the same folder as
    /// this file.  If `Input.txt` is not found, read `Sample.txt` instead.
    /// Print each line as it is streamed.
    mutating func run() async throws
    {
        let thisFolder       = URL(filePath: #filePath).deletingLastPathComponent()
        let inputNameDefault = thisFolder.appending(path: "Input.txt").path()
        let inputName        = FileManager.default.fileExists(atPath: inputNameDefault) ? "Input.txt" : "Sample.txt"

        // * To read bytes instead, replace `lines` with `resourceBytes`.
        // * To read bytes from `stdin`, use `FileHandle.standardInput.bytes`
        // * To read lines from `stdin`, use `FileHandle.standardInput.bytes.lines`
        let input: AsyncLineSequence = thisFolder.appending(path: inputName).lines
        try await input.reduce(into: []) { $0.append($1) }.forEach { print($0) }
    }
}

