# Idioms — before/after pairs

One pair per idiom rule in SKILL.md. Every "after" block compiles with
`--warnings-as-errors`, passes `mix format --check-formatted` and
`mix credo --strict`, and its doctests pass.

## style-assertive-match

```elixir
# Before — field tests, and a missing key silently becomes nil
def out_of_stock?(item) do
  if item[:quantity] == 0, do: true, else: false
end

# After — function heads match the expected shape; anything else crashes
@spec out_of_stock?(%{quantity: non_neg_integer()}) :: boolean()
def out_of_stock?(%{quantity: 0}), do: true
def out_of_stock?(%{quantity: _}), do: false
```

## style-pipes

```elixir
# Before — nested calls, and an anonymous function called mid-pipe
def label(item) do
  fun = &"#{&1} (#{item.sku})"
  String.upcase(String.trim(item.name)) |> fun.()
end

# After — a value starts the pipe; then/2 for the anonymous step
def label(item) do
  item.name
  |> String.trim()
  |> String.upcase()
  |> then(&"#{&1} (#{item.sku})")
end
```

## style-with

```elixir
# Before — one else block guesses which step failed
def reserve(params, reserve_fun) do
  with {:ok, sku} <- Map.fetch(params, "sku"),
       {qty, ""} <- Integer.parse(params["quantity"] || "") do
    reserve_fun.(sku, qty)
  else
    :error -> {:error, :missing_sku}
    {_qty, _rest} -> {:error, :invalid_quantity}
    # Integer.parse/1 also returns :error, caught above as :missing_sku
  end
end

# After — helpers return normalized errors, so with needs no else
def reserve(params, reserve_fun) do
  with {:ok, sku} <- fetch_sku(params),
       {:ok, qty} <- fetch_quantity(params) do
    reserve_fun.(sku, qty)
  end
end

defp fetch_sku(%{"sku" => sku}) when is_binary(sku) and sku != "", do: {:ok, sku}
defp fetch_sku(_params), do: {:error, :missing_sku}

defp fetch_quantity(%{"quantity" => raw}) do
  case parse_quantity(raw) do
    {:ok, 0} -> {:error, :invalid_quantity}
    other -> other
  end
end

defp fetch_quantity(_params), do: {:error, :invalid_quantity}
```

## style-error-tuples and style-docs

```elixir
# Before — raising and rescuing as control flow
def parse_quantity(input) do
  String.to_integer(input)
rescue
  ArgumentError -> nil
end

# After — a tuple for the expected failure, documented with doctests,
# and a bang variant built on top of it
@doc """
Parses a quantity typed by a user.

## Examples

    iex> Inventory.parse_quantity("3")
    {:ok, 3}

    iex> Inventory.parse_quantity("three")
    {:error, :invalid_quantity}
"""
@spec parse_quantity(String.t()) :: {:ok, non_neg_integer()} | {:error, :invalid_quantity}
def parse_quantity(input) when is_binary(input) do
  case Integer.parse(input) do
    {qty, ""} when qty >= 0 -> {:ok, qty}
    _ -> {:error, :invalid_quantity}
  end
end

@doc "Like `parse_quantity/1`, but raises `ArgumentError` on invalid input."
@spec parse_quantity!(String.t()) :: non_neg_integer()
def parse_quantity!(input) do
  case parse_quantity(input) do
    {:ok, qty} -> qty
    {:error, reason} -> raise ArgumentError, "#{reason}: #{inspect(input)}"
  end
end
```

## style-dynamic-atoms

```elixir
# Before — every distinct ?sort= value creates a new, permanent atom
def sort_field(param), do: String.to_atom(param)

# After — only known strings map to atoms
@sort_fields %{"name" => :name, "quantity" => :quantity}

@spec sort_field(String.t()) :: {:ok, atom()} | {:error, :unknown_field}
def sort_field(param) do
  case Map.fetch(@sort_fields, param) do
    {:ok, field} -> {:ok, field}
    :error -> {:error, :unknown_field}
  end
end
```
