defmodule AdventOfCode.Day09 do
  def part1(args) do
    args |> parse()
  end

  def part2(args) do
    args |> parse()
  end

  @codes %{
    ?. => nil,
    ?# => :block,
    ?F => :up_left,
    ?7 => :up_right,
    ?L => :bot_left,
    ?J => :bot_right,
    ?| => :v,
    ?- => :h
  }
  def parse(args) do
    args = """
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """

    lines = args |> String.split("\n", trim: true)

    {lines
     |> Enum.with_index()
     |> Enum.flat_map(fn {line, r} ->
       line
       |> String.to_charlist()
       |> Enum.filter(&(&1 != ?#))
       |> Enum.map(&{@codes[&1], r})
       |> Enum.with_index()
     end)
     |> Enum.filter(fn {{c, _}, _} -> c != nil end)
     |> Enum.map(fn {{char, r}, c} -> {{r, c}, char} end)
     |> Map.new(), length(lines)}
  end
end
