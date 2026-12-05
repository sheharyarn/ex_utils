defmodule ExUtils.Strings do
  @moduledoc """
  Helpers for working with strings.
  """

  @doc """
  Returns `true` for `nil`, empty strings, and whitespace-only
  strings.

  Unlike other blank-based functions, this is not configurable
  and only accepts string or `nil` inputs. If you're looking for
  a generic, configurable version, see `ExUtils.Terms.blank?/2`.

  ## Examples

  ```elixir
  iex> blank?("hello world")
  false
  iex> blank?("      ")
  true
  iex> blank?(nil)
  true
  ```
  """
  @doc since: "Unreleased"
  @spec blank?(String.t() | nil) :: boolean()
  def blank?(nil), do: true
  def blank?(str) when is_binary(str), do: __is_blank__(str)

  @doc """
  Returns `true` for strings that contain non-whitespace characters.

  This is the opposite of `blank?/2`, and just like it, this
  is also not configurable. If you're looking for a generic
  version, see `ExUtils.Terms.present?/2`.

  ## Examples

  ```elixir
  iex> present?("hello world")
  true
  iex> present?("      ")
  false
  iex> present?(nil)
  false
  ```
  """
  @doc since: "Unreleased"
  @spec present?(String.t() | nil) :: boolean()
  def present?(string), do: not blank?(string)

  @doc """
  Trims leading and trailing whitespace.

  This is the same as `String.trim/1` but also handles `nil` inputs,
  returning them as-is.

  ## Examples

  ```elixir
  iex> trim("  hello  ")
  "hello"
  iex> trim(nil)
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec trim(String.t() | nil) :: String.t() | nil
  def trim(nil), do: nil
  def trim(string) when is_binary(string), do: String.trim(string)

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

  @doc false
  @spec __is_blank__(any()) :: boolean()
  def __is_blank__(term), do: is_binary(term) and String.trim(term) == ""
end
