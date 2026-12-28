defmodule Horde.BookSeries.Repo.Okable do
  @moduledoc """
  Horde Book Series Repo

  All functions will return either

  {:ok, term()}
  or
  {:error, term()}
  """

  require Ecto.Query

  @type return() :: {:ok, Horde.BookSeries.t()} | {:error, 404}

  @spec get(id :: String.t()) :: return()
  def get(id) do
    case Ecto.UUID.cast(id) do
      {:ok, valid_id} ->
        Horde.BookSeries
        |> Ecto.Query.where([bs], bs.id == ^valid_id)
        |> okable()

      _ ->
        {:error, 404}
    end
  end

  defp okable(%Ecto.Query{} = query) do
    case Horde.Repo.one(query) do
      nil -> {:error, 404}
      %Horde.BookSeries{} = book -> {:ok, book}
    end
  end
end
