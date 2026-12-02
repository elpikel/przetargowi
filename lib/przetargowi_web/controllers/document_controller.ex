defmodule PrzetargowiWeb.DocumentController do
  use PrzetargowiWeb, :controller

  alias Przetargowi.Tenders

  @doc """
  Downloads a document by its object_id.
  Redirects to the document at its source; files are not stored.
  """
  def download(conn, %{"id" => object_id}) do
    case Tenders.get_document(object_id) do
      %{url: url} when not is_nil(url) ->
        redirect(conn, external: url)

      _ ->
        conn
        |> put_status(:not_found)
        |> put_view(html: PrzetargowiWeb.ErrorHTML)
        |> render(:"404")
    end
  end
end
