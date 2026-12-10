defmodule ExUtils.Names do
  @moduledoc """
  Helpers for working with names in English.
  """

  @doc """
  Returns the parts of a name.

  ## Options

  - `:count` - Number of parts to return. Must be greater or equal than 2. Defaults to `2`.

  ## Examples

  ```elixir
  iex> parts("Ada Byron Lovelace")
  ["Ada", "Byron Lovelace"]
  iex> parts("Ada Byron Lovelace", count: 3)
  ["Ada", "Byron", "Lovelace"]
  iex> parts("Ada", count: 3)
  ["Ada", nil, nil]
  iex> parts("Ada Byron", count: 3)
  ["Ada", nil, "Byron"]
  ```
  """
  @doc since: "Unreleased"
  @spec parts(String.t(), Keyword.t()) :: [String.t() | nil]
  def parts(name, opts \\ []) when is_binary(name) do
    count = Keyword.get(opts, :count, 2)

    unless is_integer(count) and count >= 2 do
      raise ArgumentError, ":count must be an integer greater or equal than 2"
    end

    words = String.split(name)
    word_count = length(words)
    padding = List.duplicate(nil, max(count - word_count, 0))

    case words do
      [_, _ | _] ->
        {leading, remaining} = Enum.split(words, min(count, word_count) - 1)
        leading ++ padding ++ [Enum.join(remaining, " ")]

      _ ->
        words ++ padding
    end
  end

  @doc """
  Returns the first part of a given full name.

  Returns `nil` for an empty string.

  ## Examples

  ```elixir
  iex> first_name("Ada Lovelace")
  "Ada"
  ```
  """
  @doc since: "Unreleased"
  @spec first_name(String.t()) :: String.t() | nil
  def first_name(name) when is_binary(name), do: name |> String.split() |> List.first()

  @doc """
  Returns the last part of a given full name.

  This assumes the given name has at least 2 parts. If it has
  less parts, this returns `nil`.

  ## Examples

  ```elixir
  iex> last_name("Ada Byron Lovelace")
  "Lovelace"
  iex> last_name("Ada")
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec last_name(String.t()) :: String.t() | nil
  def last_name(name) when is_binary(name) do
    case String.split(name) do
      [_first | rest] -> List.last(rest)
      [] -> nil
    end
  end
end
