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
  iex> username("ada+notes@example.com")
  "ada+notes"
  iex> username("invalid")
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec username(String.t() | nil) :: String.t() | nil
  def username(email) do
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
  iex> domain("ada+notes@example.com")
  "example.com"
  iex> domain("invalid")
  nil
  ```
  """
  @doc since: "Unreleased"
  @spec domain(String.t() | nil) :: String.t() | nil
  def domain(email) do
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
  iex> valid?("ada+notes@example.com")
  true
  iex> valid?("Ada <ada@example.com>")
  false
  ```
  """
  @doc since: "Unreleased"
  @spec valid?(String.t() | nil) :: boolean()
  def valid?(nil), do: false
  def valid?(email) when is_binary(email), do: Regex.match?(@email, email)

  @doc """
  Extracts all email addresses from a given string.

  ## Examples

  ```elixir
  iex> extract("Contact <ada@example.com> or grace@example.org.")
  ["ada@example.com", "grace@example.org"]
  ```
  """
  @doc since: "Unreleased"
  @spec extract(String.t()) :: [String.t()]
  def extract(text) when is_binary(text) do
    @extract |> Regex.scan(text, capture: :first) |> List.flatten()
  end

  defp split_address(email) do
    if valid?(email), do: String.split(email, "@", parts: 2)
  end
end
