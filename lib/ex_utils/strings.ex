defmodule ExUtils.Strings do
  @moduledoc """
  Helpers for working with strings.
  """

  @doc """
  Truncates a string to the given `length`.

  This counts the given string's graphemes and truncates at most `length`,
  including the suffix. Before appending the suffix, this also trims
  trailing whitespace by default.

  Strings already within the limit are returned as given.

  ## Options

  - `:suffix` - Text appended on truncation. Defaults to `"…"`.
    A suffix longer than the limit is itself truncated.
  - `:trim` - Trim trailing whitespace before appending suffix. Defaults
    to `true`.

  ## Examples

  ```elixir
  iex> truncate("Hello world", 7)
  "Hello…"
  iex> truncate("Hello", 4, suffix: "..")
  "He.."
  iex> truncate("Hello", 4, suffix: nil)
  "Hell"
  ```
  """
  @doc since: "Unreleased"
  @spec truncate(String.t(), non_neg_integer(), Keyword.t()) :: String.t()
  def truncate(string, length, opts \\ []) when is_binary(string) and is_integer(length) and length >= 0 do
    if String.length(string) <= length do
      string
    else
      suffix = opts |> Keyword.get(:suffix, "…") |> to_string() |> String.slice(0, length)
      prefix = string |> String.slice(0, length - String.length(suffix))
      prefix = if Keyword.get(opts, :trim, true), do: String.trim_trailing(prefix), else: prefix
      prefix <> suffix
    end
  end
end
