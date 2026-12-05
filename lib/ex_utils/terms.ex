defmodule ExUtils.Terms do
  @moduledoc """
  Generic utilities for all Elixir terms
  """

  @default_blanks ExUtils.MixProject.application()[:env][:blanks]

  @doc """
  Checks if a value is blank.

  ## Options

  - `:blanks` - A list of literal values and `check: predicate` entries,
    where predicate is a 1-arity function for determining if the passed
    term is blank. Defaults to the `:blanks` ex_utils config
    (see [Global Configuration](#blank?/2-global-configuration) below).

  ## Examples

  ```elixir
  iex> blank?(nil)
  true
  iex> blank?("     ")
  true
  iex> blank?("Ada Lovelace")
  false
  iex> blank?(false)
  false
  iex> blank?(0, blanks: [nil, 0])
  true
  iex> blank?("---", blanks: [check: &(&1 =~ ~r/^-+$/)])
  true
  ```

  ## Global Configuration

  `:blanks` can also be configured globally for this function and all
  other utilities using this internally, by adding the following to
  your `config.exs`:

  ```elixir
  config :ex_utils,
    blanks: [nil, 0, false]
  ```

  When not set, this defaults to `#{inspect(@default_blanks)}`.
  """
  @spec blank?(any(), Keyword.t()) :: boolean()
  def blank?(term, opts \\ []) do
    blanks = Keyword.get_lazy(opts, :blanks, fn -> Application.fetch_env!(:ex_utils, :blanks) end)

    Enum.any?(blanks, fn
      {:check, predicate} when is_function(predicate, 1) -> predicate.(term) == true
      value -> value == term
    end)
  end

  @doc """
  Checks if a term is present.

  This is the opposite of `blank?/2`. See it for more details and
  configuration options.

  ## Examples

  ```elixir
  iex> present?("Hello")
  true
  iex> present?(nil)
  false
  iex> present?(0)
  true
  iex> present?(0, blanks: [nil, 0])
  false
  ```
  """
  @spec present?(any(), Keyword.t()) :: boolean()
  def present?(term, opts \\ []), do: not blank?(term, opts)

  @doc """
  Returns the term if present, otherwise `nil`.

  Imitates Ruby's `#presence` function.

  ## Options

  - `:blanks` - Blank values and predicates. See `blank?/2` for format,
     defaults, and global configuration.

  ## Examples

  ```elixir
  iex> presence("Hello")
  "Hello"
  iex> presence("")
  nil
  iex> presence("---", blanks: [check: &(&1 =~ ~r/^-+$/)])
  nil
  ```
  """
  @doc since: "3.0.0"
  @spec presence(any(), Keyword.t()) :: any()
  def presence(term, opts \\ []) do
    if present?(term, opts), do: term
  end

  @doc """
  Returns the first present term in a list, or `nil` if all are blank.

  ## Options

  - `:blanks` - Blank values and predicates. See `blank?/2` for format,
     defaults, and global configuration.

  ## Examples

  ```elixir
  iex> coalesce([nil, "", false, "Hello"])
  false
  iex> coalesce([nil, ""])
  nil
  iex> coalesce([false, 0, 1], blanks: [false, 0])
  1
  ```
  """
  @doc since: "3.0.0"
  @spec coalesce(list(), Keyword.t()) :: any()
  def coalesce(terms, opts \\ []) when is_list(terms) do
    Enum.find(terms, &present?(&1, opts))
  end

  @doc """
  Checks if the term is a struct as well as a map

  ## Example

  ```elixir
  iex> ExUtils.Terms.is_struct?(:atom)
  false
  iex> ExUtils.Terms.is_struct?(%{a: 1})
  false
  iex> ExUtils.Terms.is_struct?(%URI{})
  true
  ```
  """
  @spec is_struct?(any()) :: boolean()
  def is_struct?(term)
  def is_struct?(%{__struct__: _}), do: true
  def is_struct?(_), do: false

  @doc """
  Checks if the term is a plain map.

  Also see `ExUtils.Maps.pure?/1`.

  ## Example

  ```elixir
  iex> ExUtils.Terms.is_pure_map?(%{a: 1, b: 2})
  true
  iex> ExUtils.Terms.is_pure_map?(%URI{})
  false
  iex> ExUtils.Terms.is_pure_map?([a: 1])
  false
  ```
  """
  @spec is_pure_map?(any()) :: boolean()
  def is_pure_map?(term), do: is_map(term) and ExUtils.Maps.pure?(term)
end
