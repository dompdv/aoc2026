defmodule AdventOfCode.Day06 do
  def part1(args) do
    {graph, points, size} = parse(args)
    find_middle(graph, points, size)
  end

  def find_middle(graph, points, size) do
    corners = graph |> Enum.filter(&(length(elem(&1, 1)) == 2)) |> Enum.map(&elem(&1, 0))
    target_length = size - 1

    Enum.reduce(corners, nil, fn c, acc ->
      new_set =
        launch_shortest_path(c, points, graph, size)
        |> Enum.filter(&(elem(&1, 1) == target_length))
        |> Enum.map(&elem(&1, 0))
        |> MapSet.new()

      if acc == nil, do: new_set, else: MapSet.intersection(acc, new_set)
    end)
    |> Enum.take(1)
    |> hd()
  end

  # Djikstra: compute the distances of all light ids from a point
  def launch_shortest_path(from, points, graph, size) do
    dist_maps = for p <- points, into: %{}, do: {p, size * size}
    shortest_path(points, dist_maps |> Map.put(from, 0), graph)
  end

  def shortest_path(points, dist_maps, graph) do
    if MapSet.size(points) == 0 do
      dist_maps
    else
      {next_point, current_dist} =
        dist_maps
        |> Enum.filter(&(elem(&1, 0) in points))
        |> Enum.min_by(&elem(&1, 1))

      points = MapSet.delete(points, next_point)

      dist_maps =
        Enum.reduce(Map.get(graph, next_point), dist_maps, fn point_to, dist ->
          dist_to = Map.get(dist, point_to)
          if dist_to < current_dist + 1, do: dist, else: Map.put(dist, point_to, current_dist + 1)
        end)

      shortest_path(points, dist_maps, graph)
    end
  end

  def part2(args) do
    {graph, points, size} = parse(args)
    map = build_map(graph, points, size)
    current = for i <- 1..3, do: cp(coord_of(map, i))
    [a1, b1, c1] = [{47, 30}, {29, 59}, {56, 35}] |> Enum.map(&cp(&1))

    # Find the complex transformation f(z) = r(z-a) + a + d that sends the 3 points to the definite ones
    # (find r and d, complex numbers)
    # Try all the permutations till one works
    {r, d, a} =
      Enum.reduce_while(permute(current), nil, fn {a, b, c}, _ ->
        d = Complex.subtract(a1, a)
        r = Complex.divide(Complex.subtract(b1, Complex.add(d, a)), Complex.subtract(b, a))
        image_c = img(c, r, d, a)

        if Complex.subtract(c1, image_c) == Complex.new(0, 0),
          do: {:halt, {r, d, a}},
          else: {:cont, nil}
      end)

    # Apply the transformation to the point with ID 2026
    coord_of(map, 2026) |> cp() |> img(r, d, a)
  end

  def img(c, r, d, a) do
    Complex.add(Complex.multiply(r, Complex.subtract(c, a)), Complex.add(d, a))
  end

  def cp({x, y}), do: Complex.new(x, y)

  def permute(l) do
    for i <- l, j <- l, k <- l, i != j, j != k, i != k, do: {i, j, k}
  end

  def coord_of(map, l) do
    map |> Enum.filter(fn {_k, v} -> v == l end) |> hd() |> elem(0)
  end

  def build_map(graph, points, size) do
    # We are going to use the 4 distances to the corners as kind of "coordinates"
    corners = graph |> Enum.filter(&(length(elem(&1, 1)) == 2)) |> Enum.map(&elem(&1, 0))

    dist_maps = for c <- corners, into: %{}, do: {c, launch_shortest_path(c, points, graph, size)}

    # Select one corner, find the opposite corner and the adjacent ones
    [c1 | rest] = corners
    {[c3], [c2, c4]} = Enum.split_with(rest, fn c -> dist_maps[c1][c] == 2 * (size - 1) end)

    # The corners will then be at {0,0}, {size-1,0}, {size-1, size-1}, {size-1, 0}
    m = MapSet.new()
    # Build the grid
    # for each cell
    for x <- 0..(size - 1), y <- 0..(size - 1), into: %{} do
      {
        {x, y},
        # find all the lights ID at the right distances from the 4 corners (actually 3 would be alright)
        [
          for({p, d} <- dist_maps[c1], d == x + y, into: m, do: p),
          for({p, d} <- dist_maps[c2], d == size - 1 - x + y, into: m, do: p),
          for({p, d} <- dist_maps[c3], d == size - 1 - x + size - 1 - y, into: m, do: p),
          for({p, d} <- dist_maps[c4], d == x + size - 1 - y, into: m, do: p)
        ]
        # Find the intersection of the 4 sets. It's a singleton
        |> Enum.reduce(&MapSet.intersection(&1, &2))
        |> Enum.to_list()
        |> hd()
      }
    end
  end

  # Parsing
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
