defmodule Horde.Vault do
  @moduledoc """
  Handles simple encryption for encrypting values at rest

  You can generate a new key with:

  32 |> :crypto.strong_rand_bytes() |> Base.encode64()
  """

  use Cloak.Vault, otp_app: :horde

  @impl GenServer
  def init(config) do
    config =
      Keyword.put(config, :ciphers,
        default: {
          Cloak.Ciphers.AES.GCM,
          tag: "AES.GCM.V1", key: decode_env!("HORDE_CLOAK_KEY"), iv_length: 12
        }
      )

    {:ok, config}
  end

  defp decode_env!(var) do
    var
    |> System.get_env()
    |> Base.decode64!()
  end
end
