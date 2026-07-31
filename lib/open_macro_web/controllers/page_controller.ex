defmodule OpenMacroWeb.PageController do
  use OpenMacroWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
