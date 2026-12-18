defmodule Util.Module do
  @moduledoc """
  Utility Functions for Modules
  """

  @doc """
  Resolve a module from a string.

  ## Examples

      iex> Util.Module.from_string("Util.Module")
      {:ok, Util.Module}

      iex> defmodule NotAModule, do: []
      ...> Util.Module.from_string("NotAModule")
      {:error, %RuntimeError{message: "module is not a valid module: NotAModule"}}

      iex> Util.Module.from_string("RandomModule")
      {:error, %RuntimeError{message: "unknown module: RandomModule"}}
  """
  @spec from_string(string :: String.t()) :: {:ok, module()} | {:error, Exception.t()}
  def from_string(string) when is_binary(string) do
    module =
      string
      |> String.split(".")
      |> Module.safe_concat()

    if Code.ensure_loaded?(module) do
      {:ok, module}
    else
      {:error, RuntimeError.exception("module is not a valid module: #{string}")}
    end
  rescue
    ArgumentError ->
      {:error, RuntimeError.exception("unknown module: #{string}")}
  end

  @spec from_string!(string :: String.t()) :: module() | Exception.t()
  def from_string!(string) when is_binary(string) do
    module =
      string
      |> String.split(".")
      |> Module.safe_concat()

    if Code.ensure_loaded?(module) do
      module
    else
      raise RuntimeError.exception("module is not a valid module: #{inspect(module)}")
    end
  end

  @doc """
  Converts a Module name to a String

  ## Examples

      iex> Util.Module.to_string(Util.Module)
      "Util.Module"

      iex> Util.Module.to_string("Util.Module")
      "Util.Module"

      iex> Util.Module.to_string("Elixir.Util.Module")
      "Util.Module"
  """
  def to_string(module) when is_atom(module) and not is_nil(module) do
    module
    |> Kernel.to_string()
    |> __MODULE__.to_string()
  end

  def to_string("Elixir." <> module) when is_binary(module) do
    module
  end

  def to_string(module) when is_binary(module) do
    module
  end
end
