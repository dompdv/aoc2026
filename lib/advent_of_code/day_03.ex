defmodule AdventOfCode.Day03 do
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

  def part1(args) do
    trees = args |> parse()
    go_count(0, Enum.sort(trees), trees)
  end

  def go_count(n_squares, [], _), do: n_squares

  def go_count(so_far, [{r, _} = t1 | r_trees], trees) do
    Enum.filter(r_trees, fn {x, _} -> x == r end)
    |> Enum.reduce(so_far, fn t2, count -> count + v_square?(t1, t2, trees) end)
    |> go_count(r_trees, trees)
  end

  def v_square?({r, c1}, {r, c2}, trees) do
    if {r + c2 - c1, c1} in trees and {r + c2 - c1, c2} in trees, do: 1, else: 0
  end

  def part2(args) do
    trees = args |> parse()
    go_count2(0, Enum.sort(trees), trees)
  end

  def go_count2(n_squares, [], _), do: n_squares

  def go_count2(so_far, [{r, c} = t1 | r_trees], trees) do
    Enum.filter(r_trees, fn {x, y} -> x >= r and y <= c end)
    |> Enum.reduce(so_far, fn t2, count -> count + square?(t1, t2, trees) end)
    |> go_count2(r_trees, trees)
  end

  def square?({r1, c1}, {r2, c2}, trees) do
    {v_r, v_c} = {r2 - r1, c2 - c1}
    {r3, c3} = {r1 + v_c, c1 - v_r}
    {r4, c4} = {r3 + v_r, c3 + v_c}

    if {r1, c1} in trees and {r2, c2} in trees and {r3, c3} in trees and {r4, c4} in trees,
      do: 1,
      else: 0
  end
end
