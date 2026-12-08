defmodule AdventOfCode.Day06 do
  def part1(args) do
    {graph, points, size} = parse(args)
    find_middle(graph, points, size)
  end

  def find_middle(graph, points, size) do
    corners = graph |> Enum.filter(&(length(elem(&1, 1)) == 2)) |> Enum.map(&elem(&1, 0))
    distances = for p <- points, into: %{}, do: {p, size * size}
    target_length = size - 1

    Enum.reduce(corners, nil, fn c, acc ->
      new_set =
        launch_shortest_path(c, distances, points, graph)
        |> Enum.filter(&(elem(&1, 1) == target_length))
        |> Enum.map(&elem(&1, 0))
        |> MapSet.new()

      if acc == nil, do: new_set, else: MapSet.intersection(acc, new_set)
    end)
    |> Enum.take(1)
    |> hd()
  end

  def launch_shortest_path(from, distances, points, graph) do
    shortest_path(points, distances |> Map.put(from, 0), graph)
  end

  def shortest_path(points, distances, graph) do
    if MapSet.size(points) == 0 do
      distances
    else
      {next_point, current_dist} =
        distances
        |> Enum.filter(&(elem(&1, 0) in points))
        |> Enum.min_by(&elem(&1, 1))

      points = MapSet.delete(points, next_point)

      distances =
        Enum.reduce(Map.get(graph, next_point), distances, fn point_to, dist ->
          dist_to = Map.get(dist, point_to)
          if dist_to < current_dist + 1, do: dist, else: Map.put(dist, point_to, current_dist + 1)
        end)

      shortest_path(points, distances, graph)
    end
  end

  def part2(_args) do
    args = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    {graph, points, size} = parse(args)
    middle = find_middle(graph, points, size)
    from_middle = launch_shortest_path(middle, %{}, points, graph)

    Enum.reduce(0..(size - 1), %{}, fn dist, acc ->
      circle =
        Enum.filter(from_middle, &(elem(&1, 1) == dist))
        |> Enum.map(&elem(&1, 0))
        |> IO.inspect(label: "circle")

      Enum.reduce(circle, acc, fn c, n_acc ->
        IO.inspect(c, label: "c")
        conn = Map.get(graph, c) |> IO.inspect(label: "conn")
        _inside = conn |> Enum.filter(&Map.has_key?(n_acc, &1)) |> IO.inspect(label: "inside")
      end)
    end)
  end

  def parse(args) do
    graph =
      args
      |> String.split("\n", trim: true)
      |> Enum.reduce(Map.new(), fn line, acc -> parse_line(line, acc) end)

    points = graph |> Enum.map(&elem(&1, 0)) |> MapSet.new()
    size = MapSet.size(points) |> :math.sqrt() |> round()
    {graph, points, size}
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
