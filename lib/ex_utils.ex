defmodule ExUtils do
  @moduledoc """
  Elixir utilities, helpers and shortcuts.
  """

  @doc """
  Extend and use `ExUtils` in your own modules.

  This is useful for when you want to use your own utility modules but use
  pre-built helpers where possible. This also allows you to override and
  customize behaviors according to your needs.

  ## Options

  - `:for` - ExUtils namespaced modules to extend (required).
  - `:only` - A keyword list of function names and arities to export.
  - `:except` - A keyword list of function names and arities not to export.

  Passing both `:only` and `:except` together will raise an error.

  ## Examples

  To use this, call `use ExUtils, for: ...` with the module you want to
  extend. The passed name to `:for` should be one of the valid modules
  supported by ExUtils.

  ```elixir
  defmodule Utils.Maps do
    use ExUtils, for: Maps

    def empty?(map), do: map_size(map) == 0
  end
  ```

  Your module will now export both yours and ExUtils functions.

  ```elixir
  Utils.Maps.maybe_put(%{}, :name, "Ada") # => %{name: "Ada"}
  Utils.Maps.empty?(%{})                 # => true
  ```

  You may also optionally pass `:only` or `:except` to choose which functions
  to include from ExUtils:

  ```elixir
  defmodule Utils.Mixed do
    use ExUtils, for: Terms, only: [present?: 1]
    use ExUtils, for: Numbers, except: [trunc: 1]
  end
  ```
  Use either `:only` or `:except` with a keyword list of function names and
  arities, as in `ExUtils.Modules.Extend`.
  """
  @doc since: "2.0.0"
  defmacro __using__(opts) do
    target = Keyword.fetch!(opts, :for)
    expanded = Macro.expand(target, __CALLER__)

    module =
      case target do
        {:__aliases__, _, [root | _] = parts} when root not in [Elixir, :ExUtils] ->
          if Enum.all?(parts, &is_atom/1) and expanded == Module.concat(parts) do
            Module.concat([ExUtils | parts])
          else
            expanded
          end

        _ ->
          expanded
      end

    extend_opts = [from: module] ++ Keyword.take(opts, [:only, :except])

    quote do
      use ExUtils.Modules.Extend, unquote(extend_opts)
    end
  end
end
