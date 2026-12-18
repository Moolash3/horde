defmodule Util.Html do
  @moduledoc """
  Cleans user-entered text before it's saved.

  Both functions decode the `&`, `"` and `'` entities the sanitizer escaped,
  but leave `&lt;` and `&gt;` encoded so that entity-encoded markup such as
  `&lt;script&gt;` can't be turned back into a real tag. Render Markdown
  through a client-side sanitizer such as DOMPurify; don't insert it as raw
  HTML.

  The sanitizer reads `<` followed by a letter as the start of a tag, so text
  such as `a<b` loses everything from the `<` on.
  """

  @doc """
  Removes HTML that Markdown doesn't allow, such as scripts, event handlers
  and `javascript:` links. For Markdown fields.

  ## Examples

    iex> Util.Html.sanitize_markdown("Tom & Jerry say \\"hi\\" isn't a < b > c")
    "Tom & Jerry say \\"hi\\" isn't a &lt; b &gt; c"

    iex> Util.Html.sanitize_markdown("&lt;script&gt;alert(1)&lt;/script&gt;")
    "&lt;script&gt;alert(1)&lt;/script&gt;"

    iex> Util.Html.sanitize_markdown("**bold** <b>b</b>")
    "**bold** <b>b</b>"

    iex> Util.Html.sanitize_markdown("<script>alert(1)</script>Hi")
    "alert(1)Hi"

    iex> Util.Html.sanitize_markdown("<img src=x onerror=alert(1)>")
    "<img src=\\"x\\" />"

    iex> Util.Html.sanitize_markdown("<a href=\\"javascript:x\\">x</a>")
    "<a>x</a>"

    iex> Util.Html.sanitize_markdown("<script></script>")
    ""

    iex> Util.Html.sanitize_markdown(nil)
    nil

  """
  @spec sanitize_markdown(value :: String.t() | nil) :: String.t() | nil
  def sanitize_markdown(nil), do: nil

  def sanitize_markdown(value) when is_binary(value) do
    value
    |> HtmlSanitizeEx.markdown_html()
    |> decode_entities()
  end

  @doc """
  Removes every HTML tag. For plain text fields.

  ## Examples

    iex> Util.Html.strip_tags("Tom & Jerry say \\"hi\\" isn't a < b > c")
    "Tom & Jerry say \\"hi\\" isn't a &lt; b &gt; c"

    iex> Util.Html.strip_tags("&lt;script&gt;alert(1)&lt;/script&gt;")
    "&lt;script&gt;alert(1)&lt;/script&gt;"

    iex> Util.Html.strip_tags("<b>bold</b> **md**")
    "bold **md**"

    iex> Util.Html.strip_tags("<script>alert(1)</script>Hi")
    "alert(1)Hi"

    iex> Util.Html.strip_tags("<img src=x onerror=alert(1)>Name")
    "Name"

    iex> Util.Html.strip_tags("<script></script>")
    ""

    iex> Util.Html.strip_tags(nil)
    nil

  """
  @spec strip_tags(value :: String.t() | nil) :: String.t() | nil
  def strip_tags(nil), do: nil

  def strip_tags(value) when is_binary(value) do
    value
    |> HtmlSanitizeEx.strip_tags()
    |> decode_entities()
  end

  defp decode_entities(value) do
    value
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&amp;", "&")
  end
end
