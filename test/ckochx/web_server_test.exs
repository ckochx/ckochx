defmodule Ckochx.WebServerTest do
  use ExUnit.Case, async: true

  alias Ckochx.Blog
  alias Ckochx.WebServer

  test "each page uses the shared Terminal stylesheet and accessible theme toggle" do
    pages = [{"/", "Home"}, {"/about", "About"}, {"/blog", "Blog"}]
    articles = Enum.map(Blog.list_posts(), &{"/blog/#{&1.slug}", "Blog"})

    for {path, active} <- pages ++ articles do
      html = request(path).resp_body
      assert html =~ ~s(<button id="theme-toggle" type="button" aria-pressed="false")

      assert html =~ ~s(aria-current="page">#{active}</a>) or
               html =~ ~s(aria-current="location">#{active}</a>)

      assert html =~
               ~r/<head>.*<script.*localStorage.*<link rel="stylesheet" href="\/css\/site.css".*<\/head>/s
    end

    response = request("/css/site.css")
    assert response.status == 200
    assert response.resp_body =~ "prefers-color-scheme: dark"
    assert response.resp_body =~ ~s([data-theme="dark"])
  end

  defp request(path), do: Plug.Test.conn(:get, path) |> WebServer.call(WebServer.init([]))
end
