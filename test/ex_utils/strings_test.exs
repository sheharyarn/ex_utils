defmodule ExUtils.Tests.Strings do
  use ExUnit.Case, async: true
  import ExUtils.Strings

  doctest ExUtils.Strings

  describe "blank?/1" do
    test "returns true for nil, empty strings, and whitespace-only strings" do
      assert blank?(nil)
      assert blank?("")
      assert blank?(" \t\n")
      assert blank?("\u00A0")
    end

    test "returns false for strings with non-whitespace characters" do
      refute blank?(" two words ")
    end
  end

  describe "present?/1" do
    test "returns true for strings with non-whitespace characters" do
      assert present?(" two words ")
    end

    test "returns false for nil, empty strings, and whitespace-only strings" do
      refute present?(nil)
      refute present?("")
      refute present?(" \t\n")
      refute present?("\u00A0")
    end
  end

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
