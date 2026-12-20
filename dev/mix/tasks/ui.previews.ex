defmodule Mix.Tasks.Ui.Previews do
  use Mix.Task

  alias Ckochx.UiPreview

  @shortdoc "Export standalone ckochx UI previews"
  @requirements ["compile"]

  @impl Mix.Task
  def run([directory, "--current"]) do
    File.mkdir_p!(directory)

    for theme <- ~w(light dark) do
      path = Path.join(directory, "ckochx-current-#{theme}.html")
      File.write!(path, UiPreview.render_current(theme))
      Mix.shell().info(path)
    end
  end

  def run([directory]) do
    File.mkdir_p!(directory)

    Enum.each(UiPreview.versions(), fn version ->
      path = Path.join(directory, "ckochx-#{version}.html")
      File.write!(path, UiPreview.render(version))
      Mix.shell().info(path)
    end)
  end

  def run(_args), do: Mix.raise("Usage: mix ui.previews OUTPUT_DIRECTORY [--current]")
end
