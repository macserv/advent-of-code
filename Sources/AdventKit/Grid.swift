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


// MARK: - Positions and Directions

/// A row-and-column location within a ``Grid``.
///
/// Positions are ordered row-major (top to bottom, then left to right), the
/// same order in which ``Grid`` iterates its cells.  A position may lie
/// outside a particular grid; use ``Grid/isValid(_:)`` or
/// ``Grid/subscript(safe:)`` to check.
///
/// ```swift
/// let corner = GridPosition(row: 2, column: 3)
/// let right  = corner.offsetBy(columns: 1)        // (2, 4)
/// let below  = corner.offsetBy(rows: 1)           // (3, 3)
/// ```
@frozen
public struct GridPosition: Hashable, Comparable, Sendable, CustomStringConvertible
{
    /// The zero-based row index.
    public var row: Int

    /// The zero-based column index.
    public var column: Int

    @inlinable
    public init(row: Int, column: Int)
    {
        self.row    = row
        self.column = column
    }

    /// Returns the position the given number of rows and columns away.
    /// Positive values move down and to the right.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public func offsetBy(rows: Int = 0, columns: Int = 0) -> GridPosition { GridPosition(row: (self.row + rows), column: (self.column + columns)) }

    @inlinable
    public static func < (lhs: GridPosition, rhs: GridPosition) -> Bool { (lhs.row, lhs.column) < (rhs.row, rhs.column) }

    public var description: String { "(\(self.row), \(self.column))" }
}


/// One step in a straight line across a ``Grid``: one of the four orthogonal
/// or four diagonal directions.
@frozen
public struct GridDirection: Hashable, Sendable
{
    /// Rows moved per step; positive is down.
    public let rowStep: Int

    /// Columns moved per step; positive is right.
    public let columnStep: Int

    @inlinable
    public init(rowStep: Int, columnStep: Int)
    {
        self.rowStep    = rowStep
        self.columnStep = columnStep
    }

    public static let up        = GridDirection(rowStep: -1, columnStep:  0)
    public static let down      = GridDirection(rowStep:  1, columnStep:  0)
    public static let left      = GridDirection(rowStep:  0, columnStep: -1)
    public static let right     = GridDirection(rowStep:  0, columnStep:  1)
    public static let upLeft    = GridDirection(rowStep: -1, columnStep: -1)
    public static let upRight   = GridDirection(rowStep: -1, columnStep:  1)
    public static let downLeft  = GridDirection(rowStep:  1, columnStep: -1)
    public static let downRight = GridDirection(rowStep:  1, columnStep:  1)
}


extension Grid
{
    /// A row-and-column location within the grid; also the grid's `Index`.
    public typealias Position = GridPosition

    /// Returns a Boolean value indicating whether `position` falls within
    /// the grid's bounds.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public func isValid(_ position: Position) -> Bool { self.isValid(row: position.row, column: position.column) }

    /// Safely accesses the element at `position`, returning `nil` if it is
    /// out of bounds.  Assigning a non-nil value updates the cell if
    /// `position` is valid, and safely does nothing otherwise.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public subscript(safe position: Position) -> Element?
    {
        get { self[safe: position.row, position.column] }
        set { self[safe: position.row, position.column] = newValue }
    }

    /// Returns the positions in a straight line from `start` in the given
    /// direction, stopping at the edge of the grid.  The sequence does not
    /// include `start` itself.
    ///
    /// ```swift
    /// // Every cell below `position` in its column, top to bottom.
    /// for below in grid.positions(from: position, toward: .down) { ... }
    /// ```
    ///
    /// - Complexity: *O*(1) to create; each step is *O*(1).  The sequence is
    ///   lazy, and chained operations like `filter` and `map` stay lazy, so
    ///   nothing is allocated unless you collect the results.
    @inlinable
    public func positions(from start: Position, toward direction: GridDirection) -> some Sequence<Position> & LazySequenceProtocol
    {
        // `.lazy` goes after `dropFirst()`, because `dropFirst()` returns a
        // plain (eager) `DropFirstSequence`, even when called on a lazy one.
        sequence(first: start) { $0.offsetBy(rows: direction.rowStep, columns: direction.columnStep) }
            .dropFirst()
            .lazy
            .prefix { self.isValid($0) }
    }
}


// MARK: - Collection Conformance

/// `Grid` is a collection of its values, in row-major order, indexed by
/// ``GridPosition``.  This makes the grid itself iterable, and gives it the
/// standard collection algorithms:
///
/// ```swift
/// for value in grid { ... }                       // every cell's value
/// for position in grid.indices { ... }            // every cell's position
/// grid[position]                                  // the value at a position
/// grid.count(where: { $0 == "#" })                // standard algorithms
/// ```
///
/// To iterate values together with their positions, and look around from
/// each one, use ``cells``.
extension Grid: RandomAccessCollection, MutableCollection
{
    public typealias Index = Position

    @inlinable
    public var startIndex: Position { Position(row: 0, column: 0) }

    /// One row past the last row; equal to ``startIndex`` when the grid
    /// has no cells.
    @inlinable
    public var endIndex: Position { self.storage.isEmpty ? self.startIndex : Position(row: self.rowCount, column: 0) }

