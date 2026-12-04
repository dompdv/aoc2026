defmodule AdventOfCode.Day04 do
  def part1(args) do
    args |> String.split("\n", trim: true) |> Enum.sum_by(&find_shortest_instruction/1)
  end

  def part2(args) do
    args |> String.replace("\n", "") |> find_shortest_instruction()
  end

  def find_shortest_instruction(line) do
    line = String.to_charlist(line)

    # Split  the line into chunks of growing size (1,2,...) till we find a group that works
    Enum.reduce_while(
      1..length(line),
      true,
      fn chunk_size, _ ->
        if works_for_chunks(line, chunk_size), do: {:halt, chunk_size}, else: {:cont, nil}
      end
    )
  end

  def works_for_chunks(line, chunk_size) do
    # We are going to compare all chunks between them.
    # Indexing them avoid comparing twice 2 chunks and a chunk with itself
    indexed = line |> Stream.chunk_every(chunk_size) |> Stream.with_index()

    # Using Streams to avoid creating big lists in memory
    # The flat_map and map creates a cartesian product
    Stream.flat_map(indexed, fn {a, i1} ->
      Stream.map(indexed, fn {b, i2} -> {a, i1, b, i2} end)
    end)
    # compare once
    |> Stream.filter(fn {a, i1, b, i2} -> i1 < i2 and a != b end)
    # Consider only different chunks
    |> Stream.map(fn {a, _i1, b, _i2} -> {a, b} end)
    |> Stream.uniq()
    # stop at first non match (short circuit)
    |> Enum.all?(fn {a, b} -> match(a, b) end)
  end

  # Check that 2 strings match
  # Simple case : the 2 strings are equal
  def match(a, a), do: true

  # Trim to the shortest string if the 2 string have different lengths
  def match(a, b) when length(a) > length(b), do: match(Enum.take(a, length(b)), b)

  def match(a, b) do
    # Stop as soon as 2 chars don't match
    Enum.all?(Stream.zip(a, b), fn {c1, c2} -> c1 == ?? or c2 == ?? or c1 == c2 end)
  end
end
