defmodule Api.Graphql.Repo do
  @moduledoc """
  Helpers for Horde.Repo for api
  """

  @doc """
  Voltix.Repo.one() that oks/errors
  """
  @spec one(query :: Ecto.Query.t()) :: {:ok, struct()} | {:error, 404}
  def one(%Ecto.Query{} = query) do
    case Horde.Repo.one(query) do
      %_{} = struct ->
        {:ok, struct}

      nil ->
        {:error, 404}
    end
  end

  @type transaction_result() ::
          {:ok, map()}
          | {:ok, tuple()}
          | {:error, String.t()}
          | {:error, [[key: atom(), message: String.t()]]}
  @spec transaction(multi :: Ecto.Multi.t()) :: transaction_result()
  def transaction(%Ecto.Multi{} = multi) do
    multi
    |> Horde.Repo.transact()
    |> handle_transaction_result()
  end

  defp handle_transaction_result({:ok, result_set})
       when is_map(result_set) and map_size(result_set) == 1 do
    [key] = Map.keys(result_set)
    {:ok, Map.get(result_set, key)}
  end

  defp handle_transaction_result({:ok, result_set}) when is_map(result_set) do
    {:ok, result_set}
  end

  defp handle_transaction_result({:error, {_failed_operation, _}, failed_value, _changes_so_far}) do
    {:error, failed_value}
  end

  defp handle_transaction_result({:error, _failed_operation, failed_value, _changes_so_far}) do
    {:error, failed_value}
  end
end
