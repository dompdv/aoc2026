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
  @time %{block: 0, es: 5, sw: 7, ne: 11, wn: 13, ns: 2, ew: 3}
  @wires_with_blocks Map.values(@codes) |> Enum.filter(&(&1 != nil))
  @wires List.delete(@wires_with_blocks, :block)

  @directions [:n, :e, :s, :w]
  @opposite %{n: :s, s: :n, e: :w, w: :e}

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

  def part1(args) do
    {grid, size} = parse(args)

    possibles = for r <- 0..(size - 1), c <- 0..(size - 1), into: %{}, do: {{r, c}, @wires}
    adm = admissible()

    Enum.reduce(grid, {possibles, %{}}, fn {where, what}, {poss, wires} ->
      set_cell(poss, wires, what, where, adm)
    end)
    |> fill(adm)
    |> elem(1)
    |> price()
  end

  def price(grid) do
    grid |> Enum.reduce(0, fn {{r, c}, what}, acc -> acc + @time[what] * (1 + r + 1000 * c) end)
  end

  def fill({poss, _w} = inp, adm) do
    case Enum.filter(poss, fn {_, l} -> length(l) == 1 end) do
      [] ->
        inp

      candidates ->
        candidates
        |> Enum.reduce(
          inp,
          fn {where, [what]}, {l_poss, wires} -> set_cell(l_poss, wires, what, where, adm) end
        )
        |> fill(adm)
    end
  end

  def set_cell(poss, wires, what, {r, c} = where, adm) do
    poss = if Map.has_key?(poss, where), do: Map.put(poss, where, []), else: poss
    wires = if Map.has_key?(poss, where), do: Map.put(wires, where, what), else: wires

    {
      Enum.reduce(@dirs, poss, fn {d, {dr, dc}}, acc ->
        cell_d = {r + dr, c + dc}

        case Map.get(acc, cell_d) do
          nil ->
            acc

          l1 ->
            Map.put(acc, cell_d, inter(l1, adm[what][d]))
        end
      end),
      wires
    }
  end

  def inter(l1, l2) do
    MapSet.intersection(MapSet.new(l1), MapSet.new(l2)) |> MapSet.to_list()
  end

  def part2(args) do
    args |> parse()
  end

  def admissible() do
    for w1 <- @wires_with_blocks, into: %{} do
      {w1,
       for d <- @directions, into: %{} do
         poss =
           for w2 <- @wires,
               (d in @connections[w1] and
                  @opposite[d] in @connections[w2]) or
                 (d not in @connections[w1] and
                    @opposite[d] not in @connections[w2]),
               do: w2

         {d, poss}
       end}
    end
  end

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

    grid =
      lines
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, r} ->
        line
        |> String.to_charlist()
        #        |> Enum.filter(&(&1 != ?#))
        |> Enum.map(&{@codes[&1], r})
        |> Enum.with_index()
      end)
      |> Enum.filter(fn {{c, _}, _} -> c != nil end)
      |> Enum.map(fn {{char, r}, c} -> {{r, c}, char} end)

    # Add blocks around
    {Enum.reduce(
       0..(len - 1),
       grid,
       fn i, acc ->
         [{{-1, i}, :block}, {{len, i}, :block}, {{i, -1}, :block}, {{i, len}, :block} | acc]
       end
     )
     |> Map.new(), len}
  end
end
