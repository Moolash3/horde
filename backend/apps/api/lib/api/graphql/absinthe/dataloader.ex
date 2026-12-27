defmodule Api.Graphql.Absinthe.Dataloader do
  @moduledoc """
  Helpers for accessing an ecto dataloader source.

  This is a thin wrapper around absinthe dataloader, that only exposes a single
  simple ecto relation source.

  ## Example

  ```elixir
  import Api.Graphql.Absinthe.Dataloader

  object :match do
    # This will pull the match.user association
    field :user, :user, resolve: dataloader(:ecto)
  end
  ```
  """

  alias Absinthe.Resolution.Helpers

  defmacro __using__(_) do
    quote location: :keep do
      def context(context) do
        loader =
          Dataloader.new()
          |> Dataloader.add_source(:ecto, Dataloader.Ecto.new(Horde.Repo))

        Map.put(context, :loader, loader)
      end

      def plugins() do
        case Tiltify.Url.host() == "tiltify.com" do
          true ->
            [Absinthe.Middleware.Dataloader, IntrospectionDisable] ++ Absinthe.Plugin.defaults()

          false ->
            [Absinthe.Middleware.Dataloader] ++ Absinthe.Plugin.defaults()
        end
      end
    end
  end

  def dataloader(source) do
    Helpers.dataloader(source)
  end

  def dataloader(source, key) do
    Helpers.dataloader(source, key)
  end

  def dataloader(source, key, opts) do
    Helpers.dataloader(source, key, opts)
  end
end

defmodule IntrospectionDisable do
  @moduledoc """
  Disable or restrict schema introspection to authorized requests
  """
  @behaviour Absinthe.Plugin

  @impl Absinthe.Plugin
  def before_resolution(exec) do
    if Enum.find(Util.get_in(exec, [:result, :emitter, :selections]), fn %{name: field_name} ->
         Macro.underscore(field_name) == "__schema"
       end) do
      %{
        exec
        | validation_errors: [
            %Absinthe.Phase.Error{message: "Unauthorized", phase: __MODULE__}
          ]
      }
    else
      exec
    end
  end

  @impl Absinthe.Plugin
  def after_resolution(exec), do: exec

  @impl Absinthe.Plugin
  def pipeline(pipeline, _exec), do: pipeline
end
