defmodule TodoAppWeb.CoreComponents do
  @moduledoc """
  Core reusable components for TodoApp application.
  """

  use Phoenix.Component

  attr(:name, :string, required: true)
  attr(:class, :string, default: nil)

  def icon(assigns) do
    ~H"""
    <span class={"#{@class}"}>
      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-5 h-5">
        <%= case @name do %>
          <% "hero-home" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="m2.25 12 8.954-8.955c.44-.439 1.152-.439 1.591 0L21.75 12M4.5 9.75v10.125c0 .621.504 1.125 1.125 1.125H9.75v-4.875c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125V21h4.125c.621 0 1.125-.504 1.125-1.125V9.75M8.25 21h8.25" />
          <% "hero-plus" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" />
          <% "hero-bars-3" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M3.75 6.75h16.5M3.75 12h16.5m-16.5 5.25h16.5" />
          <% "hero-calendar-days" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 0 1 2.25-2.25h13.5A2.25 2.25 0 0 1 21 7.5v11.25m-18 0A2.25 2.25 0 0 0 5.25 21h13.5A2.25 2.25 0 0 0 21 18.75m-18 0v-7.5A2.25 2.25 0 0 1 5.25 9h13.5A2.25 2.25 0 0 1 21 11.25v7.5" />
          <% "hero-clock" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
          <% "hero-user" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 6a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0ZM4.501 20.118a7.5 7.5 0 0 1 14.998 0A17.933 17.933 0 0 1 12 21.75c-2.676 0-5.216-.584-7.499-1.632Z" />
          <% "hero-briefcase" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M20.25 14.15v4.25c0 1.094-.787 2.036-1.872 2.18-2.087.277-4.216.42-6.378.42s-4.291-.143-6.378-.42c-1.085-.144-1.872-1.086-1.872-2.18v-4.25m16.5 0a2.18 2.18 0 0 0 .75-1.661V8.706c0-1.081-.768-2.015-1.837-2.175a48.114 48.114 0 0 0-3.413-.387m4.5 8.006c-.194.165-.42.295-.673.38A23.978 23.978 0 0 1 12 15.75c-2.648 0-5.195-.429-7.577-1.22a2.016 2.016 0 0 1-.673-.38m0 0A2.18 2.18 0 0 1 3 12.489V8.706c0-1.081.768-2.015 1.837-2.175a48.111 48.111 0 0 1 3.413-.387m7.5 0V5.25A2.25 2.25 0 0 0 13.5 3h-3a2.25 2.25 0 0 0-2.25 2.25v.894m7.5 0a48.667 48.667 0 0 0-7.5 0M12 12.75h.008v.008H12v-.008Z" />
          <% "hero-shopping-cart" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M2.25 3h1.386c.51 0 .955.343 1.087.835l.383 1.437M7.5 14.25a3 3 0 0 0-3 3h15.75m-12.75-3h11.218c1.121-2.3 2.1-4.684 2.924-7.138a60.114 60.114 0 0 0-16.536-1.84M7.5 14.25 5.106 5.272M6 20.25a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Zm12.75 0a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Z" />
          <% "hero-x-mark" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
          <% "hero-information-circle" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="m11.25 11.25.041-.02a.75.75 0 0 1 1.063.852l-.708 2.836a.75.75 0 0 0 1.063.853l.041-.021M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Zm-9-3.75h.008v.008H12V8.25Z" />
          <% "hero-check-circle" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
          <% "hero-exclamation-triangle" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z" />
          <% "hero-exclamation-circle" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m9-.75a9 9 0 1 1-18 0 9 9 0 0 1 18 0Zm-9 3.75h.008v.008H12v-.008Z" />
          <% "hero-pencil" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="m16.862 4.487 1.687-1.688a1.875 1.875 0 1 1 2.652 2.652L10.582 16.07a4.5 4.5 0 0 1-1.897 1.13L6 18l.8-2.685a4.5 4.5 0 0 1 1.13-1.897l8.932-8.931Zm0 0L19.5 7.125M18 14v4.75A2.25 2.25 0 0 1 15.75 21H5.25A2.25 2.25 0 0 1 3 18.75V8.25A2.25 2.25 0 0 1 5.25 6H10" />
          <% "hero-trash" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="m14.74 9-.346 9m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673a2.25 2.25 0 0 1-2.244 2.077H8.084a2.25 2.25 0 0 1-2.244-2.077L4.772 5.79m14.456 0a48.108 48.108 0 0 0-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.11 48.11 0 0 1 3.478-.397m7.5 0v-.916c0-1.18-.91-2.164-2.09-2.201a51.964 51.964 0 0 0-3.32 0c-1.18.037-2.09 1.022-2.09 2.201v.916m7.5 0a48.667 48.667 0 0 0-7.5 0" />
          <% "hero-inbox" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" />
          <% "hero-list-bullet" -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M8.25 6.75h12M8.25 12h12m-12 5.25h12M3.75 6.75h.007v.008H3.75V6.75Zm.375 0a.375.375 0 1 1-.75 0 .375.375 0 0 1 .75 0ZM3.75 12h.007v.008H3.75V12Zm.375 0a.375.375 0 1 1-.75 0 .375.375 0 0 1 .75 0Zm-.375 5.25h.007v.008H3.75v-.008Zm.375 0a.375.375 0 1 1-.75 0 .375.375 0 0 1 .75 0Z" />
          <% _ -> %>
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
        <% end %>
      </svg>
    </span>
    """
  end

  attr(:type, :string, default: "button")
  attr(:class, :string, default: nil)
  attr(:variant, :string, default: "primary")
  attr(:size, :string, default: "md")
  attr(:navigate, :string, default: nil)
  attr(:rest, :global, include: ~w(disabled form name value))

  slot(:inner_block, required: true)

  def button(assigns) do
    assigns =
      assigns
      |> assign_new(:class, fn ->
        base_classes =
          "inline-flex items-center justify-center rounded-md text-sm font-medium transition-colors duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed"

        variant_classes =
          case assigns[:variant] do
            "primary" ->
              "bg-primary text-primary-content hover:bg-primary/90 focus:ring-primary"

            "secondary" ->
              "bg-secondary text-secondary-content hover:bg-secondary/90 focus:ring-secondary"

            "ghost" ->
              "bg-transparent text-base-content hover:bg-base-200 focus:ring-base-500"

            "outline" ->
              "border border-base-300 bg-base-100 text-base-content hover:bg-base-200 focus:ring-base-500"

            _ ->
              "bg-base-100 text-base-content border border-base-300 hover:bg-base-200 focus:ring-base-500"
          end

        size_classes =
          case assigns[:size] do
            "sm" -> "px-2 py-1 text-xs"
            "lg" -> "px-6 py-3 text-base"
            _ -> "px-4 py-2 text-sm"
          end

        base_classes <> " " <> variant_classes <> " " <> size_classes
      end)

    ~H"""
    <button
      type={@type}
      class={@class}
      {@rest}
    >
      <%= render_slot(@inner_block) %>
    </button>
    """
  end

  attr(:id, :string, required: true)
  attr(:rows, :list, required: true)
  attr(:row_click, :any, default: nil)
  attr(:rest, :global)

  slot :col, required: true do
    attr(:label, :string)
  end

  slot :action, required: false do
    attr(:label, :string)
  end

  def table(assigns) do
    ~H"""
    <div class="overflow-x-auto">
      <table class="table table-zebra w-full">
        <thead>
          <tr>
            <%= for col <- @col do %>
              <th><%= col[:label] %></th>
            <% end %>
            <%= for action <- @action do %>
              <th><%= action[:label] || "Actions" %></th>
            <% end %>
          </tr>
        </thead>
        <tbody>
          <%= for {id, item} <- @rows do %>
            <tr id={id} phx-click={@row_click} class="hover">
              <%= for col <- @col do %>
                <td><%= render_slot(col, {id, item}) %></td>
              <% end %>
              <%= for action <- @action do %>
                <td><%= render_slot(action, {id, item}) %></td>
              <% end %>
            </tr>
          <% end %>
        </tbody>
      </table>
    </div>
    """
  end

  attr(:class, :string, default: nil)

  slot(:inner_block, required: true)
  slot(:actions)

  def header(assigns) do
    ~H"""
    <header class={[ "flex justify-between items-center py-4", @class ]}>
      <div>
        <%= render_slot(@inner_block) %>
      </div>
      <div :if={@actions != []} class="flex gap-2">
        <%= render_slot(@actions) %>
      </div>
    </header>
    """
  end

  attr(:for, :string, default: nil)
  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:type, :string, default: "text")
  attr(:label, :string, default: nil)
  attr(:value, :string, default: nil)
  attr(:class, :string, default: nil)

  attr(:rest, :global,
    include:
      ~w(autocomplete disabled max min maxlength minlength multiple pattern placeholder readonly required rows size step)
  )

  slot(:inner_block)

  def input(assigns) do
    assigns =
      assign_new(assigns, :value, fn ->
        Phoenix.HTML.Form.normalize_value(assigns[:type] || "text", assigns[:field].value)
      end)

    ~H"""
    <div phx-feedback-for={@field.name}>
      <.label for={@field.id}><%= @label %></.label>
      <input
        type={@type}
        name={@field.name}
        id={@field.id}
        value={@value}
        class={[
          "mt-2 block w-full rounded-lg border-base-300 bg-base-100 phx-input-error",
          "focus:ring-primary focus:border-primary py-2 px-3 text-sm",
          "focus:outline-none focus:ring-2 focus:ring-offset-2",
          @class
        ]}
        {@rest}
      />
      <.error :for={msg <- @field.errors}><%= translate_error(msg) %></.error>
    </div>
    """
  end

  attr(:for, :string, default: nil)
  attr(:class, :string, default: nil)

  slot(:inner_block, required: true)

  def label(assigns) do
    ~H"""
    <label for={@for} class={["block text-sm font-medium text-base-content", @class]}>
      <%= render_slot(@inner_block) %>
    </label>
    """
  end

  attr(:class, :string, default: nil)

  slot(:inner_block, required: true)

  def error(assigns) do
    ~H"""
    <p class={["mt-1 text-sm text-error", @class]}>
      <%= render_slot(@inner_block) %>
    </p>
    """
  end

  attr(:rest, :global)

  slot :item, required: true do
    attr(:class, :string)
  end

  def list(assigns) do
    ~H"""
    <div class="space-y-4" {@rest}>
      <%= for item <- @item do %>
        <div class={["p-4 bg-base-100 rounded-lg border border-base-300", item[:class]]}>
          <%= render_slot(item) %>
        </div>
      <% end %>
    </div>
    """
  end

  defp translate_error({msg, _opts}), do: msg
  defp translate_error(msg), do: msg
end
