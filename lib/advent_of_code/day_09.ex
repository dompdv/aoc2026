defmodule AdventOfCode.Day09 do
  @codes %{
    ?. => nil,
    ?# => :block,
    ?F => :es,
    ?7 => :sw,
    ?L => :ne,
    ?J => :wn,
    ?| => :ns,
    ?- => :ew
  }
  @transp Map.new(Enum.map(@codes, fn {k, v} -> {v, k} end))
  @time %{block: 0, es: 5, sw: 7, ne: 11, wn: 13, ns: 2, ew: 3}
  @wires_with_blocks Map.values(@codes) |> Enum.filter(&(&1 != nil))
  @wires List.delete(@wires_with_blocks, :block)

  @connections %{
    block: [],
    es: [:e, :s],
    sw: [:s, :w],
    ne: [:n, :e],
    wn: [:w, :n],
    ns: [:n, :s],
    ew: [:w, :e]
  }
  @dirs %{n: {-1, 0}, e: {0, 1}, s: {1, 0}, w: {0, -1}}

  @admissible %{
    block: %{
      s: [:ew, :sw, :es],
      w: [:sw, :wn, :ns],
      n: [:ew, :wn, :ne],
      e: [:es, :ne, :ns]
    },
    es: %{
      s: [:wn, :ne, :ns],
      w: [:sw, :wn, :ns],
      n: [:ew, :wn, :ne],
      e: [:ew, :sw, :wn]
    },
    sw: %{
      s: [:wn, :ne, :ns],
      w: [:ew, :es, :ne],
      n: [:ew, :wn, :ne],
      e: [:es, :ne, :ns]
    },
    ne: %{
      s: [:ew, :sw, :es],
      w: [:sw, :wn, :ns],
      n: [:sw, :es, :ns],
      e: [:ew, :sw, :wn]
    },
    wn: %{
      s: [:ew, :sw, :es],
      w: [:ew, :es, :ne],
      n: [:sw, :es, :ns],
      e: [:es, :ne, :ns]
    },
    ns: %{
      s: [:wn, :ne, :ns],
      w: [:sw, :wn, :ns],
      n: [:sw, :es, :ns],
      e: [:es, :ne, :ns]
    },
    ew: %{
      s: [:ew, :sw, :es],
      w: [:ew, :es, :ne],
      n: [:ew, :wn, :ne],
      e: [:ew, :sw, :wn]
    }
  }

  def part1(args) do
    {grid, size} = parse(args)
    start_fill(grid, size) |> elem(1) |> print(grid, size) |> price()
  end

  def start_fill(grid, size) do
    # Initialize the grid of possibilities
    possibles = for r <- 0..(size - 1), c <- 0..(size - 1), into: %{}, do: {{r, c}, @wires}
    # Add blocks around
    Enum.reduce(
      0..(size - 1),
      grid,
      fn i, acc ->
        acc
        |> Map.put({-1, i}, :block)
        |> Map.put({size, i}, :block)
        |> Map.put({i, -1}, :block)
        |> Map.put({i, size}, :block)
      end
    )
    # Process the existing elements
    |> Enum.reduce(
      {possibles, %{}},
      fn {where, what}, {poss, wires} ->
        set_cell(poss, wires, what, where)
      end
    )
    # Continue until you can
    |> fill()
  end

  def set_cell(poss, wires, what, {r, c} = where) do
    # Update poss and wires for the designated cell
    {poss, wires} =
      if Map.has_key?(poss, where) do
        # Remove cell from poss, set the value of the cell in wires
        {Map.delete(poss, where),
         if(what == :block, do: wires, else: Map.put(wires, where, what))}
      else
        {poss, wires}
      end

    # Collapse scenarios in the 4 directions around the cell
    updated_poss =
      Enum.reduce(@dirs, poss, fn {d, {dr, dc}}, acc ->
        cell_d = {r + dr, c + dc}

        if Map.has_key?(acc, cell_d) do
          current_list = Map.get(acc, cell_d)
          Map.put(acc, cell_d, inter(current_list, @admissible[what][d]))
        else
          acc
        end
      end)

    {updated_poss, wires}
  end

  def fill({poss, _w} = inp) do
    # Consider all cells with only 1 possibility left
    case Enum.filter(poss, fn {_, l} -> length(l) == 1 end) do
      [] ->
        inp

      candidates ->
        # We can set them
        candidates
        |> Enum.reduce(
          inp,
          fn {where, [what]}, {l_poss, wires} -> set_cell(l_poss, wires, what, where) end
        )
        # and loop
        |> fill()
    end
  end

  def inter(l1, l2) do
    MapSet.intersection(MapSet.new(l1), MapSet.new(l2)) |> MapSet.to_list()
  end

  def part2(args) do
    {grid, size} = parse(args)
    start_fill(grid, size) |> explore() |> elem(1) |> print(grid, size) |> price()
  end

  def loop?(grid) do
    {start, _} =
      Enum.reduce_while(grid, nil, fn {_, what} = c, _ ->
        if what == :block, do: {:cont, nil}, else: {:halt, c}
      end)

    empty_connex(grid, [start])
    |> Enum.filter(fn {_, what} -> what != :block end)
    |> then(fn l -> length(l) == 0 end)
  end

  def empty_connex(grid, []) do
    grid
  end

  def empty_connex(grid, [{r, c} = cell | rest]) do
    if Map.has_key?(grid, cell) do
      new_grid = Map.delete(grid, cell)

      new_rest =
        Enum.reduce(@connections[grid[cell]], rest, fn d, acc ->
          {dr, dc} = @dirs[d]
          new_pos = {r + dr, c + dc}

          if Map.has_key?(new_grid, new_pos),
            do: [new_pos | acc],
            else: acc
        end)

      empty_connex(new_grid, new_rest)
    else
      empty_connex(grid, rest)
    end
  end

  def explore({poss, _wires} = inp) when map_size(poss) == 0, do: inp

  def explore({poss, wires}) do
    poss
    |> Enum.flat_map(fn {where, l} -> Enum.map(l, &{where, &1}) end)
    |> Enum.reduce_while(
      nil,
      fn {where, wire}, _ ->
        {new_l_poss, new_l_wire} = set_cell(poss, wires, wire, where) |> fill()
        empties = Enum.any?(new_l_poss, fn {_, l} -> length(l) == 0 end)

        cond do
          map_size(new_l_poss) == 0 and loop?(new_l_wire) ->
            IO.inspect("FINI")
            {:halt, {new_l_poss, new_l_wire}}

          map_size(new_l_poss) == 0 or empties ->
            {:cont, :dead_end}

          true ->
            case explore({new_l_poss, new_l_wire}) do
              :dead_end ->
                {:cont, nil}

              res ->
                {:halt, res}
            end
        end
      end
    )
  end

  ## Utility functions

  # Pricing
  def price(grid) do
    grid |> Enum.reduce(0, fn {{r, c}, what}, acc -> acc + @time[what] * (1 + r + 1000 * c) end)
  end

  # Printing
  def print(grid, initial_grid, size) do
    for r <- 0..(size - 1) do
      for c <- 0..(size - 1) do
        cell = if Map.has_key?(grid, {r, c}), do: grid[{r, c}], else: initial_grid[{r, c}]
        IO.write([@transp[cell]] |> to_string())
      end

      IO.puts("")
    end

    grid
  end

  # Parsing
  def parse(args) do
    # args = """
    # ...#..
    # ......
    # F...F.
    # L..7..
    # ......
    # ...#..
    # """

    lines = args |> String.split("\n", trim: true)
    len = length(lines)

    {
      lines
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, r} ->
        line
        |> String.to_charlist()
        |> Enum.map(&{@codes[&1], r})
        |> Enum.with_index()
      end)
      |> Enum.filter(fn {{c, _}, _} -> c != nil end)
      |> Enum.map(fn {{char, r}, c} -> {{r, c}, char} end)
      |> Map.new(),
      len
    }
  end
end
