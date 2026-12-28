defmodule Horde.BookEdition.Repo.Okable do
  @moduledoc """
  Horde Book Edition Repo

  All functions will return either

  {:ok, term()}
  or
  {:error, term()}
  """

  require Ecto.Query

  @type return() :: {:ok, Horde.BookEdition.t()} | {:error, 404}

  @spec get(id :: String.t()) :: return()
  def get(id) do
    case Ecto.UUID.cast(id) do
      {:ok, valid_id} ->
        Horde.BookEdition
        |> Ecto.Query.where([b], b.id == ^valid_id)
        |> okable()

      _ ->
        {:error, 404}
    end
  end

  @spec get_public(id :: String.t()) :: return()
  def get_public(id) do
    case Ecto.UUID.cast(id) do
      {:ok, valid_id} ->
        Horde.BookEdition
        |> Ecto.Query.where([b], b.id == ^valid_id)
        |> Ecto.Query.where([b], b.hidden == false)
        |> okable()

      _ ->
        {:error, 404}
    end
  end

  defp okable(%Ecto.Query{} = query) do
    case Horde.Repo.one(query) do
      nil -> {:error, 404}
      %Horde.BookEdition{} = book -> {:ok, book}
    end
  end
end
