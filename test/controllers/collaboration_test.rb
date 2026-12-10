require "test_helper"

class CollaborationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @task = tasks(:one) # de Ana, Beto colabora
  end

  test "un colaborador ve y edita la tarea compartida" do
    sign_in users(:two)
    get task_path(@task)
    assert_response :success

    patch task_path(@task), params: { task: { progress: 40 } }
    assert_equal 40, @task.reload.progress
  end

  test "un colaborador no puede eliminar la tarea" do
    sign_in users(:two)
    delete task_path(@task)
    assert_response :not_found
    assert Task.exists?(@task.id)
  end

  test "alguien sin acceso no puede ver la tarea" do
    sign_in users(:three)
    get task_path(@task)
    assert_response :not_found
  end

  test "un colaborador registra avances en la bitácora" do
    sign_in users(:two)
    assert_difference -> { @task.comments.count } do
      post task_comments_path(@task), params: { comment: { body: "Hablé con el cliente" } }
    end
    assert_redirected_to task_path(@task, anchor: "bitacora")
  end

  test "el dueño invita y se envía un correo" do
    sign_in users(:one)
    assert_enqueued_emails 1 do
      post task_memberships_path(@task), params: { email: "carla@example.com" }
    end
    assert_includes @task.collaborators.reload, users(:three)
  end

  test "un colaborador no puede invitar" do
    sign_in users(:two)
    assert_no_difference -> { TaskMembership.count } do
      post task_memberships_path(@task), params: { email: "carla@example.com" }
    end
  end

  test "un colaborador puede salirse de la tarea" do
    sign_in users(:two)
    delete task_membership_path(@task, task_memberships(:beto_on_ana_task))
    assert_not_includes @task.collaborators.reload, users(:two)
  end

  test "el tablero y el dashboard muestran tareas compartidas" do
    sign_in users(:two)
    get tasks_path(scope: "shared")
    assert_response :success
    assert_match "Compartida por Ana", response.body
    get root_path
    assert_response :success
  end
end
