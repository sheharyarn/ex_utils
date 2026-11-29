defmodule ExUtils do
  @moduledoc """
  Elixir utilities, helpers and shortcuts.
  """

  @doc """
  Extend and use `ExUtils` in your own modules.

  This is useful for when you want to use your own utility modules but use
  pre-built helpers where possible. This also allows you to override and
  customize behaviors according to your needs.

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
  """
  @doc since: "Unreleased"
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

    quote do
      use ExUtils.Modules.Extend, from: unquote(module)
    end
  end

  # Delegated Methods

  @deprecated "Use ExUtils.Modules.functions/1 instead"
  defdelegate methods(module), to: ExUtils.Modules, as: :functions

  @deprecated "Use ExUtils.Modules.functions/1 instead"
  defdelegate functions(module), to: ExUtils.Modules, as: :functions

  @deprecated "Use ExUtils.Modules.has_function?/2 instead"
  defdelegate has_method?(module, function), to: ExUtils.Modules, as: :has_function?
end
