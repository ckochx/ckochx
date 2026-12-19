defmodule Ckochx.UiPreviewTest do
  use ExUnit.Case, async: true

  alias Ckochx.Blog
  alias Ckochx.UiPreview

  test "each standalone preview includes the existing pages and self-contained navigation" do
    for version <- ~w(v1 v2 v3 v4) do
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
    end
  end

  test "the four previews include only their own design stylesheet" do
    for version <- ~w(v1 v2 v3 v4) do
      html = UiPreview.render(version)
      assert html =~ "/* #{version} */"

      for other <- ~w(v1 v2 v3 v4) -- [version] do
        refute html =~ "/* #{other} */"
      end
    end
  end
end
