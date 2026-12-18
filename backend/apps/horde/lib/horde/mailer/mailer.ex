defmodule Horde.Mailer do
  @moduledoc """
  A Swoosh.Mailer for Horde
  """

  use Swoosh.Mailer, otp_app: :horde

  @typedoc """
  Response from Mailer.deliver
  """
  @type response() :: swoosh_response() | adapter_response()

  @typep swoosh_response() :: {:error, :from_not_set} | {:error, :to_not_set}

  @typep adapter_response() ::
           mailtrap_adapter_response()
           | sparkpost_adapter_response()

  @typep mailtrap_adapter_response() ::
           {:ok, %{required(:ids) => list(String.t())}}
           | {:error, {integer(), map()}}
           | {:error, {integer(), String.t()}}

  @typep sparkpost_adapter_response() ::
           {:ok, map()}
           | {:error, {integer(), map()}}
           | {:error, {integer(), String.t()}}
end
