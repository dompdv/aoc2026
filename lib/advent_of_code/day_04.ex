defmodule AdventOfCode.Day04 do
  def part1(args) do
    args
    |> String.split("\n", trim: true)
    |> Enum.map(&find_shortest_instruction/1)
    |> Enum.sum()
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
    # Chunk the line
    list = Enum.chunk_every(line, chunk_size)

    # We are going to compare all chunks between them. Indexed avoid comparing twice 2 chunks and a chunk with itself
    indexed = Stream.with_index(list)
    # Using Streams to avoid creating big lists in memory
    # The flat_map and map creates a cartesian product
    Stream.flat_map(indexed, fn {a, i1} ->
      Stream.map(indexed, fn {b, i2} -> {a, i1, b, i2} end)
    end)
    # compare once
    |> Stream.filter(fn {_a, i1, _b, i2} -> i1 < i2 end)
    # stop at first non match
    |> Stream.drop_while(fn {a, _i1, b, _i2} -> match(a, b) end)
    |> Enum.take(1)
    # if they all match then we have compared all chunks => it works
    |> then(&(&1 == []))
  end

  # Check that 2 strings match
  # Simple case : the 2 strings are equal
  def match(a, a), do: true
  # Trim to the shortest string if the 2 string have different lengths
  def match(a, b) when length(a) > length(b), do: match(Enum.take(a, length(b)), b)

  def match(a, b) do
    # If there is a "?" then compare character by character
    if ?? in a or ?? in b do
      # Stop as soon as 2 chars don't match
      Enum.reduce_while(
        Enum.zip(a, b),
        true,
        fn
          {c, c}, _ -> {:cont, true}
          {??, _}, _ -> {:cont, true}
          {_, ??}, _ -> {:cont, true}
          _, _ -> {:halt, false}
        end
      )
    else
      # no "?" and strings are different
      false
    end
  end
end
