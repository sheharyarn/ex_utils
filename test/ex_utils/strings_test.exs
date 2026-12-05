defmodule ExUtils.Tests.Strings do
  use ExUnit.Case, async: true
  import ExUtils.Strings

  doctest ExUtils.Strings

  describe "trim/1" do
    test "trims whitespace and preserves nil" do
      assert trim(" \t hello \n") == "hello"
      assert trim(nil) == nil
    end
  end

  describe "truncate/3" do
    test "preserves strings within the limit" do
      assert truncate("hey ", 4) == "hey "
    end

    test "counts graphemes and trims the prefix before adding the suffix" do
      assert truncate("👩‍💻 works", 3) == "👩‍💻…"
      assert truncate("hello there", 8, suffix: "...") == "hello..."
      assert truncate("hello there", 8, suffix: nil) == "hello th"
    end

    test "clips a suffix that is longer than the limit" do
      assert truncate("hello", 2, suffix: "...") == ".."
      assert truncate("hello", 0) == ""
    end
  end
end
