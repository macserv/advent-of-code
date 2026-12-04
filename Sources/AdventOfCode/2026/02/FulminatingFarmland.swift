//
//  <#ChallengeName#>.swift
//  AdventOfCode
//
//  Created by Matthew Judy on <#YYYY-MM-DD#>.
//


import Foundation
import ArgumentParser
import AdventKit


/// Day 2 : Fulminating Farmland
///
/// # Part One
///
/// You ride the train to its first stop: a large farm surrounded by fields.
/// The Elves explain that you're not actually here for anything the farm
/// grows; apparently, this farm also collects *thunder* from passing storms.
/// This explains the surprisingly rumbly crates being loaded onto the train.
///
/// In an attempt to distance yourself from the noise, you take a walk and
/// explore some of the farm.  After a few minutes, you come across some Elves
/// tinkering with an interesting-looking *robot*.
///
/// From a brief conversation, you learn that the robot's job is to follow a
/// long series of colorful *waypoints*, automatically watering, fertilizing,
/// and weeding as it travels.  The Elves are trying to figure out *how far*
/// the robot's current program will take it.
///
/// The waypoints appear in a repeating pattern of six colors: *red* (`r`),
/// *orange* (`o`), *yellow* (`y`), *green* (`g`), *blue* (`b`), and *violet*
/// (`v`).  The robot starts at a *red* waypoint.  So, the first few waypoints
/// look like this:
///
/// ```
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv...
/// ```
///
/// The robot has a *program* (your puzzle input) which tells it which color of
/// waypoint to go to next.  The robot always goes to the very next waypoint of
/// the indicated color.  So, if the robot were at a *red* waypoint, an
/// instruction of `o` would cause it to travel a distance of `1` (to the
/// waypoint directly in front of it), while an instruction of `r` would cause
/// it to travel a distance of `6` before it found the next *red* waypoint.
///
/// For example, using `^` to mark the robot's current position, suppose the
/// robot had a program of`obbvb`:
///
/// ```
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
/// ^ initial robot position
///
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
///  ^ robot travels distance 1 to next orange waypoint
///
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
///     ^ robot travels distance 3 to next blue waypoint
///
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
///           ^ robot travels distance 6 to next blue waypoint
///
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
///            ^ robot travels distance 1 to next violet waypoint
///
/// roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
///                 ^ robot travels distance 5 to next blue waypoint
/// ```
///
/// After these instructions, the robot has traveled a total distance of`*16*`.
///
/// Here are a few more examples:
///
/// -   A robot with program`roygbv`would travel a total distance of`*11*`.
/// -   A robot with program`vbgyor`would travel a total distance of`*30*`.
/// -   A robot with program`vvvvvv`would travel a total distance of`*35*`.
///
/// However, the robot's actual program is much longer.  *Starting at a red
/// waypoint, what distance would the program cause the robot to travel?*
///
@main
struct FulminatingFarmland: AsyncParsableCommand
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

extension FulminatingFarmland
{
    mutating func run() async throws
    {
        let thisFolder       = URL(filePath: #filePath).deletingLastPathComponent()
        let inputNameDefault = thisFolder.appending(path: "Input.txt").path()
        let inputName        = FileManager.default.fileExists(atPath: inputNameDefault) ? "Input.txt" : "Sample.txt"

        let input: URL.AsyncBytes = thisFolder.appending(path: inputName).resourceBytes
        try await input.reduce(into: []) { $0.append($1) }.forEach { print(Character(UnicodeScalar($0))) }
    }
}

