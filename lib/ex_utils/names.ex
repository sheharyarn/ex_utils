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
  @spec parts(String.t() | nil, Keyword.t()) :: [String.t() | nil]
  def parts(name, opts \\ []) when is_binary(name) or is_nil(name) do
    count = Keyword.get(opts, :count, 2)

    if is_integer(count) and count >= 2 do
      words = split(name)
      word_count = length(words)
      padding = List.duplicate(nil, max(count - word_count, 0))

      case words do
        [_, _ | _] ->
          {leading, remaining} = Enum.split(words, min(count, word_count) - 1)
          leading ++ padding ++ [Enum.join(remaining, " ")]

        _ ->
          words ++ padding
      end
    else
      raise ArgumentError, ":count must be an integer greater or equal than 2"
    end
  end

  @doc """
  Returns the first part of a name.

  Returns `nil` for an empty string.

  ## Examples

  ```elixir
  iex> first_name("Ada Lovelace")
  "Ada"
  ```
  """
  @doc since: "Unreleased"
  @spec first_name(String.t() | nil) :: String.t() | nil
  def first_name(name), do: name |> split() |> List.first()

  defp split(nil), do: []
  defp split(name), do: String.split(name)
end
