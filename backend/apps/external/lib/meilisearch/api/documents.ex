defmodule External.Meilisearch.Api.Documents do
  @moduledoc """
  Functions to interact with Meilisearch documents
  """

  alias External.Meilisearch

  @doc """
  List documents under an index
  https://docs.meilisearch.com/reference/api/documents.html#get-documents
  """
  @spec list(index_uid :: String.t(), opts :: list()) :: External.Response.response()
  def list(index_uid, opts \\ []) do
    "/indexes/#{index_uid}/documents"
    |> Meilisearch.get([], opts)
  end

  @doc """
  List documents under an index with POST
  https://www.meilisearch.com/docs/reference/api/documents/list-documents-with-post
  """
  @spec list_post(index_uid :: String.t(), body :: map(), opts :: list()) ::
          External.Response.response()
  def list_post(index_uid, body, opts \\ []) do
    "/indexes/#{index_uid}/documents/fetch"
    |> Meilisearch.post(body, [], opts)
  end

  @doc """
  Get a document under an index by its primary key
  https://docs.meilisearch.com/reference/api/documents.html#get-document
  """
  @spec get(index_uid :: String.t(), document_id :: String.t(), opts :: list()) ::
          External.Response.response()
  def get(index_uid, document_id, opts \\ []) do
    "/indexes/#{index_uid}/documents/#{document_id}"
    |> Meilisearch.get([], opts)
  end

  @doc """
  Delete all documents under an index
  https://docs.meilisearch.com/reference/api/documents.html#delete-all-documents
  """
  @spec delete_all(index_uid :: String.t()) :: External.Response.response()
  def delete_all(index_uid) do
    "/indexes/#{index_uid}/documents"
    |> Meilisearch.delete([], [])
  end

  @spec delete_all(index_uid :: String.t(), opts :: list()) :: External.Response.response()
  def delete_all(index_uid, opts) do
    "/indexes/#{index_uid}/documents"
    |> Meilisearch.delete([], opts)
  end

  @doc """
  Delete all documents under an index
  https://docs.meilisearch.com/reference/api/documents.html#delete-one-document
  """
  @spec delete(index_uid :: String.t(), document_id :: String.t()) :: External.Response.response()
  def delete(index_uid, document_id) do
    "/indexes/#{index_uid}/documents/#{document_id}"
    |> Meilisearch.delete()
  end

  @doc """
  Delete all documents under an index by filter
  https://www.meilisearch.com/docs/reference/api/documents#delete-documents-by-filter

  Filter must be formatted properly: ie

  "fact_public_id = f159bd36-f2dd-4ec0-9f4a-83b7b124db08"

  See the filterable type documentation for more information
  """
  @spec delete_filter(index_uid :: String.t(), filter :: String.t() | list(), opts :: list()) ::
          External.Response.response()
  def delete_filter(index_uid, filter, opts \\ []) do
    body = %{filter: "#{filter}"}

    "/indexes/#{index_uid}/documents/delete"
    |> Meilisearch.post(body, [], opts)
  end

  @doc """
  Delete all documents under an index by batch
  https://docs.meilisearch.com/reference/api/documents.html#delete-documents-by-batch
  """
  @spec delete_batch(index_uid :: String.t(), list_of_documents :: list()) ::
          External.Response.response()
  def delete_batch(index_uid, list_of_documents) do
    "/indexes/#{index_uid}/documents/delete-batch"
    |> Meilisearch.post(list_of_documents)
  end

  @doc """
  Add or replace documents in an index
  https://docs.meilisearch.com/reference/api/documents.html#add-or-replace-documents
  """
  @spec add_or_replace(index_uid :: String.t(), docs :: list(), opts :: list()) ::
          External.Response.response()
  def add_or_replace(index_uid, docs, opts \\ [])

  def add_or_replace(index_uid, docs, opts) when is_list(docs) do
    "/indexes/#{index_uid}/documents"
    |> Meilisearch.post(docs, [], opts)
  end

  def add_or_replace(index_uid, doc, opts) do
    add_or_replace(index_uid, [doc], opts)
  end

  @doc """
  Adds or Updates documents under an index
  https://www.meilisearch.com/docs/reference/api/documents/add-or-update-documents
  """
  @spec add_or_update(index_uid :: String.t(), documents :: list(map()) | nil) ::
          External.Response.response()
  def add_or_update(_index_uid, nil), do: {:ok, nil}

  def add_or_update(index_uid, documents) do
    "/indexes/#{index_uid}/documents"
    |> Meilisearch.put(documents)
  end
end
