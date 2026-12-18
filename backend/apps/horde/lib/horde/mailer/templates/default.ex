defmodule Horde.Mailer.Templates.Default do
  @moduledoc """
  Applies default templates
  """

  @behaviour Horde.Mailer.Templates.Adapter

  @impl Horde.Mailer.Templates.Adapter
  def apply(
        %Swoosh.Email{
          provider_options: %{
            substitution_data: substitution_data
          }
        } = email
      ) do
    apply_template(email, template(substitution_data))
  end

  defp apply_template(%Swoosh.Email{} = email, template) when is_map(template) do
    email
    |> Swoosh.Email.from(from(template.from))
    |> Swoosh.Email.subject(template.subject)
    |> Swoosh.Email.html_body(template.html)
    |> Swoosh.Email.text_body(template.text)
  end

  defp from({name, email}) do
    {name, email}
  end

  defp template(substitution_data) do
    %{
      from: {"Horde", "noreply@horde.ing"},
      subject: "Default Template",
      html: error_template_html(substitution_data),
      text: error_template_text(substitution_data)
    }
  end

  defp error_template_html(substitution_data) do
    """
    <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width,initial-scale=1.0">
        <title></title>
      </head>
      <body>
        <table role="presentation">
          <tr>
            <td>
              <h1>Error Default Template</h1>
              <pre>
                #{inspect(substitution_data)}
              </pre>
            </td>
          </tr>
        </table>
      </body>
    </html>
    """
  end

  defp error_template_text(substitution_data) do
    """
    Default Template

    #{inspect(substitution_data)}
    """
  end
end
