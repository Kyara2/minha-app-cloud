from app import app

ALUNO_ID = "aluno-7876"


def test_health_retorna_200_e_aluno_id():
    resp = app.test_client().get("/health")
    assert resp.status_code == 200
    assert resp.get_json()["status"] == "ok"
    assert resp.get_json()["aluno_id"] == ALUNO_ID


def test_put_com_nome_retorna_200():
    resp = app.test_client().put("/itens/1", json={"nome": "Sensor-A"})
    assert resp.status_code == 200
    assert resp.get_json() == {"id": "1", "nome": "Sensor-A"}


def test_put_sem_nome_retorna_400():
    resp = app.test_client().put("/itens/1", json={"tipo": "sensor"})
    assert resp.status_code == 400
