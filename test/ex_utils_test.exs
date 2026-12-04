defmodule ExUtils.Tests do
  use ExUnit.Case, async: true

  defmodule Utils.Lists do
    use ExUtils, for: Lists

    def empty?(list), do: list == []
  end

  defmodule Qualified do
    use ExUtils, for: ExUtils.Lists
  end

  defmodule Aliased do
    alias ExUtils.Lists, as: ListHelpers

    use ExUtils, for: ListHelpers
  end

  defmodule Filtered do
    use ExUtils, for: Lists, except: [replace: 3]
  end

  defmodule Numeric do
    use ExUtils, for: Numbers, only: [is_positive: 1]
  end

  describe "__using__/1" do
    test "delegates functions from a module named relative to ExUtils" do
      assert Utils.Lists.compact([1, nil, 2]) == [1, 2]
      assert Utils.Lists.replace([%{id: 1}], %{id: 1, name: "Ada"}) == [%{id: 1, name: "Ada"}]
    end

    test "allows defining additional functions" do
      assert Utils.Lists.empty?([])
    end

    test "accepts a fully qualified module name" do
      assert Qualified.compact([1, nil, 2]) == [1, 2]
    end

    test "resolves aliases from the caller" do
      assert Aliased.compact([1, nil, 2]) == [1, 2]
    end

    test "forwards function selectors to the extension" do
      assert Filtered.compact([1, nil, 2]) == [1, 2]
      assert function_exported?(Filtered, :replace, 2)
      refute function_exported?(Filtered, :replace, 3)
    end

    test "forwards guards from an ExUtils module" do
      require Numeric

      assert match?(value when Numeric.is_positive(value), 1)
      refute macro_exported?(Numeric, :is_numeric, 1)
    end
  end
end
