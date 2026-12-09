defmodule AdventOfCode.Day07 do
  # Part 1
  # Just a recursive exploration
  def part1(args) do
    compute_from(%{}, "SHOVEL", parse(args)) |> Map.get("SHOVEL")
  end

  def compute_from(positions, start, clues) do
    if Map.has_key?(positions, start) do
      positions
    else
      case Map.get(clues, start) do
        {:at, x, y} ->
          Map.put(positions, start, {x, y})

        {:between, a1, a2} ->
          positions = positions |> compute_from(a1, clues) |> compute_from(a2, clues)

          {{x1, y1}, {x2, y2}} = {Map.get(positions, a1), Map.get(positions, a2)}

          Map.put(positions, start, {div(x1 + x2, 2), div(y1 + y2, 2)})

        {:from, dx, dy, a} ->
          positions = positions |> compute_from(a, clues)
          {x1, y1} = Map.get(positions, a)
          Map.put(positions, start, {x1 + dx, y1 + dy})
      end
    end
  end

  ## Part2
  def part2(args) do
    clues = args |> parse()

    constants = compute_constants(clues, %{})

    variables =
      for({location, _} <- clues, not Map.has_key?(constants, location), do: location)
      |> Enum.with_index()
      |> Map.new()

    {_matrix, vec} = build_matrix(clues, variables, constants)
    m_size = length(variables)
    for i <- 0..(m_size - 1), do: vec[i]
  end

  def build_matrix(clues, variables, constants) do
    clues
    |> Enum.filter(fn {location, _} -> Map.has_key?(variables, location) end)
    |> Enum.reduce({%{}, %{}}, fn
      {location, {:from, dx, dy, a}}, {mat, vec} ->
        row = Map.get(variables, location)
        from = Map.get(variables, a)

        if from == nil do
          IO.inspect(location)
          IO.inspect(row)
          IO.inspect(Map.get(constants, a))
          raise(a)
        end

        {mat |> Map.put({row, row}, {1, 1}) |> Map.put({row, from}, {-1, -1}),
         Map.put(vec, row, {dx, dy})}

      {location, {:between, a1, a2}}, {mat, vec} ->
        row = Map.get(variables, location)
        a1_col = Map.get(variables, a1)
        a2_col = Map.get(variables, a2)
        a1_const = Map.get(constants, a1)
        a2_const = Map.get(constants, a2)

        cond do
          a1_const == nil and a2_const == nil ->
            {mat
             |> Map.put({row, row}, {1, 1})
             |> Map.put({row, a1_col}, {-0.5, -0.5})
             |> Map.put({row, a2_col}, {-0.5, -0.5}), vec}

          a1_const == nil and a2_const != nil ->
            {x2, y2} = a2_const

            {mat
             |> Map.put({row, row}, {1, 1})
             |> Map.put({row, a2_col}, {-0.5, -0.5}), vec |> Map.put(row, {x2 / 2, y2 / 2})}

          a1_const != nil and a2_const == nil ->
            {x1, y1} = a1_const

            {mat
             |> Map.put({row, row}, {1, 1})
             |> Map.put({row, a1_col}, {-0.5, -0.5}), vec |> Map.put(row, {x1 / 2, y1 / 2})}
        end
    end)
  end

  def compute_constants(clues, consts) do
    {new_consts, new_clues, modified} =
      Enum.reduce(
        clues,
        {consts, clues, false},
        fn {location, rule}, {constants, cl, _} = acc ->
          if Map.has_key?(constants, location) do
            acc
          else
            case rule do
              {:at, x, y} ->
                {Map.put(constants, location, {x, y}), Map.delete(cl, location), true}

              {:from, dx, dy, a} ->
                case Map.fetch(constants, a) do
                  {:ok, {x, y}} ->
                    {Map.put(constants, location, {x + dx, y + dy}), Map.delete(cl, location),
                     true}

                  _ ->
                    acc
                end

              {:between, a, b} ->
                case {Map.fetch(constants, a), Map.fetch(constants, b)} do
                  {{:ok, {x1, y1}}, {:ok, {x2, y2}}} ->
                    {Map.put(constants, location, {div(x1 + x2, 2), div(y1 + y2, 2)}),
                     Map.delete(cl, location), true}

                  _ ->
                    acc
                end
            end
          end
        end
      )

    if modified, do: compute_constants(new_clues, new_consts), else: new_consts
  end

  ## Parsing
  def parse(args) do
    args |> String.split("\n", trim: true) |> Enum.map(&parse_line/1) |> Map.new()
  end

  def parse_line(line) do
    [what, rest] = String.split(line, " is ")

    cond do
      String.starts_with?(rest, "at") -> {what, parse_at(rest)}
      String.starts_with?(rest, "between") -> {what, parse_between(rest)}
      true -> {what, parse_from(rest)}
    end
  end

  def parse_at(rest) do
    [x, y] =
      rest |> String.trim_leading("at ") |> String.split(",") |> Enum.map(&String.to_integer/1)

    {:at, x, y}
  end

  def parse_between(rest) do
    [_, a1, _, a2] = String.split(rest, " ", trim: true)
    {:between, a1, a2}
  end

  def parse_from(rest) do
    [from, _, a] = String.split(rest, " ")
    [x, y] = String.split(from, ",", trim: true)
    {:from, String.to_integer(x), String.to_integer(y), a}
  end
end
