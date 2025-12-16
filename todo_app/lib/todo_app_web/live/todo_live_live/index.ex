defmodule TodoAppWeb.TodoLiveLive.Index do
  use TodoAppWeb, :live_view

  alias TodoApp.Todos
  alias Phoenix.LiveView.JS

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <:content>
        <div class="space-y-6">
      <!-- Page Header -->
      <div class="flex items-center justify-between mb-8">
        <div>
          <h1 class="text-3xl font-bold text-gray-900">My Tasks</h1>
          <p class="mt-1 text-sm text-gray-500">Manage and track your daily tasks</p>
        </div>
        <.button variant="primary" phx-click="new_task">
          <.icon name="hero-plus" class="w-5 h-5 mr-2" />
          New Task
        </.button>
      </div>

      <!-- Task Stats -->
      <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6 hover:shadow-md transition-shadow">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <div class="p-3 bg-red-50 rounded-lg">
                <.icon name="hero-list-bullet" class="w-6 h-6 text-red-500" />
              </div>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">Total Tasks</dt>
                <dd class="flex items-baseline">
                  <div class="text-2xl font-semibold text-gray-900"><%= length(@todos) %></div>
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6 hover:shadow-md transition-shadow">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <div class="p-3 bg-green-50 rounded-lg">
                <.icon name="hero-check-circle" class="w-6 h-6 text-green-500" />
              </div>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">Completed</dt>
                <dd class="flex items-baseline">
                  <div class="text-2xl font-semibold text-gray-900">
                    <%= @todos |> Enum.count(fn todo -> todo.completed end) %>
                  </div>
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6 hover:shadow-md transition-shadow">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <div class="p-3 bg-orange-50 rounded-lg">
                <.icon name="hero-clock" class="w-6 h-6 text-orange-500" />
              </div>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">Pending</dt>
                <dd class="flex items-baseline">
                  <div class="text-2xl font-semibold text-gray-900">
                    <%= @todos |> Enum.count(fn todo -> !todo.completed end) %>
                  </div>
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6 hover:shadow-md transition-shadow">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <div class="p-3 bg-purple-50 rounded-lg">
                <.icon name="hero-exclamation-triangle" class="w-6 h-6 text-purple-500" />
              </div>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">High Priority</dt>
                <dd class="flex items-baseline">
                  <div class="text-2xl font-semibold text-gray-900">
                    <%= @todos |> Enum.count(fn todo -> todo.priority >= 4 end) %>
                  </div>
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>

      <!-- Task List -->
      <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
        <%= if Enum.empty?(@todos) do %>
          <div class="text-center py-16 px-6">
            <div class="inline-flex items-center justify-center w-16 h-16 rounded-full bg-gray-100 mb-4">
              <.icon name="hero-inbox" class="w-8 h-8 text-gray-400" />
            </div>
            <h3 class="text-lg font-medium text-gray-900 mb-2">No tasks yet</h3>
            <p class="text-gray-500 mb-6">Create your first task to get started with your productivity journey</p>
            <.button variant="primary" phx-click="new_task">
              <.icon name="hero-plus" class="w-5 h-5 mr-2" />
              Create Task
            </.button>
          </div>
        <% else %>
          <div class="divide-y divide-gray-200" phx-update="stream" id="todos">
            <%= for {id, todo} <- @streams.todos do %>
              <div id={id} class="p-4 hover:bg-gray-50 transition-colors">
                <div class="flex items-start space-x-4">
                  <!-- Checkbox -->
                  <div class="flex items-center h-6 mt-1">
                    <input
                      type="checkbox"
                      checked={todo.completed}
                      phx-click="toggle_completed"
                      phx-value-id={todo.id}
                      class="checkbox"
                    />
                  </div>

                  <!-- Task Content -->
                  <div class="flex-1 min-w-0">
                    <h3 class={"text-base font-medium #{if todo.completed, do: "line-through text-gray-400", else: "text-gray-900"}"}>
                      <%= todo.title %>
                    </h3>
                    <%= if todo.description do %>
                      <p class="mt-1 text-sm text-gray-500"><%= todo.description %></p>
                    <% end %>

                    <!-- Task Metadata -->
                    <div class="flex flex-wrap gap-2 mt-3">
                      <%= if todo.priority && todo.priority > 0 do %>
                        <span class={priority_badge_class(todo.priority)}>
                          Priority <%= todo.priority %>
                        </span>
                      <% end %>

                      <%= if todo.due_date do %>
                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                          <.icon name="hero-calendar-days" class="w-3 h-3 mr-1" />
                          <%= Calendar.strftime(todo.due_date, "%b %d, %Y") %>
                        </span>
                      <% end %>
                    </div>
                  </div>

                  <!-- Actions -->
                  <div class="flex items-center space-x-2">
                    <button
                      phx-click="edit"
                      phx-value-id={todo.id}
                      class="p-2 text-gray-400 hover:text-gray-600 hover:bg-gray-100 rounded-lg transition-colors"
                      title="Edit task"
                    >
                      <.icon name="hero-pencil" class="w-5 h-5" />
                    </button>
                    <button
                      phx-click="delete"
                      phx-value-id={todo.id}
                      data-confirm="Are you sure you want to delete this task?"
                      class="p-2 text-gray-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                      title="Delete task"
                    >
                      <.icon name="hero-trash" class="w-5 h-5" />
                    </button>
                  </div>
                </div>
              </div>
            <% end %>
          </div>
        <% end %>
      </div>
      </div>
      </:content>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    todos = list_todos()

    {:ok,
     socket
     |> assign(:page_title, "Listing Todos")
     |> assign(:todos, todos)
     |> stream(:todos, todos)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    todo_live = Todos.get_todo_live!(id)
    {:ok, _} = Todos.delete_todo_live(todo_live)

    updated_todos = List.delete(socket.assigns.todos, todo_live)

    {:noreply,
     socket
     |> assign(:todos, updated_todos)
     |> stream_delete(:todos, todo_live)}
  end

  @impl true
  def handle_event("toggle_completed", %{"id" => id}, socket) do
    todo_live = Todos.get_todo_live!(id)
    {:ok, todo_live} = Todos.complete_todo(todo_live)

    updated_todos =
      Enum.map(socket.assigns.todos, fn todo ->
        if todo.id == todo_live.id, do: todo_live, else: todo
      end)

    {:noreply,
     socket
     |> assign(:todos, updated_todos)
     |> stream_insert(:todos, todo_live)}
  end

  @impl true
  def handle_event("edit", %{"id" => id}, socket) do
    {:noreply, push_navigate(socket, to: "/todos/#{id}/edit")}
  end

  @impl true
  def handle_event("new_task", _params, socket) do
    {:noreply, push_navigate(socket, to: "/todos/new")}
  end

  defp list_todos() do
    Todos.list_todos()
  end

  defp priority_badge_class(priority) when priority >= 4,
    do: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800"

  defp priority_badge_class(priority) when priority == 3,
    do: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-orange-100 text-orange-800"

  defp priority_badge_class(priority) when priority >= 1,
    do: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800"

  defp priority_badge_class(_),
    do: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800"
end
