require "test_helper"

class TaskTest < ActiveSupport::TestCase
  setup do
    @task  = tasks(:one)   # de Ana, Beto colabora
    @ana   = users(:one)
    @beto  = users(:two)
    @carla = users(:three)
  end

  teardown { Current.reset }

  test "accessible_by incluye tareas propias y compartidas" do
    assert_includes Task.accessible_by(@beto), @task
    assert_includes Task.accessible_by(@beto), tasks(:two)
    assert_not_includes Task.accessible_by(@carla), @task
  end

  test "invitar a un usuario existente crea la membresía" do
    record = @task.invite(" CARLA@example.com ", by: @ana)
    assert_kind_of TaskMembership, record
    assert_includes @task.collaborators.reload, @carla
  end

  test "invitar a un correo sin cuenta deja una invitación pendiente que se acepta al registrarse" do
    record = @task.invite("nuevo@example.com", by: @ana)
    assert_kind_of Invitation, record
    assert record.persisted?

    nuevo = User.create!(email: "Nuevo@example.com", password: "password123")
    assert_includes @task.collaborators.reload, nuevo
    assert_empty @task.invitations.reload
  end

  test "no se puede invitar al dueño ni duplicar colaboradores" do
    assert_not @task.invite(@ana.email, by: @ana).persisted?
    assert_not @task.invite(@beto.email, by: @ana).persisted?
  end

  test "la actividad se atribuye a quien hace el cambio" do
    Current.user = @beto
    @task.update!(title: "Nuevo título")
    activity = @task.activities.recent.first
    assert_equal @beto, activity.user
    assert_equal "Beto actualizó «Nuevo título»", activity.description(@ana)
    assert_equal "Actualizaste «Nuevo título»", activity.description(@beto)
  end

  test "registrar en la bitácora deja actividad" do
    assert_difference -> { @task.activities.where(action: "commented").count } do
      @task.comments.create!(user: @beto, body: "Avancé con el diseño")
    end
  end

  test "eliminar la tarea conserva el historial" do
    Current.user = @ana
    assert_difference -> { Activity.count }, 1 do
      @task.destroy!
    end
    assert Activity.where(action: "deleted", task_id: nil).exists?
  end
end
