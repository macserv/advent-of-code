//
//  Grid.swift
//  AdventOfCode
//
//  Created by Matthew Judy on 12/5/26.
//


/// A fixed-size, two-dimensional grid backed by a one-dimensional array.
///
/// Use `Grid` when you need a rectangular matrix whose dimensions are
/// determined at runtime and remain fixed after initialization.  Elements
/// are stored in row-major order within a single contiguous memory buffer,
/// eliminating jagged rows and reducing heap allocations compared to nested
/// arrays; e.g.: `[[Element]]`.
///
/// ## Usage
///
/// ```swift
/// var grid = Grid(rows: 3, columns: 4, repeating: ".")
/// grid[1, 2] = "X"
///
/// // Safe out-of-bounds lookup
/// let value = grid[safe: 1, 2] // Optional("X")
///
/// // Extract a row slice or column array
/// let row = grid.row(1)        // ArraySlice([".", ".", "X", "."])
/// let col = grid.column(2)     // [".", "X", "."]
/// ```
///
/// - Complexity:
///   - **Cell Access:** *O*(1) for reading or mutating via
///     ``subscript(_:_:)``.
///   - **Row Slicing:** *O*(1) via ``row(_:)``, returning a
///     zero-copy `ArraySlice`.
///   - **Column Extraction:** *O*(``rows``) via ``column(_:)``, allocating a
///     new array.
///
/// > Important: Out-of-bounds access via ``subscript(_:_:)`` triggers a
/// > runtime precondition failure.
///
/// > Tip: Use ``subscript(safe:column:)`` when coordinates come from external
/// > input or are not guaranteed to be within bounds.
@frozen
public struct Grid<Element>
{
    /// The number of rows in the grid.
    public let rowCount: Int

    /// The number of columns in the grid.
    public let columnCount: Int

    @usableFromInline
    internal var storage: [Element]

    /// Creates a new grid with the specified dimensions, filled with a
    /// repeated default value.
    ///
    /// - Parameters:
    ///   - rows: The number of rows in the grid. Must be greater than or
    ///     equal to `0`.
    ///   - columns: The number of columns in the grid. Must be greater than or
    ///     equal to `0`.
    ///   - defaultValue: The value used to populate every cell in the grid.
    ///
    /// - Precondition: Both `rows` and `columns` must be non-negative.
    ///
    /// - Complexity: *O*(`rows * columns`)
    public init(rowCount: Int, columnCount: Int, repeating defaultValue: Element)
    {
        precondition((rowCount >= 0) && (columnCount >= 0), "Grid dimensions must be non-negative")
        self.rowCount = rowCount
        self.columnCount = columnCount
        self.storage = Array(repeating: defaultValue, count: rowCount * columnCount)
    }

    /// Creates a grid by streaming lines of text, converting each character
    /// into an element.  The first line sets the column count; every later
    /// line must match it.
    ///
    /// - Parameters:
    ///   - lines: An asynchronous sequence of lines, e.g., `URL.lines`.
    ///   - transform: Converts one character of a line into an element.
    ///
    /// - Throws: An error if a line's length differs from the first line's,
    ///     or any error thrown by `lines` or `transform`.
    ///
    /// - Complexity: *O*(`rows * columns`), amortized.
    public init<Lines: AsyncSequence>(lines: Lines, transform: (Character) throws -> Element) async throws
    where Lines.Element == String
    {
        // This is a `for/await` loop rather than `lines.reduce(into:)` on
        // purpose.  As of the macOS 27.2 SDK, the standard library's
        // `AsyncSequence.reduce` is `@concurrent`, while this initializer
        // runs in its caller's isolation (`NonisolatedNonsendingByDefault`).
        // Calling `reduce` would send the non-`Sendable` `lines` and
        // `transform` across that boundary, which is a compile error.  The
        // simplest fix is marking this initializer `@concurrent`, but that
        // forces every call off the caller's executor and makes callers
        // give up both arguments.  The loop iterates in place and avoids
        // all of that.
        var storage: [Element] = []
        var columnCount: Int?
        var rowCount = 0

        for try await line in lines
        {
            let row   = try line.map(transform)
            let width = columnCount ?? row.count
            guard row.count == width else { throw AteShit(whilst: .parsing, "Row \(rowCount) has \(row.count) columns; expected \(width)") }

            storage.append(contentsOf: row)
            columnCount = width
            rowCount += 1
        }

        self.rowCount    = rowCount
        self.columnCount = columnCount ?? 0
        self.storage     = storage
    }


    /// Returns a Boolean value indicating whether the given row and column
    /// fall within the grid's bounds.
    ///
    /// - Parameters:
    ///   - row: The row index to validate.
    ///   - column: The column index to validate.
    ///
    /// - Returns: `true` if `0 <= row < rows` and `0 <= column < columns`;
    ///     otherwise, `false`.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public func isValid(row: Int, column: Int) -> Bool { (row >= 0) && (row < rowCount) && (column >= 0) && (column < columnCount) }

