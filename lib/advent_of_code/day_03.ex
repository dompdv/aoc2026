defmodule AdventOfCode.Day03 do
  # The difference between part1 & part2 is the way you filter the trees to consider

  # part1 : only the trees on the right of the considered tree, on the same row
  def part1(args), do: count(args, fn {r, _}, {x, _} -> x == r end)

  # part2 : only the trees on the right of the considered tree, on the same row or above
  def part2(args), do: count(args, fn {r, c}, {x, y} -> x >= r and y <= c end)

  # Main algorithm preparation
  def count(args, filtering_function) do
    trees = args |> parse()
    # Consider the trees one by one, scanning from top to bottom and from left to right
    go_count(0, Enum.sort(trees), trees, filtering_function)
  end

  # Algorithm itself
  def go_count(n_squares, [], _, _), do: n_squares

  def go_count(so_far, [t1 | r_trees], trees, filtering) do
    # Filter trees to consider for the main top segment of a portential square
    r_trees
    |> Enum.filter(fn t2 -> filtering.(t1, t2) end)
    # For each segement, check if there is a square
    |> Enum.reduce(so_far, fn t2, count -> count + square?(t1, t2, trees) end)
    # Iterate
    |> go_count(r_trees, trees, filtering)
  end

  # Considering an upper segment of a square, compute the 2 other points and check if
  # there are 2 trees at those 2 locations
  def square?({r1, c1}, {r2, c2}, trees) do
    {v_r, v_c} = {r2 - r1, c2 - c1}
    {r3, c3} = {r1 + v_c, c1 - v_r}
    {r4, c4} = {r3 + v_r, c3 + v_c}

    if {r3, c3} in trees and {r4, c4} in trees,
      do: 1,
      else: 0
  end

  # Parsing
  # Outcome : a MapSet([{row,col}...]) of the trees
  def parse_line(l, r, m) do
    l
    |> String.to_charlist()
    |> Enum.with_index()
    |> Enum.reduce(m, fn
      {?., _}, acc -> acc
      {?#, c}, acc -> MapSet.put(acc, {r, c})
    end)
  end

  def parse(args) do
    args
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.reduce(MapSet.new(), fn {l, r}, acc -> parse_line(l, r, acc) end)
  end
end
