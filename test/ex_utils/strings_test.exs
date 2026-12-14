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

  describe "uppercase?/2" do
    test "checks Unicode letters by default" do
      assert uppercase?("É", mode: :unicode)
      assert uppercase?("É", mode: :unicode, strict: true)
      assert uppercase?("É")
    end

    test "returns true for uppercase letters mixed with numbers and punctuation" do
      assert uppercase?("ÉCOLE 42!")
    end

    test "returns false for lowercase and mixed-case strings" do
      refute uppercase?("école")
      refute uppercase?("École")
    end

    test "accepts strings without cased characters unless strict mode is enabled" do
      for string <- ["", "123", " 42! ", "東京"] do
        assert uppercase?(string)
        assert uppercase?(string, mode: :ascii)
        refute uppercase?(string, strict: true)
        refute uppercase?(string, mode: :ascii, strict: true)
      end
    end

    test "checks only ASCII letters in ASCII mode" do
      refute uppercase?("ABCé")
      assert uppercase?("ABCé", mode: :ascii)
      assert uppercase?("É", mode: :ascii)
    end

    test "requires every character to be an uppercase letter in strict mode" do
      assert uppercase?("ÉABC", strict: true)
      refute uppercase?("ABC 42", strict: true)
    end

    test "accepts only uppercase ASCII letters in strict ASCII mode" do
      assert uppercase?("ABC", mode: :ascii, strict: true)
      refute uppercase?("ÉABC", mode: :ascii, strict: true)
      refute uppercase?("ABC!", mode: :ascii, strict: true)
    end

    test "raises for invalid options" do
      assert_raise ArgumentError, fn -> uppercase?("ABC", mode: :unknown) end
      assert_raise ArgumentError, fn -> uppercase?("ABC", strict: :invalid) end
    end
  end

  describe "lowercase?/2" do
    test "checks Unicode letters by default" do
      assert lowercase?("é", mode: :unicode)
      assert lowercase?("é", mode: :unicode, strict: true)
      assert lowercase?("é")
    end

    test "returns true for lowercase letters mixed with numbers and punctuation" do
      assert lowercase?("école 42!")
    end

    test "returns false for uppercase and mixed-case strings" do
      refute lowercase?("ÉCOLE")
      refute lowercase?("École")
    end

    test "accepts strings without cased characters unless strict mode is enabled" do
      for string <- ["", "123", " 42! ", "東京"] do
        assert lowercase?(string)
        assert lowercase?(string, mode: :ascii)
        refute lowercase?(string, strict: true)
        refute lowercase?(string, mode: :ascii, strict: true)
      end
    end

    test "checks only ASCII letters in ASCII mode" do
      refute lowercase?("abcÉ")
      assert lowercase?("abcÉ", mode: :ascii)
      assert lowercase?("é", mode: :ascii)
    end

    test "requires every character to be a lowercase letter in strict mode" do
      assert lowercase?("éabc", strict: true)
      refute lowercase?("abc 42", strict: true)
    end

    test "accepts only lowercase ASCII letters in strict ASCII mode" do
      assert lowercase?("abc", mode: :ascii, strict: true)
      refute lowercase?("éabc", mode: :ascii, strict: true)
      refute lowercase?("abc!", mode: :ascii, strict: true)
    end

    test "raises for invalid options" do
      assert_raise ArgumentError, fn -> lowercase?("abc", mode: :unknown) end
      assert_raise ArgumentError, fn -> lowercase?("abc", strict: :invalid) end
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
