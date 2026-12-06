//
//  DustyShed.swift
//  AdventOfCode
//
//  Created by Matthew Judy on 2026-12-01.
//


import Foundation
import ArgumentParser
import AdventKit


/// Day 1 : Dusty Shed
///
/// # Part One
///
/// "So, you know how we've been having such bad weather?"  The Elf's hat is
/// almost blown off her head as she leads you further into the outskirts of
/// the North Pole complex.  "The planes haven't been able to fly for a while,
/// which means we're getting quite low on supplies.  If we don't get new parts
/// soon, we won't have time to make all the *presents for Christmas*!"
///
/// She leads you around a corner and toward a building you've never been
/// inside.  "Of course, we haven't always used planes." You almost trip over a
/// long piece of metal as she slowly pushes open a rusty door on the side of
/// the building.  It takes your vision a few moments to adjust to the
/// darkness; at first, all you can make out is dust and cobwebs.
///
/// "That brings us to our backup plan."  You finally manage to resolve the
/// large machine in the middle of the room: it's a giant Christmas train!
/// Elves are hurriedly cleaning, organizing, loading, and otherwise preparing
/// the train for immediate departure.
///
/// The Elf carefully leads you through the chaos.  "There's an old rail
/// network that reaches enough of the important facilities near here to get us
/// what we need, if you're quick."  Clearly, the Elves have already decided
/// that *you* will be going on this mission.
///
/// To save Christmas, the Elves need *you* to *return with the supplies they
/// need by December 12th*.
///
/// There are *only six more types of things* that the Elves need to find and
/// load on the train before it can depart.  All of the crates, tanks, boxes,
/// and bins are labeled with the ID number of the type of thing they contain;
/// the Elves have even found *a list of each container's ID number* (your
/// puzzle input) for you to reference.
///
/// Unfortunately, although there was clearly a careful inventory management
/// system at work here once, those records seem to have been lost, and so
/// nobody remembers what each ID actually means.
///
/// You approach a group of Elves searching for the *contraptions, gizmos, and
/// apparatuses*.  They have had no luck searching through the hundreds of
/// crates, but one of the Elves seems to recall that they used to have *a lot*
/// of apparatuses and gizmos *and* contraptions.
///
/// Maybe there's a faster way to find what they're looking for: identify the
/// *three most common* IDs in the list. For example:
///
/// ```
/// 57
/// 57
/// 55
/// 57
/// 76
/// 78
/// 57
/// 45
/// 43
/// 78
/// 43
/// 76
/// 43
/// 78
/// 57
/// 45
/// 57
/// 76
/// 43
/// 43
/// 76
/// ```
///
/// In this list, the three most common IDs are *`76`*, *`57`*, and *`43`*.
/// Surely, these are the IDs for the gizmos, contraptions, and apparatuses!
/// (Multiplying these IDs together gives *`186276`*.)
///
/// Analyze your list of IDs. *What do you get if you multiply together the
/// three IDs which appear most often?*
///
///
/// # Part Two:
///
/// That worked perfectly!  The Elves quickly locate all the contraptions,
/// apparatuses, and gizmos they need.
///
/// While they're loaded onto the train, you go to help the Elves looking for
/// the remaining three types of things they need: *thingamabobs, thingamajigs,
/// and screws*.  One of the Elves vaguely recalls her grandfather complaining
/// about how he had to walk all the way across the shed[^1] every time he needed a thingamajig, thingamabob, *or*
/// a screw, since there were always so few containers of each.
///
/// This time, you'll need to identify the *three least common* IDs in the
/// list.  In the example list above, the three least common IDs are *`45`*,
/// *`78`*, and *`55`*; these multiply together to produce *`193050`*.
///
/// Analyze your list of IDs again.  *What do you get if you multiply together
/// the three IDs which appear least often?*
///
/// - Remark: [^1] "Uphill!  Both ways!" It's a magic shed.
///
@main
struct DustyShed: AsyncParsableCommand
{
    /// Adds a positional argument to the command.  When `@Argument` is
    /// applied to an enum type, its value must match one of the cases.
    /// This can be used to create a "sub-command" for selecting "Part One"
    /// or "Part Two" logic, with the cases named for each part's objective.
    enum Direction: String, ExpressibleByArgument, CaseIterable
    {
        case descending
        case ascending
    }
    /// Adds an option to the command, which is a flag paired with a trailing
    /// argument.  This is useful when the difference between "Part One" and
    /// "Part Two" can be represented with a single scalar value.  Note: the
    /// name will be converted to kebab-case (e.g., `--modifier-option``).
    @Option(help: "Sort direction for the frequency of container ID occurrence.")
    var sort: Direction
}


typealias ContainerStack = [Int:Int]


extension DustyShed.Direction
{
    /// SortComparator
    func sortFunction(_ lhs: ContainerStack.Element, _ rhs: ContainerStack.Element) -> Bool
    {
        switch self
        {
            case .descending : lhs.value > rhs.value
            case .ascending  : lhs.value < rhs.value
        }
    }
}


// MARK: - Command Execution

extension DustyShed
{
    mutating func run() async throws
    {
        let input: AsyncLineSequence = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Input.txt").lines
        let productOfTargetContainerIDs: Int? = try await input.reduce(into: ContainerStack())
        {
            guard let containerID = Int($1) else { throw AteShit(whilst: .converting, "Unable to convert '\($1)' to Int.") }
            $0[containerID, default: 0] += 1
        }
        .sorted(by: sort.sortFunction)
        .prefix(3)
        .map(\.key)
        .product()

        guard let productOfTargetContainerIDs else { throw AteShit(whilst: .parsing, "No container IDs found in the input.") }
        print(productOfTargetContainerIDs)
    }
}

