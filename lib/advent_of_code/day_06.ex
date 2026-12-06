defmodule AdventOfCode.Day06 do
  @directions [{-1, 0}, {0, 1}, {1, 0}, {0, -1}]

  def part1(_args) do
    args = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    links = args |> parse()

    [{light, neigbors}] =
      links
      |> Enum.filter(fn {_, nb} -> length(nb) == 4 end)
      |> Enum.take(1)
      |> IO.inspect(label: "Starting Point")

    positions =
      neigbors
      |> Enum.zip(@directions)
      |> Enum.reduce(Map.new([{light, {0, 0}}]), fn {l, p}, acc -> Map.put(acc, l, p) end)

    all_neigbors =
      neigbors
      |> Enum.flat_map(&Map.get(links, &1))
      |> Enum.uniq()
      |> Enum.filter(&(not Map.has_key?(positions, &1)))
      |> dbg()

    scan(all_neigbors, positions, links)
  end

  def free_cells_around(a_cell, airfield) do
    {r, c} = Map.get(airfield, a_cell)
    values = Map.values(airfield)

    Enum.map(@directions, fn {dr, dc} -> {r + dr, c + dc} end)
    |> Enum.filter(&(&1 not in values))
    |> MapSet.new()
  end

  def intersect([set | sets]), do: intersect(sets, set)
  def intersect([], result), do: result
  def intersect([set | sets], result), do: intersect(sets, MapSet.intersection(set, result))

  def scan([], airfield, _), do: airfield

  def scan([light | rest], airfield, links) do
    IO.inspect({light, rest, airfield}, label: "scan:")

    where_to =
      Map.get(links, light)
      |> Enum.filter(&Map.has_key?(airfield, &1))
      |> Enum.map(&free_cells_around(&1, airfield))
      |> intersect()
      |> Enum.take(1)
      |> hd()
      |> dbg()

    airfield = Map.put(airfield, light, where_to)

    new_rest =
      Enum.reduce(Map.get(links, light), rest, fn l, acc ->
        if Map.has_key?(airfield, l), do: acc, else: [l | acc]
      end)
      |> IO.inspect(label: "new_rest")

    scan(new_rest, airfield, links)
  end

  def part2(args) do
    args |> parse()
  end

  def parse(args) do
    args
    |> String.split("\n", trim: true)
    |> Enum.reduce(Map.new(), fn line, acc -> parse_line(line, acc) end)
  end

  def parse_line(line, links) do
    [from, tos] = String.split(line, "-")
    from = String.to_integer(from)

    tos
    |> String.split(",")
    |> Enum.reduce(links, fn to, acc ->
      to = String.to_integer(to)
      acc |> Map.update(from, [to], &[to | &1]) |> Map.update(to, [from], &[from | &1])
    end)
  end
end
