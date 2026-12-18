defmodule Util.DateTime do
  @moduledoc """
  Utility functions for datetimes
  """

  @doc """
  Returns the given datetime with the microsecond field truncated to the given precision (:microsecond, :millisecond or :second).
  If given :minute precision we floor minutes and add microsecond precision.

  ## Examples

    iex> Util.DateTime.truncate(~U[2026-02-23 20:27:40.792417Z], minute: 10)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.truncate(~U[2026-02-23 20:20:40.792417Z], :minute)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.truncate(~U[2026-02-23 20:20:40.792417Z], :second)
    ~U[2026-02-23 20:20:40Z]

    iex> Util.DateTime.truncate(~U[2026-02-23 20:20:40.792417Z], :millisecond)
    ~U[2026-02-23 20:20:40.792Z]

    iex> Util.DateTime.truncate(~U[2026-02-23 20:20:40.792417Z], :microsecond)
    ~U[2026-02-23 20:20:40.792417Z]
  """
  @spec truncate(
          datetime :: DateTime.t(),
          precision :: :microsecond | :millisecond | :second | :minute | Keyword.t()
        ) :: DateTime.t()
  def truncate(%DateTime{} = datetime, minute: minute) do
    datetime
    |> Map.merge(%{second: 0, microsecond: {0, 0}})
    |> round_time(minute, :minute)
  end

  def truncate(%DateTime{} = datetime, [{precision, _value}]) do
    DateTime.truncate(datetime, precision)
  end

  def truncate(%DateTime{} = datetime, :minute) do
    truncate(datetime, minute: 0)
  end

  def truncate(%DateTime{} = datetime, precision) do
    DateTime.truncate(datetime, precision)
  end

  defp round_time(datetime, 0, :minute), do: datetime

  defp round_time(datetime, value, :minute) do
    rounded = Kernel.floor(Kernel.floor(datetime.minute / value) * value)
    Map.put(datetime, :minute, rounded)
  end

  @doc """
  Converts unix, iso8601, and naive to datetime.

  ## Examples

    iex> Util.DateTime.to_datetime("2026-02-23T20:20:00Z", :iso)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.to_datetime(1771878000, :unix)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.to_datetime("1771878000", :unix)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.to_datetime(1432560368868569, :unix, precision: :microsecond)
    ~U[2015-05-25 13:26:08.868569Z]

    iex> Util.DateTime.to_datetime("1432560368868569", :unix, precision: :microsecond)
    ~U[2015-05-25 13:26:08.868569Z]

    iex> Util.DateTime.to_datetime(~N[2026-02-23 20:20:00], :naive)
    ~U[2026-02-23 20:20:00Z]

    iex> Util.DateTime.to_datetime(nil, :naive)
    nil
  """
  @spec to_datetime(value :: DateTime.t() | nil, type :: :iso | :unix | :naive, opts :: keyword()) ::
          DateTime.t() | {:error, :invalid} | nil
  def to_datetime(value, type, opts \\ Keyword.new())

  def to_datetime(nil, _type, _opts), do: nil

  def to_datetime(value, :iso, _opts) do
    value
    |> DateTime.from_iso8601()
    |> case do
      {:ok, datetime, _offest} -> datetime
      _ -> {:error, :invalid}
    end
  end

  def to_datetime(value, :unix, precision: precision) when is_integer(value) do
    value
    |> DateTime.from_unix(precision)
    |> case do
      {:ok, result} -> result
      _ -> {:error, :invalid}
    end
  end

  def to_datetime(value, :unix, precision: precision) do
    value
    |> String.to_integer()
    |> DateTime.from_unix(precision)
    |> case do
      {:ok, result} -> result
      _ -> {:error, :invalid}
    end
  end

  def to_datetime(value, :unix, _opts) when is_integer(value) do
    value
    |> DateTime.from_unix()
    |> case do
      {:ok, result} -> result
      _ -> {:error, :invalid}
    end
  end

  def to_datetime(value, :unix, _opts) do
    value
    |> String.to_integer()
    |> DateTime.from_unix()
    |> case do
      {:ok, result} -> result
      _ -> {:error, :invalid}
    end
  end

  def to_datetime(value, :naive, _opts) do
    value
    |> DateTime.from_naive("Etc/UTC")
    |> case do
      {:ok, result} -> result
      _ -> {:error, :invalid}
    end
  end
end
