defmodule ExUtils.Emails do
  @moduledoc """
  Helpers for working with email addresses.
  """

  @local ~S"[a-z0-9.!#$%&'*+/=?^_`{|}~-]+"
  @label ~S"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
  @address "#{@local}@#{@label}(?:\\.#{@label})*"
  @email ~r/\A#{@address}\z/i
  @extract ~r/(?<![a-z0-9_@.-])#{@address}(?![a-z0-9_@-]|\.[a-z0-9.-])/i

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
end