    /// Accesses the element at the specified row and column.
    ///
    /// - Parameters:
    ///   - row: The zero-based row index.
    ///   - column: The zero-based column index.
    ///
    /// - Precondition: `row` and `column` must be valid coordinates within
    ///     the grid's bounds.
    ///
    /// - Complexity: *O*(1)
    @inlinable
    public subscript(row: Int, column: Int) -> Element
    {
        get
        {
            precondition(isValid(row: row, column: column), "Index (\(row), \(column)) out of bounds")
            return storage[row * columnCount + column]
        }
        set
        {
            precondition(isValid(row: row, column: column), "Index (\(row), \(column)) out of bounds")
            storage[row * columnCount + column] = newValue
        }
    }

    /// Safely accesses the element at the specified row and column, returning
    /// `nil` if out of bounds.
    ///
    /// Assigning a non-nil value updates the cell if the coordinates are
    /// valid, and safely does nothing if out of bounds.
    ///
    /// - Parameters:
    ///   - row: The zero-based row index.
    ///   - column: The zero-based column index.
    ///
    /// - Returns: The element at `(row, column)`, or `nil` if the coordinates
    ///     are out of bounds.
    ///
    /// - Complexity: *O*(1)
    @inlinable
    public subscript(safe row: Int, column: Int) -> Element?
    {
        get
        {
            guard isValid(row: row, column: column) else { return nil }
            return storage[(row * columnCount) + column]
        }
        set
        {
            guard let newValue, isValid(row: row, column: column) else { return }
            storage[(row * columnCount) + column] = newValue
        }
    }

    /// Returns a contiguous slice containing all elements in the
    /// specified row.
    ///
    /// - Parameter row: The zero-based row index.
    ///
    /// - Returns: An `ArraySlice` sharing memory with the grid's
    ///     underlying storage.
    ///
    /// - Precondition: `row` must be in the range `0..<rows`.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public func row(_ row: Int) -> ArraySlice<Element>
    {
        precondition((row >= 0) && (row < rowCount), "Row \(row) out of bounds")
        let start = row * columnCount
        return storage[start ..< (start + columnCount)]
    }

    /// Returns a new array containing all elements in the specified column
    /// from top to bottom.
    ///
    /// - Parameter column: The zero-based column index.
    /// 
    /// - Returns: An array of elements in the specified column.
    ///
    /// - Precondition: `column` must be in the range `0..<columns`.
    ///
    /// - Complexity: *O*(``rows``).
    @inlinable
    public func column(_ column: Int) -> [Element]
    {
        precondition((column >= 0) && (column < columnCount), "Column \(column) out of bounds")
        return (0 ..< rowCount).map { storage[$0 * columnCount + column] }
    }
}


extension Grid: Equatable where Element: Equatable {}
extension Grid: Hashable  where Element: Hashable  {}
extension Grid: Codable   where Element: Codable   {}
extension Grid: Sendable  where Element: Sendable  {}


@usableFromInline
internal enum GridNeighborOffsets
{
    @usableFromInline
    internal static let all: [(Int, Int)] = [
        (-1, -1), (-1, 0), (-1, 1),
        ( 0, -1),          ( 0, 1),
        ( 1, -1), ( 1, 0), ( 1, 1),
    ]

    @usableFromInline
    internal static let orthogonal: [(Int, Int)] = [
        /*     */ (-1, 0), /*    */
        ( 0, -1),          ( 0, 1),
        /*     */ ( 1, 0), /*    */
    ]
}


extension Grid  // Fetch neighboring coordinte values.
{
    /// Returns the valid in-bounds coordinates of cells adjacent to the
    /// given position.
    ///
    /// - Parameters:
    ///   - row: The zero-based row index of the center cell.
    ///   - column: The zero-based column index of the center cell.
    ///   - orthogonal: Pass `true` to return only the "orthogonal" neighbors
    ///     (i.e., north, south, east, west), or `false` to include diagonal
    ///     neighbors as well.  Defaults to `false`.
    ///
    /// - Returns: An array of `(row, column)` tuples for all valid neighboring cells.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public func neighbors( ofRow row: Int, column: Int, includeDiagonals: Bool = false ) -> [(row: Int, column: Int)]
    {
        let offsets = includeDiagonals ? GridNeighborOffsets.all : GridNeighborOffsets.orthogonal

        return offsets.compactMap
        {
            let nextRow = (row    + $0)
            let nextCol = (column + $1)

            return ( isValid(row: nextRow, column: nextCol) ? (nextRow, nextCol) : nil )
        }
    }
}


