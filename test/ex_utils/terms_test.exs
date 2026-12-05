defmodule ExUtils.Tests.Terms do
  use ExUnit.Case, async: true
  import ExUtils.Terms

  doctest ExUtils.Terms

  setup do
    [map: %{a: 1, b: 2, c: 3}, struct: %Person{name: "Ali", age: 23}]
  end

  describe "blank?/2" do
    test "returns true for blank values" do
      Enum.each([nil, "", " \t\n", [], %{}], fn value ->
        assert blank?(value)
      end)
    end

    test "returns false for present values" do
      Enum.each([0, 1, false, true, :atom, "Hello", "two words", [1], %{a: 1}, {:ok, 1}], fn value ->
        refute blank?(value)
      end)
    end

    test "accepts custom values and predicates" do
      opts = [blanks: [false, check: &is_integer/1]]

      assert blank?(false, opts)
      assert blank?(42, opts)
      refute blank?(nil, opts)
      refute blank?("two words", opts)
    end
  end

  describe "present?/2" do
    test "returns true for present values" do
      Enum.each([0, 1, false, true, :atom, "Hello", "two words", [1], %{a: 1}, {:ok, 1}], fn value ->
        assert present?(value)
      end)
    end

    test "returns false for blank values" do
      Enum.each([nil, "", " \t\n", [], %{}], fn value ->
        refute present?(value)
      end)
    end

    test "uses custom blank values" do
      refute present?(false, blanks: [false])
      assert present?("", blanks: [])
    end
  end

  describe "presence/2" do
    test "returns nil for blanks and preserves present values" do
      assert presence(" ") == nil
      assert presence(false) == false
      assert presence(0, blanks: [0]) == nil
    end
  end

  describe "coalesce/2" do
    test "returns the first present term from a list" do
      assert coalesce([nil, [], %{}, false, "next"]) == false
      assert coalesce([nil, "two words", "next"]) == "two words"
    end

    test "returns nil when no value is present" do
      assert coalesce([]) == nil
      assert coalesce([nil, "", %{}]) == nil
    end

    test "uses custom blank values" do
      assert coalesce([0, 1], blanks: [0]) == 1
      assert coalesce([[], "next"], blanks: []) == []
    end
  end

  describe "is_struct?/1" do
    test "returns true only for structs", context do
      assert is_struct?(context[:struct])
      refute is_struct?(context[:map])
    end
  end

  describe "is_pure_map?/1" do
    test "returns true only for maps", context do
      assert is_pure_map?(context[:map])
      refute is_pure_map?(context[:struct])
    end
  end
end
