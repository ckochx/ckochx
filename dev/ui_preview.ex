defmodule Ckochx.UiPreview do
  @moduledoc false

  alias Ckochx.Blog
  alias Ckochx.WebServer

  @styles_dir Path.join(__DIR__, "ui_previews")

  @designs %{
    "v1" => "Type & rhythm",
    "v2" => "Indigo & teal",
    "v2a" => "Indigo Studio",
    "v2b" => "Teal Ledger",
    "v3" => "Card details",
    "v4" => "Editorial index",
    "v5" => "Terminal",
    "v6" => "Signal Poster",
    "v7" => "Forest Reading Room",
    "v8" => "Bookshelf"
  }

  def versions, do: Enum.sort(Map.keys(@designs))

  def render(version) do
    name = Map.fetch!(@designs, version)
    styles = File.read!(Path.join(@styles_dir, "base.css"))
    design = File.read!(Path.join(@styles_dir, "#{version}.css"))

    home = page("/", "home", "home")
    blog = page("/blog", "blog", "index")

    {home, blog} =
      if version == "v4" do
        {String.replace(home, "Welcome", "Christian Koch", global: false),
         String.replace(blog, "Welcome", "Christian Koch", global: false)}
      else
        {home, blog}
      end

    """
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>ckochx.com · #{name}</title>
        <style>#{styles}\n#{design}</style>
      </head>
      <body data-version="#{version}">
        <header class="site-header">
          <nav aria-label="Primary">
            <a class="brand" href="#home"><span aria-hidden="true">CK</span> ckochx.com</a>
            <div class="nav-links">
              <a href="#home">Home</a>
              <a href="#about">About</a>
              <a href="#blog">Blog</a>
            </div>
          </nav>
        </header>
        <div class="pages">
          #{page("/about", "about", "about")}
          #{blog}
          #{post_pages()}
          #{home}
        </div>
        <footer>Built with Elixir and Tailwind CSS</footer>
      </body>
    </html>
    """
  end

  def render_current(theme) when theme in ~w(light dark) do
    styles = File.read!(Application.app_dir(:ckochx, "priv/static/css/site.css"))
    [header] = Regex.run(~r/<header class="site-header">.*?<\/header>/s, response_body("/"))

    header =
      header
      |> String.replace(~r/ aria-current="page"/, "")
      |> String.replace(~r/<button[^>]*>.*?<\/button>/s, "")
      |> fragment_links()

    """
    <!doctype html>
    <html lang="en" data-theme="#{theme}">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>ckochx.com · Current design · #{theme}</title>
        <style>
          #{styles}
          .page { display: none; scroll-margin-top: 8rem; }
          .page:target, #home { display: block; }
          .page:target ~ #home { display: none; }
          body:not(:has(.page:target)) .nav-links [href="#home"],
          body:has(#home:target) .nav-links [href="#home"],
          body:has(#about:target) .nav-links [href="#about"],
          body:has(#blog:target, .page-post:target) .nav-links [href="#blog"] {
            color: var(--accent);
            text-decoration: underline;
          }
        </style>
      </head>
      <body>
        #{header}
        <div class="pages">
          #{page("/about", "about", "about")}
          #{page("/blog", "blog", "index")}
          #{post_pages()}
          #{page("/", "home", "index")}
        </div>
        <footer>Built with Elixir</footer>
      </body>
    </html>
    """
  end

  defp post_pages do
    Enum.map_join(Blog.list_posts(), "\n", fn post ->
      page("/blog/#{post.slug}", "post-#{post.slug}", "post")
    end)
  end

  defp page(path, id, type) do
    [main] = Regex.run(~r/<main\b.*?<\/main>/s, response_body(path))

    ~s(<div class="page page-#{type}" id="#{id}">#{fragment_links(main)}</div>)
  end

  defp response_body(path) do
    response = Plug.Test.conn(:get, path) |> WebServer.call(WebServer.init([]))
    200 = response.status
    response.resp_body
  end

  defp fragment_links(html) do
    html
    |> String.replace(~s(href="/blog/), ~s(href="#post-))
    |> String.replace(~s(href="/blog"), ~s(href="#blog"))
    |> String.replace(~s(href="/about"), ~s(href="#about"))
    |> String.replace(~s(href="/"), ~s(href="#home"))
  end
end
