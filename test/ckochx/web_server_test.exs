defmodule Ckochx.WebServerTest do
  use ExUnit.Case, async: true

  import Plug.Conn, only: [get_resp_header: 2]

  alias Ckochx.Blog
  alias Ckochx.WebServer

  test "each page uses the shared Indigo Studio stylesheet and accessible theme toggle" do
    pages = [{"/", "Home"}, {"/about", "About"}, {"/blog", "Blog"}]
    articles = Enum.map(Blog.list_posts(), &{"/blog/#{&1.slug}", "Blog"})

    for {path, active} <- pages ++ articles do
      response = request(path)
      assert response.status == 200
      assert get_resp_header(response, "content-type") == ["text/html; charset=utf-8"]
      assert get_resp_header(response, "content-disposition") == []

      html = response.resp_body
      assert html =~ "<!DOCTYPE html>"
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
    assert response.resp_body =~ "light-dark(#f2efff, #16112d)"
    assert response.resp_body =~ "#292061"
    assert response.resp_body =~ "border-bottom: .38rem solid #54d4bc"
    assert response.resp_body =~ "repeat(2, minmax(0, 1fr))"
    refute response.resp_body =~ ~r/365d17|b6f76e|scanline/i
  end

  test "the actor post is listed on the blog index and served in full" do
    slug = "your-agent-can-ask-mine-gets-to-decide"
    post = Blog.get_post(slug)

    assert post.title == "Your Agent Can Ask. Mine Gets to Decide."
    assert post.date == ~D[2026-12-19]
    assert hd(Blog.list_posts()).slug == slug

    index = request("/blog").resp_body
    assert index =~ ~s(href="/blog/#{slug}")

    article = request("/blog/#{slug}")
    assert article.status == 200
    assert article.resp_body =~ "<h1>Your Agent Can Ask. Mine Gets to Decide.</h1>"
    assert article.resp_body =~ "Delivered is a transport status"
    assert article.resp_body =~ "who can decline it?"
  end

  test "the site header and document icons use the shell artwork" do
    html = request("/").resp_body
    assert html =~ ~r/<header class="site-header">.*?<img[^>]+src="\/images\/10-shell.svg"/s

    for path <- ~w(/favicon.svg /favicon.ico /favicon-32.png /apple-touch-icon.png) do
      assert html =~ ~s(href="#{path}")
      response = request(path)
      assert response.status == 200
      assert [type] = get_resp_header(response, "content-type")
      assert String.starts_with?(type, "image/")
    end
  end

  test "HEAD / serves the homepage headers" do
    response = request("/", :head)

    assert response.status == 200
    assert get_resp_header(response, "content-type") == ["text/html; charset=utf-8"]
    assert get_resp_header(response, "content-disposition") == []
  end

  defp request(path, method \\ :get),
    do: Plug.Test.conn(method, path) |> WebServer.call(WebServer.init([]))
end
