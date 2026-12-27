defmodule Api.Graphql.Middleware.FormatErrors do
  @moduledoc """
  Absinthe Middleware that formats errors

  This describes how the various error formats appear in code, vs how they are
  formatted when returned to the client.

  ## Examples

  ### An integer error message

  This will add the error onto the root key

  ```
  {:error, 403"}

  [
    %{
      key: "root",
      message: "403"
    }
  ]
  ```

  ### A string error message

  This will add the error onto the root key

  ```
  {:error, "string error message"}

  [
    %{
      key: "root",
      message: "string error message"
    }
  ]
  ```

  ### An Ecto.Changeset

  This will traverse the errors of the Changeset, and use the
  api_mappings set in Api.Changeset.rename_errors to
  generate keys that map to form fields on the client. The keys here are
  camelized for javascript friendlyness.

  ```
  {:error, %Ecto.Changeset{}}

  [
    %{
      key: "firstName",
      message: "field level error message"
    },
    %{
      key: "contactAddress.region",
      message: "field level error message"
    }
  ]
  ```


  """

  @behaviour Absinthe.Middleware

  @impl Absinthe.Middleware
  def call(
        %Absinthe.Resolution{errors: errors} = resolution,
        _opts
      ) do
    %{resolution | errors: format_errors(errors)}
  end

  defp format_errors(errors) when is_list(errors) do
    errors
    |> Enum.map(&format_error/1)
    |> List.flatten()
    |> Enum.sort_by(& &1.key)
  end

  defp format_error(error) when is_integer(error) do
    %{
      key: "root",
      message: Integer.to_string(error)
    }
  end

  defp format_error(error) when is_binary(error) do
    %{
      key: "root",
      message: error
    }
  end

  defp format_error(%Ecto.Changeset{} = changeset) do
    changeset
    |> Ecto.Changeset.traverse_errors(&traverse_errors/1)
    |> flatten_traversed_errors()
    |> format_changeset_errors(changeset)
  end

  defp format_error(error) do
    raise "invalid error returned during resolution: #{inspect(error)}. See Api.Graphql.Middleware.FormatErrors for allowed values"
  end

  defp traverse_errors({message, opts}) do
    Enum.reduce(opts, message, fn {key, value}, acc ->
      String.replace(acc, "%{#{key}}", to_string_or_inspect(value))
    end)
  end

  defp to_string_or_inspect(term) do
    case String.Chars.impl_for(term) do
      nil -> inspect(term)
      _protocol -> to_string(term)
    end
  end

  defp flatten_traversed_errors(error_map) when is_map(error_map) do
    Enum.reduce(error_map, [], fn {key, errors}, acc ->
      Enum.reduce(errors, acc, fn message, acc ->
        [{key, message} | acc]
      end)
    end)
  end

  defp format_changeset_errors(errors, %Ecto.Changeset{} = changeset) when is_list(errors) do
    Enum.map(errors, fn {key, message} ->
      %{
        key: client_key(changeset, key),
        message: message
      }
    end)
  end

  defp client_key(%Ecto.Changeset{validations: validations}, key) do
    validations
    |> Keyword.get(key, [])
    |> List.wrap()
    |> Keyword.get(:api_mapping, key)
    |> Kernel.||(key)
    |> List.wrap()
    |> Enum.map(&Atom.to_string/1)
    |> Enum.map_join(".", &Absinthe.Utils.camelize(&1, lower: true))
  end
end
