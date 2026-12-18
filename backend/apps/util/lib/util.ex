defmodule Util do
  @moduledoc """
  Utility Library for Elixir

  This app contains many functions that extend the functions in the Elixir
  standard library with useful conveniences.
  """

  @doc """
  Extracts a path from a nested structure

  Unlike the builtin Kernel.get_in, this function will:

  - safely handle non-access values
  - safely handle struct access
  - return the default when a non-traversable value is passed
  - try atom and string keys when possible on maps
  - support picking indexes out of Lists
  - support picking keys out of Keyword Lists
  - support picking indexes out of Tuples

  ## Examples

    iex> Util.get_in(%{hello: 1}, :hello)
    1

    iex> Util.get_in(%{hello: %{world: 1}}, [:hello, :world])
    1

    iex> Util.get_in(%{hello: %{"world" => 1}}, [:hello, :world])
    1

    iex> Util.get_in(%{hello: %{items: [%{world: 1}]}}, [:hello, :items, 0, :world])
    1

    iex> Util.get_in([1], 0)
    1

    iex> Util.get_in([hello: :world], :hello)
    :world

    iex> Util.get_in({:ok, 1}, 1)
    1

  """
  @spec get_in(data :: term(), path :: term()) :: term()
  def get_in(data, path) do
    get_in(data, path, nil)
  end

  @spec get_in(data :: term(), path :: term(), default :: term()) :: term()
  def get_in(data, path, default) when not is_list(path) do
    get_in(data, List.wrap(path), default)
  end

  @spec get_in(data :: term(), path :: list(term), default :: term()) :: term()
  def get_in(data, path, default) when is_list(path) do
    traverse(data, path, default)
  end

  defp traverse(data, [key | path], default) when is_map(data) do
    data = Util.Map.get(data, key, default)
    traverse(data, path, default)
  end

  defp traverse(data, [key | path], default) when is_list(data) and is_integer(key) do
    data = Enum.at(data, key)
    traverse(data, path, default)
  end

  defp traverse(data, [key | path], default) when is_list(data) and is_atom(key) do
    data = Keyword.get(data, key)
    traverse(data, path, default)
  end

  defp traverse(data, [_key | _path] = full_path, default) when is_tuple(data) do
    data = Tuple.to_list(data)
    traverse(data, full_path, default)
  end

  defp traverse(nil, path, default) when path == [] do
    default
  end

  defp traverse(value, path, _default) when path == [] do
    value
  end

  defp traverse(_data, _path, default) do
    default
  end
end
