defmodule ExUtils.Tests.Emails do
  use ExUnit.Case, async: true
  import ExUtils.Emails

  doctest ExUtils.Emails

  describe "username/1" do
    test "returns the local part in lowercase or nil for an invalid address" do
      assert username("Ada+Notes@Example.com") == "ada+notes"
      assert username("missing-domain@") == nil
      assert username("ada@localhost") == nil
    end
  end

  describe "domain/1" do
    test "returns the domain in lowercase or nil for an invalid address" do
      assert domain("ADA@SUB.EXAMPLE.COM") == "sub.example.com"
      assert domain("invalid") == nil
      assert domain("ada@example") == nil
    end
  end

  describe "valid?/1" do
    test "recognizes HTML email address syntax with a dotted domain" do
      assert valid?("ADA+NOTES@SUB.EXAMPLE.COM")
      assert valid?("Ada@Example.com")
      assert valid?("test_aaa.bbb@gmail.com")
      refute valid?("ada@example")
      refute valid?("ada@localhost")
      refute valid?("ada@example.")
      refute valid?("ada@-example.com")
      refute valid?("ada@example..com")
      refute valid?("ada@example.com\n")
    end
  end

  describe "normalize/1" do
    test "trims surrounding whitespace and converts the address to lowercase" do
      assert normalize("\tAda+Notes@Example.COM\n") == "ada+notes@example.com"
    end
  end

  describe "extract/1" do
    test "extracts lowercase addresses in order without surrounding punctuation" do
      assert extract("<ADA@EXAMPLE.COM>; Grace+Notes@Example.ORG.") ==
               ["ada@example.com", "grace+notes@example.org"]
    end

    test "ignores malformed addresses" do
      assert extract("broken@example..com and bad@-example.com") == []
    end

    test "ignores addresses with single-label domains" do
      assert extract("ada@localhost, grace@EXAMPLE and ops@EXAMPLE.COM.") == ["ops@example.com"]
    end
  end
end
