defmodule External.Meilisearch.Api.Indexes do
  @moduledoc """
  Functions to interact with Meilisearch indexes

  https://docs.meilisearch.com/reference/api/indexes.html
  """

  alias External.Meilisearch

  @doc """
  Get list of indexes
  https://docs.meilisearch.com/reference/api/indexes.html
  """
  @spec list() :: External.Response.response()
  def list() do
    "/indexes"
    |> Meilisearch.get()
  end

  @doc """
  Get an index
  https://docs.meilisearch.com/reference/api/indexes.html#get-one-index
  """
  @spec get(uid :: String.t()) :: External.Response.response()
  def get(uid) do
    "/indexes/#{uid}"
    |> Meilisearch.get()
  end

  @doc """
  Create an index
  https://docs.meilisearch.com/reference/api/indexes.html#create-an-index
  """
  @spec create(uid :: String.t(), opts :: list()) :: External.Response.response()
  def create(uid, opts \\ []) do
    body = %{
      uid: uid,
      primaryKey: Keyword.get(opts, :primary_key)
    }

    "/indexes"
    |> Meilisearch.post(body, [], opts)
  end

  @doc """
  Update an index
  https://docs.meilisearch.com/reference/api/indexes.html#update-an-index
  """
  @spec update(uid :: String.t(), opts :: list()) :: External.Response.response()
  def update(uid, opts \\ []) do
    with {:ok, primary_key} <- Keyword.fetch(opts, :primary_key),
         body <- %{primaryKey: primary_key} do
      "/indexes/#{uid}"
      |> Meilisearch.patch(body)
    else
      _ -> {:error, "primary_key is required"}
    end
  end

  @doc """
  Delete an index
  https://docs.meilisearch.com/reference/api/indexes.html#delete-an-index
  """
  @spec delete(uid :: String.t(), opts :: list()) :: External.Response.response()
  def delete(uid, opts \\ []) do
    "/indexes/#{uid}"
    |> Meilisearch.delete([], opts)
  end
end
