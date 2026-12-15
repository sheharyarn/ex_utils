defmodule ExUtils.Modules do
  @moduledoc """
  Generic Elixir utility methods for modules themselves
  """

  @doc """
  Returns a String of the Module's name (without the Elixir namespace)

  ## Example

  ```elixir
  iex> ExUtils.Modules.name(SomeModule)
  "SomeModule"
  iex> ExUtils.Modules.name(Another.Module)
  "Another.Module"
  ```
  """
  @spec name(module()) :: String.t()
  def name(module) do
    module
    |> Module.split()
    |> Enum.join(".")
  end

  @doc """
  Returns a module's short name.

  By default, this returns the last part of a module's full namespace.

  ## Options

  - `:max_parts` - Maximum number of parts to return, starting from the end
    of the module's name. Defaults to `1`.

  ## Examples

  ```elixir
  iex> ExUtils.Modules.short_name(MyApp.Accounts.User)
  "User"
  iex> ExUtils.Modules.short_name(MyApp.Accounts.User, max_parts: 2)
  "Accounts.User"
  iex> ExUtils.Modules.short_name(MyApp.Accounts.User, max_parts: 5)
  "MyApp.Accounts.User"
  ```
  """
  @doc since: "Unreleased"
  @spec short_name(module(), Keyword.t()) :: String.t()
  def short_name(module, opts \\ []) do
    max_parts = Keyword.get(opts, :max_parts, 1)

    unless is_integer(max_parts) and max_parts > 0 do
      raise ArgumentError, ":max_parts must be a positive integer"
    end

    module
    |> Module.split()
    |> Enum.take(-max_parts)
    |> Enum.join(".")
  end

  @doc """
  Check if a module exists and is compiled

  ## Example

  ```elixir
  iex> ExUtils.Modules.exists?(Map)
  true
  iex> ExUtils.Modules.exists?(NonExistentModule)
  false
  ```
  """
  @spec exists?(module()) :: boolean()
  def exists?(module) do
    Code.ensure_loaded?(module)
  end

  @doc """
  Returns a Keyword List of all functions of a module.

  Calling this will return a `{:atom, arity}` keyword list
  of all the functions of that module.

  ## Example

  ```elixir
  iex> {:flatten, 1} in ExUtils.Modules.functions(List)
  true
  iex> {:unknown, 2} in ExUtils.Modules.functions(List)
  false
  ```
  """
  @spec functions(module()) :: Keyword.t()
  def functions(module) do
    module.__info__(:functions)
  end

  @doc """
  Checks if a Module exports a specific function.

  First argument must be a Module and the second argument can
  either be an `:atom` name of the function or a `{:atom, arity}`
  tuple.

  ## Example

  ```elixir
  iex> ExUtils.Modules.has_function?(Map, :keys)
  true
  iex> ExUtils.Modules.has_function?(Map, {:keys, 1})
  true
  iex> ExUtils.Modules.has_function?(Map, {:keys, 2})
  false
  ```
  """
  @spec has_function?(module(), atom() | {atom(), non_neg_integer()}) :: boolean()
  def has_function?(module, name) when is_atom(name) do
    module
    |> functions()
    |> Keyword.has_key?(name)
  end

  def has_function?(module, {name, arity}) when is_atom(name) and is_integer(arity) do
    :erlang.function_exported(module, name, arity)
  end
end
