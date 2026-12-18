defmodule ApiWeb.AuthAccessPipeline do
  @moduledoc """
  Auth pipleine for gaurdian
  """

  use Guardian.Plug.Pipeline, otp_app: :api

  plug(Guardian.Plug.VerifySession, claims: %{"typ" => "access"})
  plug(Guardian.Plug.VerifyHeader, claims: %{"typ" => "access"}, scheme: "Bearer")
  plug(Guardian.Plug.EnsureAuthenticated)
  plug(Guardian.Plug.LoadResource, allow_blank: true)
end
