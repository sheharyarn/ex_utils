defmodule ExUtils.Tests.Names do
  use ExUnit.Case, async: true
  import ExUtils.Names

  doctest ExUtils.Names

  describe "parts/2" do
    test "splits on whitespace and keeps the remaining words together" do
      assert parts("  Ada\tByron   Lovelace ") == ["Ada", "Byron Lovelace"]
      assert parts("Ada Byron Lovelace", count: 3) == ["Ada", "Byron", "Lovelace"]
    end

    test "pads missing parts with nil" do
      assert parts("") == [nil, nil]
      assert parts("Ada", count: 3) == ["Ada", nil, nil]
      assert parts("Ada Byron Lovelace", count: 4) == ["Ada", "Byron", nil, "Lovelace"]
    end

    test "raises when the count is less than two" do
      assert_raise ArgumentError, fn -> parts("Ada", count: 1) end
    end
  end

  describe "first_name/1" do
    test "returns the first word when present" do
      assert first_name(" Ada Byron Lovelace ") == "Ada"
      assert first_name(" ") == nil
    end
  end

  describe "last_name/1" do
    test "returns the last word of a multiword name" do
      assert last_name("Ada Byron Lovelace") == "Lovelace"
      assert last_name("Ada") == nil
    end
  end
end
