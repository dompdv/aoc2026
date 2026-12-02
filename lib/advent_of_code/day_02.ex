defmodule AdventOfCode.Day02 do
  def part1(args), do: args |> parse() |> move()

  def part2(args) do
    args
    |> parse()
    |> Enum.frequencies()
    |> Enum.sort(&reorder/2)
    |> Enum.reduce([], fn {pos, dup}, l -> l ++ List.duplicate(pos, dup) end)
    |> move()
  end

  @to_numbers ~c"roygbv" |> Enum.with_index() |> Map.new()
  def parse(args), do: args |> String.trim() |> String.to_charlist() |> Enum.map(&@to_numbers[&1])

  @order %{0 => 0, 5 => 1, 4 => 2, 3 => 3, 2 => 4, 1 => 5}
  def reorder({p1, _n1}, {p2, _n2}), do: @order[p1] <= @order[p2]

  def move(moves) do
    Enum.reduce(moves, 0, fn dest, pos ->
      pos + dest - rem(pos, 6) + if dest > rem(pos, 6), do: 0, else: 6
    end)
  end
end
