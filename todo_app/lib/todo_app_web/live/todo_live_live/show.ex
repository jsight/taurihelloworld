defmodule TodoAppWeb.TodoLiveLive.Show do
  use TodoAppWeb, :live_view

  alias TodoApp.Todos

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Todo live {@todo_live.id}
        <:subtitle>This is a todo_live record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/todos"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/todos/#{@todo_live}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit todo_live
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Title">{@todo_live.title}</:item>
        <:item title="Description">{@todo_live.description}</:item>
        <:item title="Completed">{@todo_live.completed}</:item>
        <:item title="Priority">{@todo_live.priority}</:item>
        <:item title="Due date">{@todo_live.due_date}</:item>
        <:item title="Position">{@todo_live.position}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Todo live")
     |> assign(:todo_live, Todos.get_todo_live!(id))}
  end
end
