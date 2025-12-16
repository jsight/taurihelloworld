defmodule TodoAppWeb.TodoLiveLive.Form do
  use TodoAppWeb, :live_view

  alias TodoApp.Todos
  alias TodoApp.Todos.TodoLive

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <:content>
        <.header>
          {@page_title}
          <:subtitle>Use this form to manage todo_live records in your database.</:subtitle>
        </.header>

        <.form for={@form} id="todo_live-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:title]} type="text" label="Title" />
        <.input field={@form[:description]} type="textarea" label="Description" />
        <.input field={@form[:completed]} type="checkbox" label="Completed" />
        <.input field={@form[:priority]} type="number" label="Priority" min="1" max="5" />
        <.input field={@form[:due_date]} type="datetime-local" label="Due date" />
        <.input field={@form[:position]} type="number" label="Position" min="0" />
          <footer>
            <.button type="submit" phx-disable-with="Saving..." variant="primary">Save Todo live</.button>
            <.button phx-click="cancel">Cancel</.button>
          </footer>
        </.form>
      </:content>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    todo_live = Todos.get_todo_live!(id)

    socket
    |> assign(:page_title, "Edit Todo live")
    |> assign(:todo_live, todo_live)
    |> assign(:form, to_form(Todos.change_todo_live(todo_live)))
  end

  defp apply_action(socket, :new, _params) do
    todo_live = %TodoLive{}

    socket
    |> assign(:page_title, "New Todo live")
    |> assign(:todo_live, todo_live)
    |> assign(:form, to_form(Todos.change_todo_live(todo_live)))
  end

  @impl true
  def handle_event("validate", %{"todo_live" => todo_live_params}, socket) do
    changeset = Todos.change_todo_live(socket.assigns.todo_live, todo_live_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"todo_live" => todo_live_params}, socket) do
    save_todo_live(socket, socket.assigns.live_action, todo_live_params)
  end

  defp save_todo_live(socket, :edit, todo_live_params) do
    case Todos.update_todo_live(socket.assigns.todo_live, todo_live_params) do
      {:ok, todo_live} ->
        {:noreply,
         socket
         |> put_flash(:info, "Todo live updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, todo_live))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_todo_live(socket, :new, todo_live_params) do
    IO.inspect(todo_live_params, label: "Creating todo with params")

    case Todos.create_todo_live(todo_live_params) do
      {:ok, todo_live} ->
        IO.inspect(todo_live, label: "Successfully created todo")

        {:noreply,
         socket
         |> put_flash(:info, "Todo live created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, todo_live))}

      {:error, %Ecto.Changeset{} = changeset} ->
        IO.inspect(changeset, label: "Failed to create todo - errors")

        {:noreply,
         socket
         |> put_flash(:error, "Failed to create todo. Please check form.")
         |> assign(form: to_form(changeset, action: :new))}
    end
  end

  defp return_path("index", _todo_live), do: ~p"/todos"
  defp return_path("show", todo_live), do: ~p"/todos/#{todo_live}"
end
