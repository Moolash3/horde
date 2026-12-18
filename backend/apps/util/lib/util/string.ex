defmodule Util.String do
  @moduledoc """
  Utility Functions for Strings
  """

  @doc """
  Converts a String to an existing atom

  ## Examples

    iex> Util.String.to_existing_atom("to_existing_atom")
    :to_existing_atom

    iex> Util.String.to_existing_atom("Elixir.DateTime")
    DateTime

    iex> Util.String.to_existing_atom("atom_does_not_exist")
    nil

    iex> Util.String.to_existing_atom("")
    nil

    iex> Util.String.to_existing_atom(67)
    nil

    iex> Util.String.to_existing_atom(nil)
    nil

  """
  @spec to_existing_atom(String.t()) :: module() | atom() | nil
  def to_existing_atom(string) when is_binary(string) and byte_size(string) > 0 do
    try do
      String.to_existing_atom(string)
    rescue
      _ -> nil
    end
  end

  @spec to_existing_atom(term()) :: nil
  def to_existing_atom(_non_string) do
    nil
  end

  @doc """
  Converts a non string to a string or nil.

  ## Examples

    iex> Util.String.to_string("to_existing_atom")
    "to_existing_atom"

    iex> Util.String.to_string(11)
    "11"

    iex> Util.String.to_existing_atom(nil)
    nil
  """
  @spec to_string(value :: term() | nil) :: String.t() | nil
  def to_string(nil), do: nil

  def to_string(value) do
    Kernel.to_string(value)
  end
end
