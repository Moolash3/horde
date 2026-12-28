defmodule Horde.Author.Repo.Okable do
  @moduledoc """
  Horde Author Repo

  All functions will return either

  {:ok, term()}
  or
  {:error, term()}
  """

  require Ecto.Query

  @type return() :: {:ok, Horde.Author.t()} | {:error, 404}

  @spec get(id :: String.t()) :: return()
  def get(id) do
    case Ecto.UUID.cast(id) do
      {:ok, valid_id} ->
        Horde.Author
        |> Ecto.Query.where([a], a.id == ^valid_id)
        |> okable()

      _ ->
        {:error, 404}
    end
  end

  defp okable(%Ecto.Query{} = query) do
    case Horde.Repo.one(query) do
      nil -> {:error, 404}
      %Horde.Author{} = book -> {:ok, book}
    end
  end
end
