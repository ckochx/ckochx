defmodule Ckochx.WebServer do
  use Plug.Router

  plug(Plug.Logger)

  plug(Plug.Static,
    at: "/",
    from: "priv/static",
    only: ~w(css js images fonts favicon.ico favicon.svg favicon-32.png apple-touch-icon.png robots.txt),
    gzip: false
  )

  plug(Plug.Head)
  plug(:match)
  plug(:dispatch)

  get "/" do
    posts = Ckochx.Blog.list_posts()
    html = render_blog_index(posts, "home")
    send_html(conn, html)
  end

  get "/about" do
    html = render_about_page()
    send_html(conn, html)
  end

  get "/blog" do
    posts = Ckochx.Blog.list_posts()
    html = render_blog_index(posts, "blog")
    send_html(conn, html)
  end

  get "/blog/:slug" do
    case Ckochx.Blog.get_post(slug) do
      nil ->
        send_resp(conn, 404, "Blog post not found")

      post ->
        html = render_blog_post(post)
        send_html(conn, html)
    end
  end

  match _ do
    send_resp(conn, 404, "Page not found")
  end

  defp send_html(conn, html) do
    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  def child_spec(opts) do
    %{
      id: __MODULE__,
      start: {__MODULE__, :start_link, [opts]}
    }
  end

  def start_link(opts \\ []) do
    port = opts[:port] || 4000

    Bandit.start_link(
      plug: __MODULE__,
      port: port,
      scheme: :http
    )
  end

  # Private template rendering functions

  defp render_about_page do
    render_page("About - Christian Koch's Website: ckochx.com", "about", "page-about", """
    <main>
        <div class="text-center">
            <h1>
                About me.
            </h1>
        </div>

        <!-- Content Sections -->
        <div class="space-y-8">
            <section>
                <h2>Who is <em>ck</em>?</h2>
                <p>
                    My name is Christian Koch. I'm a principal engineer; conference speaker; (software) engineering leader; (occasionally) a writer; and a sourdough bread baker.
                </p>
            </section>

            <!-- Which Christian Koch section -->
            <section>
                <div class="text-center">
                    <h2>Which Christian Koch is this?</h2>
                    <p>There are many Christian Kochs out there. (Honestly more than I was expecting.) Here's how to identify the right one:</p>
                </div>
                <ul>
                    <li>
                        <span>The right one: 🐱‍💻</span>
                        <a href="https://www.linkedin.com/in/ckochx/" target="_blank">👈 This one</a>
                    </li>
                    <li>
                        <span>❌ Not the right one:</span>
                        <a href="https://www.linkedin.com/in/christianjkoch/" target="_blank">No</a>
                    </li>
                    <li>
                        <span>❌ Also not this one:</span>
                        <a href="http://christianko.ch/" target="_blank">아니요</a>
                    </li>
                    <li>
                        <span>❌ Nope:</span>
                        <a href="https://www.researchgate.net/profile/Christian-Koch-14" target="_blank">Nein</a>
                    </li>
                    <li>
                        <span>❌ Not this one either:</span>
                        <a href="https://scholar.google.com/citations?user=ncGPvvAAAAAJ&hl=de" target="_blank">Nyet</a>
                    </li>
                </ul>
            </section>

            <!-- See me speak -->
            <section>
                <div class="text-center">
                    <h2>Where can I see your talks?</h2>
                    <p>I have been a speaker at Elixir Conf several times. Fortunately they keep inviting me back!</p>
                </div>
                <ul>
                    <li>
                        <span>ElixirConf 2025</span>

                        <a href="https://elixirconf.com/talks/elixir-is-all-you-need-build-production-ready-apps-without-dependencies/" target="_blank">Elixir is all you need</a>
                    </li>
                    <li>
                        <span>ElixirConf 2024</span>
                        <a href="https://www.youtube.com/watch?v=dm-fE7GOV04" target="_blank">Engineering Your Promotion for Elixir-ists</a>
                    </li>
                    <li>
                        <span>ElixirConf 2023</span>
                        <a href="https://www.youtube.com/watch?v=Xat7AFoNF88" target="_blank">Driving Performance with Req and Finch at Cars.com</a>
                    </li>
                    <li>
                        <span>ElixirConf 2022</span>
                        <a href="https://www.youtube.com/watch?v=fds0aIM0CgU" target="_blank">Have you got the ExFactor?</a>
                    </li>
                    <li>
                        <span>RailsConf 2017</span>
                        <a href="https://www.youtube.com/watch?v=fjrD0_OempI" target="_blank">Rails to Phoenix</a>
                    </li>
                </ul>
            </section>
        </div>
        <!-- Additional Content Sections -->
        <div class="space-y-8">
            <section>
                <h2>What is ckochx.com?</h2>
                <p>
                    Ckochx is a lightweight, modern web server built with Elixir and <a href = "https://hexdocs.pm/nimble_publisher/NimblePublisher.html" target="_blank">nimble_publisher</a> that focuses on serving static files efficiently.
                    It combines the power of Elixir's (and the BEAM's) fault-tolerant architecture with the performance of the Bandit HTTP server.
                </p>
                <p>
                    Designed for simplicity and performance, Ckochx is perfect for serving documentation, SPAs,
                    or any static content with modern web standards and best practices.
                </p>
            </section>

            <section>
                <h2>Architecture</h2>
                <div class="grid">
                    <div>
                        <div class="space-x-3">
                            <div>
                                <h3>Elixir Foundation</h3>
                                <p>Built on Elixir's Actor model for massive concurrency</p>
                            </div>
                        </div>
                        <div class="space-x-3">
                            <div>
                                <h3>Plug Middleware</h3>
                                <p>Composable request/response transformations</p>
                            </div>
                        </div>
                    </div>
                    <div>
                        <div class="space-x-3">
                            <div>
                                <h3>Bandit Server</h3>
                                <p>Fast HTTP/2 and WebSocket support</p>
                            </div>
                        </div>
                        <div class="space-x-3">
                            <div>
                                <h3>OTP Supervision</h3>
                                <p>Self-healing processes and fault tolerance</p>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <section>
                <h2>Features</h2>
                <div class="grid">
                    <ul>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Static file serving</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Automatic MIME type detection</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Hot code reloading</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Request logging</span>
                        </li>
                    </ul>
                    <ul>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Fault tolerance</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Configurable routing</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Modern web standards</span>
                        </li>
                        <li>
                            <svg fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span>Lightweight footprint</span>
                        </li>
                    </ul>
                </div>
            </section>
        </div>
    </main>
    """)
  end

  defp render_blog_index(posts, active_page) do
    posts_html = Enum.map_join(posts, "\n", &render_post_card/1)
    heading = if active_page == "blog", do: "Blog", else: "Welcome"

    render_page("Christian Koch's Website", active_page, "page-index", """
    <main>
        <div class="text-center">
            <h1>
                #{heading}
            </h1>
            <p>
                Principal engineer, conference speaker, engineering leader, and sourdough baker
            </p>
        </div>

        <!-- Links Section -->
        <section>
            <div class="text-center">
                <h2>Speaking Events</h2>
                <p>Watch my talks from conferences and events</p>
            </div>
            <ul>
                <li>
                    <span>ElixirConf 2025</span>
                    <a href="https://elixirconf.com/talks/elixir-is-all-you-need-build-production-ready-apps-without-dependencies/" target="_blank">Elixir is all you need</a>
                </li>
                <li>
                    <span>ElixirConf 2024</span>
                    <a href="https://www.youtube.com/watch?v=dm-fE7GOV04" target="_blank">Engineering Your Promotion for Elixir-ists</a>
                </li>
                <li>
                    <span>ElixirConf 2023</span>
                    <a href="https://www.youtube.com/watch?v=Xat7AFoNF88" target="_blank">Driving Performance with Req and Finch at Cars.com</a>
                </li>
                <li>
                    <span>ElixirConf 2022</span>
                    <a href="https://www.youtube.com/watch?v=fds0aIM0CgU" target="_blank">Have you got the ExFactor?</a>
                </li>
                <li>
                    <span>RailsConf 2017</span>
                    <a href="https://www.youtube.com/watch?v=fjrD0_OempI" target="_blank">Rails to Phoenix</a>
                </li>
            </ul>
        </section>

        <!-- Blog Section -->
        <section>
            <div class="text-center">
                <h2>Latest Blog Posts</h2>
                <p>
                    Thoughts on software engineering and working with Elixir
                </p>
            </div>
            <div class="space-y-8">
                #{posts_html}
            </div>
            #{if active_page == "home", do: ~s(<div class="mt-8"><a href="/blog">View All Posts →</a></div>)}
        </section>
    </main>
    """)
  end

  defp render_blog_post(post) do
    render_page("#{post.title} - Ckochx Blog", "blog", "page-post", """
    <main>
        <article>
            <header>
                <h1>#{post.title}</h1>
                <div class="space-x-4">
                    <time datetime="#{post.date}">#{Calendar.strftime(post.date, "%B %d, %Y")}</time>
                    <span>•</span>
                    <span>By #{post.author}</span>
                </div>
                #{if post.excerpt != "", do: "<p>#{post.excerpt}</p>", else: ""}
            </header>

            <div>
                <div class="prose">
                    #{post.content}
                </div>
            </div>

            <div class="text-center mt-8">
                <a href="/blog">
                    ← Back to Blog
                </a>
            </div>
        </article>
    </main>
    """)
  end

  defp render_post_card(post) do
    """
    <article>
        <h2>
            <a href="/blog/#{post.slug}">#{post.title}</a>
        </h2>
        <div class="space-x-4">
            <time datetime="#{post.date}">#{Calendar.strftime(post.date, "%B %d, %Y")}</time>
            <span>•</span>
            <span>By #{post.author}</span>
        </div>
        #{if post.excerpt != "", do: "<p>#{post.excerpt}</p>", else: ""}
        <a href="/blog/#{post.slug}">
            Read more →
        </a>
    </article>
    """
  end

  defp render_nav(active_page, page_class) do
    links =
      [{"/", "home", "Home"}, {"/about", "about", "About"}, {"/blog", "blog", "Blog"}]
      |> Enum.map_join("\n", fn {path, page, label} ->
        current =
          cond do
            page != active_page -> ""
            page_class == "page-post" -> ~s( aria-current="location")
            true -> ~s( aria-current="page")
          end

        ~s(<a href="#{path}"#{current}>#{label}</a>)
      end)

    """
    <header class="site-header">
      <nav aria-label="Primary">
        <a class="brand" href="/"><img src="/images/10-shell.svg" width="60" height="40" alt=""> ckochx.com</a>
        <div class="nav-links">
          #{links}
          <button id="theme-toggle" type="button" aria-pressed="false" hidden>Dark mode</button>
        </div>
      </nav>
    </header>
    """
  end

  defp render_page(title, active_page, page_class, content) do
    """
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>#{title}</title>
      <script>
        (() => {
          const root = document.documentElement;
          const system = matchMedia('(prefers-color-scheme: dark)');
          const key = 'theme';

          try {
            const saved = localStorage.getItem(key);
            if (saved === 'dark' || saved === 'light') root.dataset.theme = saved;
          } catch {}

          const isDark = () => (root.dataset.theme ?? (system.matches ? 'dark' : 'light')) === 'dark';

          document.addEventListener('DOMContentLoaded', () => {
            const toggle = document.getElementById('theme-toggle');
            const update = () => toggle.setAttribute('aria-pressed', String(isDark()));

            toggle.addEventListener('click', () => {
              const theme = isDark() ? 'light' : 'dark';
              root.dataset.theme = theme;
              try { localStorage.setItem(key, theme); } catch {}
              update();
            });

            system.addEventListener('change', update);
            update();
            toggle.hidden = false;
          });
        })();
      </script>
      <link rel="icon" href="/favicon.ico" sizes="16x16 32x32">
      <link rel="icon" href="/favicon-32.png" type="image/png" sizes="32x32">
      <link rel="icon" href="/favicon.svg" type="image/svg+xml" sizes="any">
      <link rel="apple-touch-icon" href="/apple-touch-icon.png" sizes="180x180">
      <link rel="stylesheet" href="/css/site.css">
    </head>
    <body class="#{page_class}">
      #{render_nav(active_page, page_class)}
      #{content}
      <footer>Built with Elixir</footer>
    </body>
    </html>
    """
  end
end
