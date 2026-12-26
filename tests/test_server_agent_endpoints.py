import pytest


def test_agent_tools_list_endpoint(api_client):
    status, data = api_client.get("/api/agent/tools")
    assert status == 200
    assert data.get("ok") is True
    assert "tools" in data
    assert "shell_exec" in data["tools"]
    assert "make_project_ready" in data["tools"]


def test_agent_execute_tool_endpoint(api_client):
    payload = {
        "tool_name": "shell_exec",
        "params": {"command": "python --version"}
    }
    status, data = api_client.post("/api/agent/execute_tool", payload)
    assert status == 200
    assert data.get("ok") is True
    assert "returncode" in data


def test_project_make_ready_endpoint(api_client):
    payload = {
        "project_path": "."
    }
    status, data = api_client.post("/api/project/make_ready", payload)
    assert status == 200
    assert data.get("ok") is True
    assert data.get("is_ready") is True
    assert "actions_taken" in data
