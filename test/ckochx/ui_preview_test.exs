defmodule Ckochx.UiPreviewTest do
  use ExUnit.Case, async: true

  alias Ckochx.Blog
  alias Ckochx.UiPreview

  @versions ~w(v1 v2 v2a v2b v3 v4 v5 v6 v7 v8)

  test "the generator exports all ten named designs" do
    assert UiPreview.versions() == @versions
  end

  test "each standalone preview includes the existing pages and self-contained navigation" do
    for version <- @versions do
      html = UiPreview.render(version)

      assert html =~ ~s(data-version="#{version}")
      assert html =~ ~s(id="about")
      assert html =~ "Speaking Events"
      assert html =~ "Who is <em>ck</em>?"
      assert html =~ ~s(href="#blog")
      refute html =~ "<script"
      refute html =~ ~s(href="/blog)

      for post <- Blog.list_posts() do
        assert html =~ ~s(href="#post-#{post.slug}")
        assert html =~ ~s(id="post-#{post.slug}")
        assert html =~ post.title
      end

      ids = Regex.scan(~r/ id="([^"]+)"/, html, capture: :all_but_first)
      assert length(ids) == length(Enum.uniq(ids))

      for [target] <- Regex.scan(~r/ href="#([^"]+)"/, html, capture: :all_but_first) do
        assert [target] in ids
      end
    end
  end

  test "the deployed design previews use the site CSS and pin the selected theme" do
    for theme <- ~w(light dark) do
      html = UiPreview.render_current(theme)
      assert html =~ ~s(<html lang="en" data-theme="#{theme}">)
      assert html =~ "/* V2A Indigo Studio */"
      assert html =~ ~s(href="#home")
      assert html =~ ~s(href="#about")
      assert html =~ ~s(href="#blog")
      refute html =~ "<script"

      for post <- Blog.list_posts() do
        assert html =~ ~s(href="#post-#{post.slug}")
        assert html =~ ~s(id="post-#{post.slug}")
        assert html =~ post.title
      end
    end
  end

  test "the previews include only their own design stylesheet" do
    for version <- @versions do
      html = UiPreview.render(version)
      assert html =~ "/* #{version} */"

      for other <- @versions -- [version] do
        refute html =~ "/* #{other} */"
      end
    end
  end
end
