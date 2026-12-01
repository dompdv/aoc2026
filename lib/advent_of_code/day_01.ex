defmodule AdventOfCode.Day01 do
  def part1(args) do
    args |> process(&(freq(&1) >= freq(&2)))
  end

  def part2(args) do
    args |> process(&(freq(&1) <= freq(&2)))
  end

  def id({i, _}), do: i
  def freq({_, f}), do: f

  def process(args, sort_function) do
    args
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> Enum.frequencies()
    |> Enum.sort(&sort_function.(&1, &2))
    |> Enum.take(3)
    |> Enum.reduce(1, &(id(&1) * &2))
  end
end
