defmodule AdventOfCode.Day08 do
  def part1(args), do: run(args, 0)
  def part2(args), do: run(args, 100_000_000_000_000)

  def run(args, to_add) do
    {seed, start, len, len_seed} = args |> parse()

    for location <- (start + to_add)..(start + to_add + len - 1) do
      letter_at(location, seed, len_seed)
    end
  end

  def letter_at(loc, seed, len_seed) when loc <= len_seed, do: Enum.at(seed, loc - 1)

  def letter_at(location, seed, len_seed) do
    loc_after_seed = location - len_seed
    {n, next} = find_slot(loc_after_seed)
    from_end = next - loc_after_seed + 1
    letter_at(n + from_end, seed, len_seed)
  end

  def find_slot(loc) do
    starting_point = :math.sqrt(2 * loc) |> round()

    Enum.reduce_while(starting_point..loc, 0, fn i, _ ->
      if div(i * (i + 1), 2) >= loc, do: {:halt, {i - 1, div(i * (i + 1), 2)}}, else: {:cont, 0}
    end)
  end

  # Parsing
  def parse(args) do
    [seed_s, password_s, len_s] = String.split(args, "\n", trim: true)
    seed = seed_s |> String.trim_leading("Seed: ") |> String.to_charlist()
    start = password_s |> String.trim_leading("Password start: ") |> String.to_integer()
    len = len_s |> String.trim_leading("Password length: ") |> String.to_integer()
    {seed, start, len, length(seed)}
  end
end
