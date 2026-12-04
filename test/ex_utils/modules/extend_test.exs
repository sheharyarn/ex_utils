defmodule ExUtils.Tests.Modules.Extend do
  use ExUnit.Case, async: false

  defmodule Original do
    def a, do: :a
    def b, do: :b
    def b(value), do: {:b, value}
    def c(left, right), do: {:c, left, right}
  end

  defmodule Extended do
    use ExUtils.Modules.Extend, from: Original

    def d, do: :d

    defoverridable b: 1

    def b(value) do
      {:overridden, value}
    end
  end

  defmodule Only do
    use ExUtils.Modules.Extend, from: Original, only: [b: 1, a: 0]
  end

  defmodule Except do
    use ExUtils.Modules.Extend, from: Original, except: [b: 1]
  end

  describe "__using__/1" do
    test "delegates the extended module's public functions" do
      assert Extended.a() == :a
      assert Extended.c(:left, :right) == {:c, :left, :right}
    end

    test "allows defining additional functions" do
      assert Extended.d() == :d
    end

    test "allows overriding delegated functions" do
      assert Original.b(:value) == {:b, :value}
      assert Extended.b(:value) == {:overridden, :value}
    end

    test "delegates only the requested function arities" do
      assert Only.a() == :a
      assert Only.b(:value) == {:b, :value}
      refute function_exported?(Only, :b, 0)
      refute function_exported?(Only, :c, 2)
    end

    test "excludes only the specified function arity" do
      assert Except.b() == :b
      refute function_exported?(Except, :b, 1)
    end

    test "raises when both selectors are passed" do
      extend_code =
        quote do
          use ExUtils.Modules.Extend, from: Original, only: [a: 0], except: [b: 1]
        end

      assert_raise ArgumentError, ":only and :except cannot be combined", fn ->
        Module.create(__MODULE__.ConflictingSelectors, extend_code, __ENV__)
      end
    end

    test "raises when a selector is not a keyword list of arities" do
      for option <- [:only, :except], selector <- [:functions, [:a], [a: -1]] do
        opts = [{:from, Original}, {option, selector}]

        extend_code =
          quote do
            use ExUtils.Modules.Extend, unquote(opts)
          end

        assert_raise ArgumentError,
                     "expected #{inspect(option)} to be a keyword list of function names and arities",
                     fn ->
                       Module.create(__MODULE__.InvalidSelector, extend_code, __ENV__)
                     end
      end
    end

    test "raises when the extended module does not exist" do
      extend_code =
        quote do
          use ExUtils.Modules.Extend, from: NonExistentModule
        end

      assert_raise ArgumentError, ~r/cannot extend unknown module/, fn ->
        Module.create(__MODULE__.FailingExtended, extend_code, __ENV__)
      end
    end
  end
end
