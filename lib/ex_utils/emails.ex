defmodule ExUtils.Emails do
  @moduledoc """
  Helpers for working with email addresses.
  """

  # WHATWG HTML email address syntax
  @local ~S"[a-z0-9.!#$%&'*+/=?^_`{|}~-]+"
  @label ~S"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
  @address "#{@local}@#{@label}(?:\\.#{@label})*"
  @email ~r/\A#{@address}\z/i
  @extract ~r/(?<![a-z0-9_@.-])#{@address}(?![a-z0-9_@-]|\.[a-z0-9.-])/i

  @doc """
  Returns the local part of a valid email address.

  If the input is not a valid email, returns `nil`.

  ## Examples

  ```elixir
  iex> username("grace@google.com")
  "grace"
  iex> username("Ada+Notes@EXAMPLE.COM")
  "ada+notes"
  iex> username("invalid")
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec username(String.t()) :: String.t() | nil
  def username(email) when is_binary(email) do
    case split_address(email) do
      [username, _] -> username
      nil -> nil
    end
  end

  @doc """
  Returns the domain of a valid email address.

  If the input is not a valid email, returns `nil`.

  ## Examples

  ```elixir
  iex> domain("grace@google.com")
  "google.com"
  iex> domain("Ada+Notes@Example.COM")
  "example.com"
  iex> domain("invalid")
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec domain(String.t()) :: String.t() | nil
  def domain(email) when is_binary(email) do
    case split_address(email) do
      [_, domain] -> domain
      nil -> nil
    end
  end

  @doc """
  Checks if a given string is a valid email address.

  This checks it against the [HTML email input syntax](https://html.spec.whatwg.org/multipage/input.html#e-mail-state-(type=email)).

  ## Examples

  ```elixir
  iex> valid?("ada+notes@EXAMPLE.COM")
  true
  iex> valid?("Ada <ada@example.com>")
  false
  ```
  """
  @doc since: "Unreleased"
  @spec valid?(String.t()) :: boolean()
  def valid?(email) when is_binary(email), do: Regex.match?(@email, email)

  @doc """
  Extracts all email addresses from a string and returns them in lowercase.

  ## Examples

  ```elixir
  iex> extract("Contact <ADA@EXAMPLE.COM> or Grace@Example.ORG.")
  ["ada@example.com", "grace@example.org"]
  ```
  """
  @doc since: "Unreleased"
  @spec extract(String.t()) :: [String.t()]
  def extract(text) when is_binary(text) do
    @extract
    |> Regex.scan(text, capture: :first)
    |> Enum.map(fn [email] -> String.downcase(email) end)
  end

  defp split_address(email) do
    if valid?(email), do: email |> String.downcase() |> String.split("@", parts: 2)
  end
end
