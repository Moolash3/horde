defmodule Util.Decimal do
  @moduledoc """
  Utility functions for decimals
  """

  require Decimal

  @type decimal() :: Decimal.decimal()
  @type decimal_list() :: list(Decimal.decimal())

  @doc """
  Extends Decimal.compare/2.

  ## Examples

    iex> Util.Decimal.compare("1.0", 1)
    :eq

    iex> Util.Decimal.compare(2, "1")
    :gt

    iex> Util.Decimal.compare(1, "2.0")
    :lt
  """
  @spec compare(
          number_one :: decimal(),
          number_two :: decimal()
        ) :: :lt | :eq | :gt
  def compare(number_one, number_two) do
    Decimal.compare(number_one, number_two)
  end

  @doc """
  Sums a list of decimals

  ## Examples

    iex> Util.Decimal.sum(["1.0"])
    Decimal.new("1.00")

    iex> Util.Decimal.sum([1, "1", nil])
    Decimal.new("2.00")

    iex> Util.Decimal.sum([])
    Decimal.new("0.00")
  """
  @spec sum(list :: decimal_list()) :: Decimal.t()
  def sum([]), do: Decimal.new("0.00")

  def sum(list) when is_list(list) do
    Enum.reduce(list, Decimal.new("0.00"), fn v, acc ->
      case v do
        nil -> acc
        v when Decimal.is_decimal(v) -> Decimal.add(acc, v)
        v when is_integer(v) -> Decimal.add(acc, Decimal.new(v))
        v when is_binary(v) -> Decimal.add(acc, Decimal.new(v))
      end
    end)
  end

  @doc """
  Sorts Decimals.

  ## Examples

    iex> Util.Decimal.sort_by([Decimal.new("1.123"), Decimal.new("0.123")], & &1, :asc)
    [Decimal.new("0.123"), Decimal.new("1.123")]

    iex> Util.Decimal.sort_by([Decimal.new("0.123"), Decimal.new("1.123")], & &1, :desc)
    [Decimal.new("1.123"), Decimal.new("0.123")]

    iex> Util.Decimal.sort_by([%{value: Decimal.new("1.123")}, %{value: Decimal.new("0.123")}], & &1.value, :asc)
    [%{value: Decimal.new("0.123")}, %{value: Decimal.new("1.123")}]

    iex> Util.Decimal.sort_by([%{value: Decimal.new("0.123")}, %{value: Decimal.new("1.123")}], & &1.value, :desc)
    [%{value: Decimal.new("1.123")}, %{value: Decimal.new("0.123")}]
  """
  @spec sort_by(
          list :: list(decimal()) | list(map()),
          mapper :: (Enum.element() -> term()),
          sorter :: :asc | :desc
        ) :: list(decimal())
  def sort_by(list, mapper, sorter) do
    Enum.sort_by(list, mapper, {sorter, Decimal})
  end

  @doc """
  Converts strings, floats, and ints to decimals.

  ## Examples

    iex> Util.Decimal.to_decimal("1.123")
    Decimal.new("1.123")

    iex> Util.Decimal.to_decimal(1.12)
    Decimal.new("1.12")

    iex> Util.Decimal.to_decimal(1)
    Decimal.new("1")
  """
  @spec to_decimal(value :: String.t() | pos_integer() | float()) :: decimal()
  def to_decimal(value) when is_integer(value) do
    Decimal.new(value)
  end

  def to_decimal(value) when is_float(value) do
    value
    |> Decimal.from_float()
    |> Decimal.round(2)
  end

  def to_decimal(value) when is_binary(value) and byte_size(value) > 0 do
    Decimal.new(value)
  end
end
