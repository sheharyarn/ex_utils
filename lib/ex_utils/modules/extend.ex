defmodule ExUtils.Modules.Extend do
  @moduledoc """
  Allows extending a module by delegating its public functions.
  """

  alias ExUtils.Modules

  @doc """
  Extend a module by delegating all of its functions.

  For a given module, delegate all of that module's functions in the
  caller module. By default, this is equivalent to calling
  `Kernel.defdelegate/2` for every public function of that module
  (when not using the additional options below).

  ## Options

  - `:from` - The module to extend (required).
  - `:only` - A keyword list of function names and arities to delegate, such as
    `[get: 2]`.
  - `:except` - A keyword list of function names and arities to skip, such as
    `[get: 3]`.

  Passing both `:only` and `:except` together will raise an error.

  ## Examples

  Imagine you want to duplicate Elixir's built-in Map module
  but with additional functions or to override behaviors.

  ```elixir
  defmodule MyMap do
    use ExUtils.Modules.Extend, from: Map

    # Add a new function
    def empty, do: %{}

    # Override existing function
    defoverridable equal?: 2
    def equal?(left, right) do
      # add custom equality check here
    end
  end
  ```

  With this, you can call your new functions `MyMap.empty()` and
  `MyMap.equal?(m1, m2)` but also all other `Map` functions, such
  as `MyMap.get/2`, `MyMap.drop/2`, etc.

  You may also optionally pass `:only` or `:except` to choose which functions
  to delegate:

  ```elixir
  defmodule MyList do
    use ExUtils.Modules.Extend, from: List, only: [first: 1, last: 1]
  end
  ```
  """
  defmacro __using__(opts) do
    opts = Macro.expand_literals(opts, __CALLER__)
    module = Keyword.fetch!(opts, :from)

    if !Modules.exists?(module) do
      raise(ArgumentError, "cannot extend unknown module: #{inspect(module)}")
    end

    functions =
      module
      |> Modules.functions()
      |> select_functions(opts)

    Enum.map(functions, fn {name, arity} ->
      args = Enum.map(1..arity//1, &{:"arg#{&1}", [], __MODULE__})

      quote do
        defdelegate unquote(name)(unquote_splicing(args)), to: unquote(module)
      end
    end)
  end

  defp select_functions(functions, opts) do
    case {Keyword.fetch(opts, :only), Keyword.fetch(opts, :except)} do
      {{:ok, _}, {:ok, _}} ->
        raise ArgumentError, ":only and :except cannot be combined"

      {{:ok, only}, :error} ->
        validate_selector!(:only, only)

        case Enum.reject(only, &(&1 in functions)) do
          [] -> Enum.filter(functions, &(&1 in only))
          missing -> raise ArgumentError, "cannot delegate undefined or private functions: #{inspect(missing)}"
        end

      {:error, {:ok, except}} ->
        validate_selector!(:except, except)
        functions -- except

      {:error, :error} ->
        functions
    end
  end

  defp validate_selector!(option, selector) do
    unless Keyword.keyword?(selector) and
             Enum.all?(selector, fn {_name, arity} -> is_integer(arity) and arity >= 0 end) do
      raise ArgumentError, "expected #{inspect(option)} to be a keyword list of function names and arities"
    end
  end
end
