defmodule External.Response do
  @moduledoc """
  Parses responses from external apis
  """

  @type headers() :: Mint.Types.headers() | Finch.Request.headers() | map()
  @type response() ::
          {:ok, Req.Response.t() | Finch.Request.t()}
          | {:ok, map()}
          | {:ok, list()}
          | {:error, Req.Response.t() | Finch.Request.t()}
          | {:error, Exception.t()}
          | {:error, Req.Response.t()}

  @spec parse(response :: response(), api :: String.t()) :: response()
  def parse(response, api) do
    response
    |> decode_response()
    |> return(api)
  end

  defp decode_response({:ok, response}) do
    {:ok, Map.put(response, :body, maybe_decode(Util.Map.get(response, :body, nil)))}
  end

  defp decode_response({:error, %_{body: body} = response}) do
    {:error, Map.put(response, :body, maybe_decode(body))}
  end

  defp decode_response({:error, %{body: body} = response}) do
    {:error, Map.put(response, :body, maybe_decode(body))}
  end

  defp decode_response({:error, response}) do
    {:error, response}
  end

  defp maybe_decode("") do
    %{}
  end

  defp maybe_decode(body) when is_binary(body) do
    case JSON.decode(body) do
      {:ok, decoded_body} -> decoded_body
      _ -> body
    end
  end

  defp maybe_decode(body) do
    body
  end

  defp return({:ok, %{status: 200, body: ""}}, _api) do
    {:ok, nil}
  end

  defp return({:ok, %{status: 200, body: nil}}, _api) do
    {:ok, nil}
  end

  defp return({:ok, %{status: status, body: body}}, _api) when status >= 200 and status <= 205 do
    {:ok, body}
  end

  defp return(
         {:ok, %{status: 400, body: %{"ErrorStatus" => "PartnerOfferAlreadyClaimed"} = body}},
         _api
       ) do
    {:ok, body}
  end

  defp return({:ok, %{status: status}} = response, api) when status >= 400 and status <= 499 do
    External.Error.log_and_return(response, api)
  end

  defp return(
         {:error, %{status: 400, body: %{"ErrorStatus" => "PartnerOfferAlreadyClaimed"} = body}},
         _api
       ) do
    {:ok, body}
  end

  defp return({:error, %{status: status}} = response, api) when status >= 400 and status <= 499 do
    External.Error.log_and_return(response, api)
  end

  defp return(error, api) do
    External.Error.log_and_return(error, api)
  end
end
