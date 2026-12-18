defmodule Util.Enum do
  @moduledoc """
  Utility functions for enums
  """

  @doc """
  Extends Enum.concat/2 to check for valid enums before using the `++/2` operator.

  ## Examples

    iex> Util.Enum.concat(nil, nil)
    []

    iex> Util.Enum.concat([], nil)
    []

    iex> Util.Enum.concat(nil, [])
    []

    iex> Util.Enum.concat([], [1])
    [1]

    iex> Util.Enum.concat([1], [])
    [1]

    iex> Util.Enum.concat([1], [2])
    [1, 2]
  """
  @spec concat(
          enum_one :: Enum.t(),
          enum_two :: Enum.t()
        ) :: Enum.t()
  def concat(nil, nil) do
    []
  end

  def concat(enum_one, nil) do
    enum_one
  end

  def concat(nil, enum_two) do
    enum_two
  end

  def concat(enum_one, []) do
    enum_one
  end

  def concat([], enum_two) do
    enum_two
  end

  def concat(enum_one, enum_two) do
    Enum.concat(enum_one, enum_two)
  end
end
