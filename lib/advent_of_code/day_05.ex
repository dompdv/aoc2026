defmodule AdventOfCode.Day05 do
  # Part 1: explore to level 3
  def part1(args), do: args |> go(fn level, _, _ -> level >= 3 end)

  # Part 2: explore to 9999 (dedup by value)
  def part2(args), do: args |> go(fn _, next_one, acc -> next_one > 9999 or next_one in acc end)

  def go(args, stop_function) do
    press_all(0, 0, MapSet.new([0]), parse(args), stop_function) |> Enum.sum()
  end

  def press_all(display, level, seen, buttons, stop_function) do
    Enum.reduce(buttons, seen, fn b, acc ->
      next_one = press(display, b)

      if stop_function.(level, next_one, acc),
        do: acc,
        else: press_all(next_one, level + 1, MapSet.put(acc, next_one), buttons, stop_function)
    end)
  end

  # Operations
  def press(a, {:add, b}), do: a * 10 + b
  def press(a, {:mul, b}), do: a * b
  def press(a, {:div, b}), do: div(a, b)
  def press(a, :bksp), do: div(a, 10)
  def press(a, :oct), do: a |> Integer.to_string(8) |> String.to_integer()

  def press(a, {:swap, from, to}) do
    a |> Integer.to_string() |> String.replace(from, to) |> String.to_integer()
  end

  # Parsing
  def parse(args) do
    ~r/\[([^\]]+)\]/
    |> Regex.scan(args)
    |> Enum.map(fn [_, b] -> parse_b(b) end)
  end

  def parse_b("bksp"), do: :bksp
  def parse_b("oct"), do: :oct
  def parse_b("*" <> a), do: {:mul, String.to_integer(a)}
  def parse_b("/" <> a), do: {:div, String.to_integer(a)}

  def parse_b(a) do
    case String.split(a, "->") do
      [from, to] -> {:swap, from, to}
      [n] -> {:add, String.to_integer(n)}
    end
  end
end
