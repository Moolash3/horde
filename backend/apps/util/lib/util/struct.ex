defmodule Util.Struct do
  @moduledoc """
  Utility Functions for Structs
  """

  @doc """
  Returns the name of a Struct

  ## Examples

    iex> Util.Struct.name(DateTime.utc_now())
    "DateTime"

    iex> Util.Struct.name(%Protocol.UndefinedError{})
    "Protocol.UndefinedError"

    iex> Util.Struct.name(%{})
    nil

    iex> Util.Struct.name([])
    nil

    iex> Util.Struct.name(67)
    nil

    iex> Util.Struct.name(nil)
    nil

  """
  @spec name(struct()) :: String.t()
  def name(%struct{}) do
    struct
    |> Kernel.to_string()
    |> Module.split()
    |> Enum.join(".")
  end

  @spec name(term()) :: nil
  def name(_non_struct) do
    nil
  end
end
