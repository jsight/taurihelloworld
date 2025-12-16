defmodule TodoAppWeb.Layouts do
  @moduledoc """
  Layout components for TodoApp application.
  """

  use TodoAppWeb, :html

  import Phoenix.Component

  def root(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en" class="[&:has(:root)]:h-full [&:has(:root)]:w-full" data-theme="light">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta name="csrf-token" content={Phoenix.Controller.get_csrf_token()} />
        <.live_title suffix=" · TodoApp">
          <%= assigns[:page_title] || "TodoApp" %>
        </.live_title>
        <link phx-track-static rel="stylesheet" href={~p"/assets/app.css"} />
        <script defer phx-track-static type="text/javascript" src={~p"/assets/app.js"}>
        </script>
      </head>
      <body class="h-full w-full bg-base-100">
        <%= @inner_content %>
      </body>
    </html>
    """
  end

  attr(:flash, :map, default: %{})
  attr(:rest, :global)

  slot(:content, required: true)

  def app(assigns) do
    ~H"""
    <div class="min-h-screen flex flex-col">
      <!-- Header -->
      <header class="bg-white shadow-sm border-b border-gray-200">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex justify-between items-center h-16">
            <div class="flex items-center space-x-8">
              <.link href="/" class="text-2xl font-bold text-gray-900 hover:text-red-500 transition-colors">
                TodoApp
              </.link>
            </div>
          </div>
        </div>
      </header>

      <!-- Main Layout -->
      <div class="flex-1 flex">
        <!-- Sidebar -->
        <aside class="w-64 bg-gray-50 border-r border-gray-200 hidden lg:block">
          <div class="p-6 space-y-6">
            <div>
              <h3 class="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-3">Quick Access</h3>
              <nav class="space-y-1">
                <.link href="/todos" class="flex items-center px-3 py-2 text-sm font-medium text-gray-900 bg-red-50 rounded-lg">
                  <.icon name="hero-home" class="w-5 h-5 mr-3 text-red-500" />
                  All Tasks
                </.link>
                <.link href="/todos?filter=today" class="flex items-center px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 rounded-lg transition-colors">
                  <.icon name="hero-calendar-days" class="w-5 h-5 mr-3 text-gray-400" />
                  Today
                </.link>
                <.link href="/todos?filter=upcoming" class="flex items-center px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 rounded-lg transition-colors">
                  <.icon name="hero-clock" class="w-5 h-5 mr-3 text-gray-400" />
                  Upcoming
                </.link>
              </nav>
            </div>

            <div>
              <h3 class="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-3">Categories</h3>
              <nav class="space-y-1">
                <.link href="/todos?category=personal" class="flex items-center px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 rounded-lg transition-colors">
                  <.icon name="hero-user" class="w-5 h-5 mr-3 text-gray-400" />
                  Personal
                </.link>
                <.link href="/todos?category=work" class="flex items-center px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 rounded-lg transition-colors">
                  <.icon name="hero-briefcase" class="w-5 h-5 mr-3 text-gray-400" />
                  Work
                </.link>
                <.link href="/todos?category=shopping" class="flex items-center px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 rounded-lg transition-colors">
                  <.icon name="hero-shopping-cart" class="w-5 h-5 mr-3 text-gray-400" />
                  Shopping
                </.link>
              </nav>
            </div>
          </div>
        </aside>

        <!-- Main Content -->
        <main class="flex-1 overflow-y-auto bg-white">
          <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
            <!-- Flash Messages -->
            <.flash_group flash={@flash} />

            <!-- Content -->
            <%= render_slot(@content) %>
          </div>
        </main>
      </div>
    </div>
    """
  end

  attr(:flash, :map, default: %{})

  def flash_group(assigns) do
    ~H"""
    <div id="flash-group" class="mb-6">
      <%= for {kind, message} <- @flash do %>
        <div class={["flex items-center p-4 mb-4 rounded-lg", flash_classes(kind)]} role="alert">
          <.icon name={"hero-#{flash_icon(kind)}"} class="w-5 h-5 mr-3" />
          <span class="flex-1"><%= message %></span>
          <button type="button" class="ml-4 hover:opacity-70 transition-opacity" phx-click="lv:clear-flash" phx-value-key={kind}>
            <.icon name="hero-x-mark" class="w-5 h-5" />
          </button>
        </div>
      <% end %>
    </div>
    """
  end

  defp flash_classes("info"), do: "bg-blue-50 text-blue-800 border border-blue-200"
  defp flash_classes("success"), do: "bg-green-50 text-green-800 border border-green-200"
  defp flash_classes("warning"), do: "bg-orange-50 text-orange-800 border border-orange-200"
  defp flash_classes("error"), do: "bg-red-50 text-red-800 border border-red-200"
  defp flash_classes(_), do: "bg-gray-50 text-gray-800 border border-gray-200"

  defp flash_icon("info"), do: "information-circle"
  defp flash_icon("success"), do: "check-circle"
  defp flash_icon("warning"), do: "exclamation-triangle"
  defp flash_icon("error"), do: "exclamation-circle"
  defp flash_icon(_), do: "information-circle"
end
