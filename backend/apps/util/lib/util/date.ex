defmodule Util.Date do
  @moduledoc """
  Utility functions for dates
  """

  @doc """
  Extends Date.compare/2 to allow any date struct (Date, DateTime, NaiveDateTime)

  ## Examples

    iex> Util.Date.compare(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-23 20:20:40.792417Z])
    :eq

    iex> Util.Date.compare(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-22 20:20:40.792417Z])
    :gt

    iex> Util.Date.compare(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-24 20:20:40.792417Z])
    :lt

    iex> Util.Date.compare(~D[2026-02-23], ~U[2026-02-23 20:20:40.792417Z])
    :eq

    iex> Util.Date.compare(~U[2026-02-23 20:20:40.792417Z], ~D[2026-02-22])
    :gt

    iex> Util.Date.compare(~D[2026-02-23], ~U[2026-02-24 20:20:40.792417Z])
    :lt

    iex> Util.Date.compare(~N[2026-02-23 12:34:56], ~U[2026-02-23 20:20:40.792417Z])
    :eq

    iex> Util.Date.compare(~U[2026-02-23 20:20:40.792417Z], ~N[2026-02-22 12:34:56])
    :gt

    iex> Util.Date.compare(~N[2026-02-23 12:34:56], ~U[2026-02-24 20:20:40.792417Z])
    :lt

    iex> Util.Date.compare(~D[2026-02-23], ~D[2026-02-23])
    :eq

    iex> Util.Date.compare(~N[2026-02-23 12:34:56], ~N[2026-02-23 12:34:56])
    :eq
  """
  @spec compare(
          date_one :: Calendar.date() | DateTime.t() | NaiveDateTime.t(),
          date_two :: Calendar.date() | DateTime.t() | NaiveDateTime.t()
        ) :: :lt | :eq | :gt
  def compare(%NaiveDateTime{} = date_one, %NaiveDateTime{} = date_two) do
    compare(NaiveDateTime.to_date(date_one), NaiveDateTime.to_date(date_two))
  end

  def compare(%NaiveDateTime{} = date_one, %Date{} = date_two) do
    compare(NaiveDateTime.to_date(date_one), date_two)
  end

  def compare(%Date{} = date_one, %NaiveDateTime{} = date_two) do
    compare(date_one, NaiveDateTime.to_date(date_two))
  end

  def compare(%DateTime{} = date_one, %DateTime{} = date_two) do
    compare(DateTime.to_date(date_one), DateTime.to_date(date_two))
  end

  def compare(%DateTime{} = date_one, %Date{} = date_two) do
    compare(DateTime.to_date(date_one), date_two)
  end

  def compare(%Date{} = date_one, %DateTime{} = date_two) do
    compare(date_one, DateTime.to_date(date_two))
  end

  def compare(date_one, date_two) do
    Date.compare(date_one, date_two)
  end

  @doc """
  Returns true if both dates are on the same day otherwise returns false.

  ## Examples

    iex> Util.Date.equal?(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-23 20:20:40.792417Z])
    true

    iex> Util.Date.equal?(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-22 20:20:40.792417Z])
    false

    iex> Util.Date.equal?(~U[2026-02-23 20:20:40.792417Z], ~U[2026-02-24 20:20:40.792417Z])
    false

    iex> Util.Date.equal?(~D[2026-02-23], ~U[2026-02-23 20:20:40.792417Z])
    true

    iex> Util.Date.equal?(~U[2026-02-23 20:20:40.792417Z], ~D[2026-02-22])
    false

    iex> Util.Date.equal?(~D[2026-02-23], ~U[2026-02-24 20:20:40.792417Z])
    false

    iex> Util.Date.equal?(~N[2026-02-23 12:34:56], ~U[2026-02-23 20:20:40.792417Z])
    true

    iex> Util.Date.equal?(~U[2026-02-23 20:20:40.792417Z], ~N[2026-02-22 12:34:56])
    false

    iex> Util.Date.equal?(~N[2026-02-23 12:34:56], ~U[2026-02-24 20:20:40.792417Z])
    false

    iex> Util.Date.equal?(~D[2026-02-23], ~D[2026-02-23])
    true

    iex> Util.Date.equal?(~N[2026-02-23 12:34:56], ~N[2026-02-23 12:34:56])
    true
  """
  @spec equal?(
          date_one :: Calendar.date() | DateTime.t() | NaiveDateTime.t(),
          date_two :: Calendar.date() | DateTime.t() | NaiveDateTime.t()
        ) :: boolean()
  def equal?(date_one, date_two) do
    case compare(date_one, date_two) do
      :eq -> true
      _ -> false
    end
  end
end
