defmodule Util.Map do
  @moduledoc """
  Utility Functions for Maps
  """

  @doc """
  Gets a Map key with a default value

  Unlike the builtin Map.get, this function will:

  - safely handle non-map values
  - safely handle struct access
  - try atom and string keys when possible
  - returning the default when the Map has the key, but it is nil

  ## Examples

    iex> Util.Map.get(%{}, :hello)
    nil

    iex> Util.Map.get(1, :hello)
    nil

    iex> Util.Map.get(%{hello: 1}, :hello)
    1

    iex> Util.Map.get(%{"hello" => 1}, :hello)
    1

    iex> Util.Map.get(%{hello: nil}, :hello, 4)
    4

    iex> Util.Map.get(%{"hello" => nil}, :hello, 4)
    4

  """
  @spec get(map :: term(), key :: term()) :: term()
  def get(map, key) do
    get(map, key, nil)
  end

  @spec get(map :: map(), key :: term(), default :: term()) :: term()
  def get(map, key, default) when is_non_struct_map(map) do
    case Map.fetch(map, key) do
      {:ok, nil} -> try_as_string(map, key, default)
      {:ok, value} -> value
      :error -> try_as_string(map, key, default)
    end
  end

  @spec get(struct :: struct(), key :: :__struct__, default :: term()) :: atom()
  def get(%module{} = struct, :__struct__, _default) when is_struct(struct) do
    module
  end

  @spec get(struct :: struct(), key :: term(), default :: term()) :: term()
  def get(struct, key, default) when is_struct(struct) do
    get(Map.from_struct(struct), key, default)
  end

  @spec get(non_map :: term(), key :: term(), default :: term()) :: term()
  def get(_non_map, _key, default) do
    default
  end

  defp try_as_string(map, key, fallback) when is_map(map) and is_atom(key) do
    get(map, Kernel.to_string(key), fallback)
  end

  defp try_as_string(_map, _key, fallback) do
    fallback
  end

  @doc """
  Deep merges two Maps prefering the first non-empty value

  An empty value is defined as:

  - `nil`
  - `""`
  - `[]`

  ## Examples

    iex> Util.Map.merge(nil, nil)
    %{}

    iex> Util.Map.merge(%{}, %{})
    %{}

    iex> Util.Map.merge(%{}, nil)
    %{}

    iex> Util.Map.merge(%{key: nil}, %{key: nil})
    %{key: nil}

    iex> Util.Map.merge(%{key: ""}, %{key: ""})
    %{key: ""}

    iex> Util.Map.merge(%{key: 1}, %{key: 2})
    %{key: 1}

    iex> Util.Map.merge(%{key: 1}, %{key: nil})
    %{key: 1}

    iex> Util.Map.merge(%{key: 1}, %{key: ""})
    %{key: 1}

    iex> Util.Map.merge(%{key: 1}, %{key: []})
    %{key: 1}

    iex> Util.Map.merge(%{key: nil}, %{key: 2})
    %{key: 2}

    iex> Util.Map.merge(%{key: ""}, %{key: 2})
    %{key: 2}

    iex> Util.Map.merge(%{key: []}, %{key: 2})
    %{key: 2}

    iex> Util.Map.merge(%{key: %{a: 1}}, %{key: %{b: 2}})
    %{key: %{a: 1, b: 2}}

    iex> Util.Map.merge(%{key: %{a: nil}}, %{key: %{a: 2}})
    %{key: %{a: 2}}

    iex> Util.Map.merge(%{key: %{a: nil}}, %{key: %{b: 2}})
    %{key: %{a: nil, b: 2}}

  """
  @spec merge(map1 :: map(), map2 :: map()) :: map()
  def merge(map1, map2) when is_map(map1) and is_map(map2) do
    Map.merge(map1, map2, &merge_value/3)
  end

  @spec merge(map :: map(), non_map :: term()) :: map()
  def merge(map, _non_map) when is_map(map) do
    map
  end

  @spec merge(non_map :: term(), map :: map()) :: map()
  def merge(_non_map, map) when is_map(map) do
    map
  end

  @spec merge(non_map :: term(), non_map :: term()) :: map()
  def merge(_non_map1, _non_map2) do
    %{}
  end

  defp merge_value(_key, nil, value2) do
    value2
  end

  defp merge_value(_key, value1, nil) do
    value1
  end

  defp merge_value(_key, "", value2) do
    value2
  end

  defp merge_value(_key, value1, "") do
    value1
  end

  defp merge_value(_key, [], value2) do
    value2
  end

  defp merge_value(_key, value1, []) do
    value1
  end

  defp merge_value(_key, value1, value2) when is_map(value1) or is_map(value2) do
    merge(value1, value2)
  end

  defp merge_value(_key, value1, _value2) do
    value1
  end

  @doc """
  Renames a Map key

  ## Examples

    iex> Util.Map.rename(%{hello: 1}, :hello, :world)
    %{world: 1}

    iex> Util.Map.rename(%{"hello" => 1}, "hello", :world)
    %{world: 1}

  """
  @spec rename(map :: map(), old_key :: term(), new_key :: term()) :: map()
  def rename(map, old_key, new_key) when is_non_struct_map(map) do
    {value, new_map} = Map.pop(map, old_key)
    Map.put(new_map, new_key, value)
  end

  @spec rename(non_map :: term(), old_key :: term(), new_key :: term()) :: nil
  def rename(non_map, _old_key, _new_key) do
    non_map
  end

  @doc """
  Deep converts a Map to have atom keys

  > #### Warning {: .warning}
  >
  > This will create atoms, and should not be used with untrusted input. Atoms
  > created are global to the BEAM VM and are not garbage collected.
  >

  ## Examples

    iex> Util.Map.with_atom_keys(%{"hello" => 1})
    %{hello: 1}

    iex> Util.Map.with_atom_keys(%{hello: 1})
    %{hello: 1}

    iex> Util.Map.with_atom_keys(%{"string" => 1, :atom => 2})
    %{string: 1, atom: 2}

    iex> Util.Map.with_atom_keys(%{"hello" => %{"world" => 1}})
    %{hello: %{world: 1}}

    iex> Util.Map.with_atom_keys(%{})
    %{}

    iex> Util.Map.with_atom_keys(%RuntimeError{})
    %RuntimeError{}

    iex> Util.Map.with_atom_keys(~D[2000-01-01])
    ~D[2000-01-01]

    iex> Util.Map.with_atom_keys(67)
    67

    iex> Util.Map.with_atom_keys(nil)
    nil
  """
  @spec with_atom_keys(map :: map()) :: map()
  def with_atom_keys(map) when is_non_struct_map(map) do
    map
    |> Enum.map(&cast_atoms/1)
    |> Map.new()
  end

  @spec with_atom_keys(struct :: struct()) :: struct()
  def with_atom_keys(%name{} = struct) when is_struct(struct) do
    struct
    |> Map.from_struct()
    |> with_atom_keys()
    |> then(&Kernel.struct(name, &1))
  end

  @spec with_atom_keys(any :: term()) :: nil
  def with_atom_keys(non_map) do
    non_map
  end

  defp cast_atoms({key, value}) do
    {cast_key(key), cast_value(value)}
  end

  defp cast_key(string) when is_binary(string) do
    String.to_atom(string)
  end

  defp cast_key(key) do
    key
  end

  defp cast_value(value) when is_map(value) do
    with_atom_keys(value)
  end

  defp cast_value(value) do
    value
  end

  @doc """
  Deep converts a Map to have string keys

  ## Examples

    iex> Util.Map.with_string_keys(%{"hello" => 1})
    %{"hello" => 1}

    iex> Util.Map.with_string_keys(%{hello: 1})
    %{"hello" => 1}

    iex> Util.Map.with_string_keys(%{"string" => 1, :atom => 2})
    %{"string" => 1, "atom" => 2}

    iex> Util.Map.with_string_keys(%{"hello" => %{"world" => 1}})
    %{"hello" => %{"world" => 1}}

    iex> Util.Map.with_string_keys(%{})
    %{}

    iex> Util.Map.with_string_keys(%RuntimeError{})
    %RuntimeError{}

    iex> Util.Map.with_string_keys(~D[2000-01-01])
    ~D[2000-01-01]

    iex> Util.Map.with_string_keys(67)
    67

    iex> Util.Map.with_string_keys(nil)
    nil
  """
  @spec with_string_keys(map :: map()) :: map()
  def with_string_keys(map) when is_non_struct_map(map) do
    map
    |> Enum.map(&cast_strings/1)
    |> Map.new()
  end

  @spec with_string_keys(any :: term()) :: nil
  def with_string_keys(non_map) do
    non_map
  end

  defp cast_strings({key, value}) do
    {cast_key_string(key), cast_value_string(value)}
  end

  defp cast_key_string(string) when is_binary(string) do
    string
  end

  defp cast_key_string(key) when is_atom(key) do
    Atom.to_string(key)
  end

  defp cast_key_string(key) do
    key
  end

  defp cast_value_string(value) when is_map(value) do
    with_string_keys(value)
  end

  defp cast_value_string(value) do
    value
  end
end
