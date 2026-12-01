defmodule AdventOfCode.Day01 do
  def process(args, sort_function) do
    args
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> Enum.frequencies()
    |> Enum.sort(&sort_function.(&1, &2))
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.reduce(1, &(&1 * &2))
  end

  def part1(args) do
    args |> process(fn {_, f1}, {_, f2} -> f1 >= f2 end)
  end

  def part2(args) do
    args |> process(fn {_, f1}, {_, f2} -> f1 <= f2 end)
  end
end
