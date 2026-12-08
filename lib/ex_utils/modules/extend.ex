defmodule ExUtils.Modules.Extend do
  @moduledoc """
  Extends a module by forwarding its public functions, macros and guards.
  """

  alias ExUtils.Modules

  @doc """
  Extend a module by delegating all of its functions, macros and guards.

  Forwards a module's public functions, macros, and guards to the caller.
  This is equivalnt to calling `defdelegate/2` for all public functions
  and redefining macros and guards in the caller function.

  To call the forwarded macros or guards from another module, `require`
  or `import` the extending module.

  ## Options

  - `:from` - The module to extend (required).
  - `:only` - A keyword list of names and arities to forward, such as `[get: 2]`.
  - `:except` - A keyword list of names and arities to skip, such as `[get: 3]`.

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

  You may optionally pass `:only` or `:except` to select functions, macros, and
  guards to delegate.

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

    macros = module.__info__(:macros)
    exports = select_exports(Modules.functions(module) ++ macros, opts)
    guards = if Enum.any?(exports, &(&1 in macros)), do: documented_guards(module), else: []

    Enum.map(exports, fn {name, arity} = export ->
      args = Macro.generate_arguments(arity, __MODULE__)
      delegate_to = Macro.escape({module, name, arity})

      if export in macros do
        call = {name, [], Enum.map(args, &{:unquote, [], [&1]})}
        body = {:quote, [], [[do: call]]}
        metadata = if export in guards, do: [guard: true], else: []

        quote do
          @doc [{:delegate_to, unquote(delegate_to)} | unquote(metadata)]
          defmacro unquote(name)(unquote_splicing(args)) do
            import Kernel, except: unquote([export]), warn: false
            import unquote(module), only: unquote([export]), warn: false
            unquote(body)
          end
        end
      else
        quote do
          @doc delegate_to: unquote(delegate_to)
          defdelegate unquote(name)(unquote_splicing(args)), to: unquote(module)
        end
      end
    end)
  end

  defp documented_guards(module) do
    case Code.fetch_docs(module) do
      {:docs_v1, _, _, _, _, _, docs} ->
        for {{:macro, name, arity}, _, _, _, %{guard: true}} <- docs, do: {name, arity}

      {:error, _} ->
        []
    end
  end

  defp select_exports(exports, opts) do
    case {Keyword.fetch(opts, :only), Keyword.fetch(opts, :except)} do
      {{:ok, _}, {:ok, _}} ->
        raise ArgumentError, ":only and :except cannot be combined"

      {{:ok, only}, :error} ->
        validate_selector!(:only, only)

        case Enum.reject(only, &(&1 in exports)) do
          [] -> Enum.filter(exports, &(&1 in only))
          missing -> raise ArgumentError, "cannot forward undefined or private functions or macros: #{inspect(missing)}"
        end

      {:error, {:ok, except}} ->
        validate_selector!(:except, except)
        exports -- except

      {:error, :error} ->
        exports
    end
  end

  defp validate_selector!(option, selector) do
    unless Keyword.keyword?(selector) and
             Enum.all?(selector, fn {_name, arity} -> is_integer(arity) and arity >= 0 end) do
      raise ArgumentError, "expected #{inspect(option)} to be a keyword list of names and arities"
    end
  end
end
