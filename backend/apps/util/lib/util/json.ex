defmodule Util.JSON do
  @moduledoc """
  Utility Functions for JSON
  """

  @doc """
  Decodes a JSON string into a term with atom keys

  Equivalent to `Jason.decode(json, keys: :atoms)`.

  ## Examples

    iex> Util.JSON.decode_atoms(~s({"hello":1}))
    {:ok, %{hello: 1}}

    iex> Util.JSON.decode_atoms(~s({"hello":{"world":1}}))
    {:ok, %{hello: %{world: 1}}}

    iex> Util.JSON.decode_atoms(~s({"list":[{"item":1}]}))
    {:ok, %{list: [%{item: 1}]}}

    iex> Util.JSON.decode_atoms(~s({"hello":))
    {:error, {:unexpected_end, 9}}

    iex> Util.JSON.decode_atoms(~s({"hello":1}extra))
    {:error, {:trailing_content, "extra"}}

  """
  @spec decode_atoms(json :: binary()) :: {:ok, term()} | {:error, term()}
  def decode_atoms(json) when is_binary(json) do
    case JSON.decode(json, :ok, decoders()) do
      {result, :ok, rest} -> validate_rest(result, rest)
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Decodes a JSON string into a term with atom keys, raising on failure

  Equivalent to `Jason.decode!(json, keys: :atoms)`.

  ## Examples

    iex> Util.JSON.decode_atoms!(~s({"hello":1}))
    %{hello: 1}

    iex> Util.JSON.decode_atoms!(~s({"list":[{"item":1}]}))
    %{list: [%{item: 1}]}

  """
  @spec decode_atoms!(json :: binary()) :: term()
  def decode_atoms!(json) when is_binary(json) do
    case decode_atoms(json) do
      {:ok, result} -> result
      {:error, reason} -> raise ArgumentError, "invalid JSON: #{inspect(reason)}"
    end
  end

  @doc """
  Encodes a term to a JSON string without raising

  Equivalent to `Jason.encode/1`.

  ## Examples

    iex> Util.JSON.encode(%{hello: 1})
    {:ok, ~s({"hello":1})}

    iex> {:error, error} = Util.JSON.encode(%{hello: self()})
    iex> error.__struct__
    Protocol.UndefinedError

    iex> {:error, error} = Util.JSON.encode(%{hello: <<0xFF>>})
    iex> error.__struct__
    ErlangError

  """
  @spec encode(term :: term()) :: {:ok, binary()} | {:error, Exception.t()}
  def encode(term) do
    {:ok, JSON.encode!(term)}
  rescue
    error in [Protocol.UndefinedError, ErlangError] -> {:error, error}
  end

  @doc """
  Encodes a term to a JSON string, raising on failure.
  Options are ignored and compact JSON is produced.

  ## Examples

    iex> Util.JSON.encode!(%{hello: 1}, pretty: true)
    ~s({"hello":1})

  """
  @spec encode!(term :: term(), opts :: keyword()) :: binary()
  def encode!(term, _opts), do: JSON.encode!(term)

  @doc """
  Decodes a JSON string, returning `{:ok, term} | {:error, reason}`.

  Delegates to `JSON.decode/1` for the `Absinthe.Plug` `:json_codec` interface.
  """
  @spec decode(json :: binary()) :: {:ok, term()} | {:error, term()}
  defdelegate decode(json), to: JSON

  defp decoders do
    [
      object_push: fn key, value, acc -> [{String.to_atom(key), value} | acc] end,
      object_finish: fn acc, old -> {Map.new(acc), old} end
    ]
  end

  defp validate_rest(result, rest) do
    case String.trim(rest) do
      "" -> {:ok, result}
      trailing -> {:error, {:trailing_content, trailing}}
    end
  end
end
