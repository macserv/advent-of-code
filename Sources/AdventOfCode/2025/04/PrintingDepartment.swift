//
//  PrintingDepartment.swift
//  AdventOfCode
//
//  Created by Matthew Judy on 2025-12-12.
//


import Foundation
import ArgumentParser
import AdventKit


/// # Day 4 : Printing Department
///
/// ## Part One
///
/// You ride the escalator down to the printing department.  They're clearly
/// getting ready for Christmas; they have lots of large rolls of paper
/// everywhere, and there's even a massive printer in the corner (to handle the
/// really big print jobs).
///
/// Decorating here will be easy: they can make their own decorations. What you
/// really need is a way to get further into the North Pole base while the
/// elevators are offline.
///
/// "Actually, maybe we can help with that," one of the Elves replies when you
/// ask for help. "We're pretty sure there's a cafeteria on the other side of
/// the back wall. If we could break through the wall, you'd be able to keep
/// moving. It's too bad all of our forklifts are so busy moving those big
/// rolls of paper around."
///
/// If you can optimize the work the forklifts are doing, maybe they would have
/// time to spare to break through the wall.
///
/// The rolls of paper (`@`) are arranged on a large grid; the Elves even
/// have a helpful diagram (your puzzle input) indicating where everything
/// is located.
///
/// For example:
///
/// ```
/// ..@@.@@@@.
/// @@@.@.@.@@
/// @@@@@.@.@@
/// @.@@@@..@.
/// @@.@@@@.@@
/// .@@@@@@@.@
/// .@.@.@.@@@
/// @.@@@.@@@@
/// .@@@@@@@@.
/// @.@.@@@.@.
/// ```
///
/// The forklifts can only access a roll of paper if there are *fewer than four
/// rolls of paper* in the eight adjacent positions. If you can figure out
/// which rolls of paper the forklifts can access, they'll spend less time
/// looking and more time breaking down the wall to the cafeteria.
///
/// In this example, there are `*13*` rolls of paper that can be accessed by a
/// forklift (marked with `x`):
///
/// ```
/// ..xx.xx@x.
/// x@@.@.@.@@
/// @@@@@.x.@@
/// @.@@@@..@.
/// x@.@@@@.@x
/// .@@@@@@@.@
/// .@.@.@.@@@
/// x.@@@.@@@@
/// .@@@@@@@@.
/// x.x.@@@.x.
/// ```
///
/// Consider your complete diagram of the paper roll locations. *How many rolls
/// of paper can be accessed by a forklift?*
///
@main
struct PrintingDepartment: AsyncParsableCommand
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

extension PrintingDepartment
{
    mutating func run() async throws
    {
        // Asynchronously read each line from a local file URL.
        // To reads bytes instead, replace `lines` with `resourceBytes`.
        // To read lines from `stdin`, use `FileHandle.standardInput.bytes.lines`
        // To read bytes from `stdin`, use `FileHandle.standardInput.bytes`
        let input: AsyncLineSequence = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Sample.txt").lines
        try await input.reduce(into: []) { $0.append($1) }.forEach { print($0) }
    }
}

