defmodule Util.Float do
  @moduledoc """
  Utility functions for floats
  """

  @doc """
  Converts a value to a float.

  ## Examples

    iex> Util.Float.to_float("1.0")
    1.0

    iex> Util.Float.to_float(1)
    1.0

    iex> Util.Float.to_float(1.0)
    1.0
  """
  @spec to_float(value :: String.t() | integer()) :: float()
  def to_float(value) do
    value
    |> Kernel.to_string()
    |> Float.parse()
    |> elem(0)
  end
end