    /// Accesses the element at `position`.
    ///
    /// - Precondition: `position` must be within the grid's bounds.
    ///
    /// - Complexity: *O*(1).
    @inlinable
    public subscript(position: Position) -> Element
    {
        get { self[position.row, position.column] }
        set { self[position.row, position.column] = newValue }
    }

    @inlinable
    public func index(after position: Position) -> Position
    {
        ((position.column + 1) < self.columnCount)
            ? Position(row: position.row, column: (position.column + 1))
            : Position(row: (position.row + 1), column: 0)
    }

    @inlinable
    public func index(before position: Position) -> Position
    {
        (position.column > 0)
            ? Position(row: position.row, column: (position.column - 1))
            : Position(row: (position.row - 1), column: (self.columnCount - 1))
    }

    // `index(_:offsetBy:)` and `distance(from:to:)` convert to and from flat
    // row-major offsets, so jumping and measuring are O(1), as
    // `RandomAccessCollection` requires.
    @inlinable
    public func index(_ position: Position, offsetBy distance: Int) -> Position
    {
        guard self.columnCount > 0 else { return position }
        let offset = (position.row * self.columnCount) + position.column + distance
        return Position(row: (offset / self.columnCount), column: (offset % self.columnCount))
    }

    @inlinable
    public func distance(from start: Position, to end: Position) -> Int
    {
        ((end.row - start.row) * self.columnCount) + (end.column - start.column)
    }
}


// MARK: - Cells, Rows, and Columns

extension Grid
{
    /// One cell of a ``Grid``: its value, its position, and a way to look
    /// at other cells relative to it.
    ///
    /// A cell is a read-only snapshot.  It holds a copy of the grid (which
    /// shares storage with the original, so making one is cheap), so it
    /// does not see changes made to the grid after it was created.
    ///
    /// ```swift
    /// for cell in grid.cells where cell.value == "#"
    /// {
    ///     let right = cell.offsetBy(columns: 1)       // the cell to the right, or nil at the edge
    ///     let below = cell.cells(toward: .down)       // every cell below, top to bottom
    /// }
    /// ```
    public struct Cell
    {
        @usableFromInline
        internal let grid: Grid

        /// The cell's location in the grid.
        public let position: Position

        @inlinable
        internal init(grid: Grid, position: Position)
        {
            self.grid     = grid
            self.position = position
        }

        /// The value stored in the cell.
        @inlinable
        public var value: Element { self.grid[self.position] }

        /// The cell's zero-based row index.
        @inlinable
        public var row: Int { self.position.row }

        /// The cell's zero-based column index.
        @inlinable
        public var column: Int { self.position.column }

        /// Returns the cell the given number of rows and columns away, or
        /// `nil` if that falls outside the grid.  Positive values move down
        /// and to the right.
        ///
        /// - Complexity: *O*(1).
        @inlinable
        public func offsetBy(rows: Int = 0, columns: Int = 0) -> Cell?
        {
            let target = self.position.offsetBy(rows: rows, columns: columns)
            return self.grid.isValid(target) ? Cell(grid: self.grid, position: target) : nil
        }

        /// Returns the cells in a straight line from this one in the given
        /// direction, stopping at the edge of the grid.  The sequence does
        /// not include this cell.
        ///
        /// - Complexity: *O*(1) to create; each step is *O*(1).  The
        ///   sequence is lazy, and chained operations like `filter` and
        ///   `map` stay lazy, so nothing is allocated unless you collect the
        ///   results.
        @inlinable
        public func cells(toward direction: GridDirection) -> some Sequence<Cell> & LazySequenceProtocol
        {
            self.grid.positions(from: self.position, toward: direction).map { [grid] in Cell(grid: grid, position: $0) }
        }
    }


    /// Every cell in the grid, in row-major order, as ``Cell`` values that
    /// carry their position along with their value.
    ///
    /// ```swift
    /// let treeCount = forest.cells.reduce(into: 0) { if $1.value { $0 += 1 } }
    /// ```
    ///
    /// - Complexity: *O*(1) to create; each cell is made on demand in
    ///   *O*(1).  The collection is lazy, and chained operations like
    ///   `filter` and `map` stay lazy.
    @inlinable
    public var cells: some RandomAccessCollection<Cell> & LazyCollectionProtocol { self.indices.lazy.map { [self] in Cell(grid: self, position: $0) } }

    /// Every row in the grid, top to bottom.  Each row is an `ArraySlice`
    /// that shares the grid's storage, as with ``row(_:)``.
    ///
    /// - Complexity: *O*(1) to create; each row is *O*(1).  The collection
    ///   is lazy, and chained operations stay lazy.
    @inlinable
    public var rows: some RandomAccessCollection<ArraySlice<Element>> & LazyCollectionProtocol { (0 ..< self.rowCount).lazy.map { [self] in self.row($0) } }

    /// Every column in the grid, left to right.  Each column is a new
    /// array, as with ``column(_:)``.
    ///
    /// - Complexity: *O*(1) to create; each column is *O*(``rowCount``).
    ///   The collection is lazy, and chained operations stay lazy.
    @inlinable
    public var columns: some RandomAccessCollection<[Element]> & LazyCollectionProtocol { (0 ..< self.columnCount).lazy.map { [self] in self.column($0) } }
}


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


