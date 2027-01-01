defmodule Search do
  @moduledoc """
  Documentation for Search.
  """

  @spec index_with_prefix(index :: Search.Indexes.index()) :: String.t()
  def index_with_prefix(index) do
    case Application.get_env(:search, :index_prefix) do
      nil -> Atom.to_string(index)
      "" -> Atom.to_string(index)
      prefix -> "#{Atom.to_string(prefix)}#{index}"
    end
  end
end
