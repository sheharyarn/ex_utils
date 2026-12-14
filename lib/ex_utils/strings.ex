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
  @doc since: "3.0.0"
  @spec blank?(String.t() | nil) :: boolean()
  def blank?(nil), do: true
  def blank?(str) when is_binary(str), do: __is_blank__(str)

  @doc """
  Returns `true` for strings that contain non-whitespace characters.

  This is the opposite of `blank?/1`, and just like it, this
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
  @doc since: "3.0.0"
  @spec present?(String.t() | nil) :: boolean()
  def present?(string), do: not blank?(string)

  @doc """
  Checks if a given string is uppercase.

  By default, characters without case (such as numbers, whitespace and
  punctuation) are ignored and are considered both uppercase and
  lowercase.

  ## Options

  - `:mode` - Use `:unicode` or `:ascii` to check Unicode or ASCII letters.
    Defaults to `:unicode`.
  - `:strict` - When `true`, the string must consist entirely of uppercase
    characters for the given mode, i.e. characters without case cannot be
    present. Defaults to `false`.

  ## Examples

  ```elixir
  iex> uppercase?("HELLO")
  true
  iex> uppercase?("Hello")
  false
  iex> uppercase?("A123")
  true
  iex> uppercase?("123")
  true
  iex> uppercase?("123", strict: true)
  false
  iex> uppercase?("HELLO!", strict: true)
  false
  iex> uppercase?("HéLLO", mode: :ascii)
  true
  iex> uppercase?("HéLLO", mode: :ascii, strict: true)
  false
  ```
  """
  @doc since: "Unreleased"
  @spec uppercase?(String.t(), Keyword.t()) :: boolean()
  def uppercase?(string, opts \\ []) when is_binary(string) do
    case case_options(opts) do
      {:unicode, false} -> string == String.upcase(string, :default)
      {:ascii, false} -> string == String.upcase(string, :ascii)
      {:unicode, true} -> Regex.match?(~r/\A\p{Lu}+\z/u, string)
      {:ascii, true} -> Regex.match?(~r/\A[A-Z]+\z/, string)
    end
  end

  @doc """
  Checks if a given string is lowercase.

  By default, characters without case (such as numbers, whitespace and
  punctuation) are ignored and are considered both uppercase and
  lowercase.

  ## Options

  - `:mode` - Use `:unicode` or `:ascii` to check Unicode or ASCII letters.
    Defaults to `:unicode`.
  - `:strict` - When `true`, the string must consist entirely of lowercase
    characters for the given mode, i.e. characters without case cannot be
    present. Defaults to `false`.

  ## Examples

  ```elixir
  iex> lowercase?("hello!")
  true
  iex> lowercase?("Hello")
  false
  iex> lowercase?("a123")
  true
  iex> lowercase?("123")
  true
  iex> lowercase?("123", strict: true)
  false
  iex> lowercase?("hello!", strict: true)
  false
  iex> lowercase?("hÉllo", mode: :ascii)
  true
  iex> lowercase?("hÉllo", mode: :ascii, strict: true)
  false
  ```
  """
  @doc since: "Unreleased"
  @spec lowercase?(String.t(), Keyword.t()) :: boolean()
  def lowercase?(string, opts \\ []) when is_binary(string) do
    case case_options(opts) do
      {:unicode, false} -> string == String.downcase(string, :default)
      {:ascii, false} -> string == String.downcase(string, :ascii)
      {:unicode, true} -> Regex.match?(~r/\A\p{Ll}+\z/u, string)
      {:ascii, true} -> Regex.match?(~r/\A[a-z]+\z/, string)
    end
  end

  defp case_options(opts) do
    strict = Keyword.get(opts, :strict, false)
    mode = Keyword.get(opts, :mode, :unicode)

    cond do
      not is_boolean(strict) ->
        raise(ArgumentError, ":strict must be a boolean")

      mode not in [:unicode, :ascii] ->
        raise(ArgumentError, ":mode must be :unicode or :ascii")

      true ->
        {mode, strict}
    end
  end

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
  @doc since: "3.0.0"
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
  @doc since: "3.0.0"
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
