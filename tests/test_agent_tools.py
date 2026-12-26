import os
import pytest
import agent_tools


def test_file_read_and_write(tmp_path):
    test_file = str(tmp_path / "sample.txt")
    res_write = agent_tools.file_write(test_file, "Line 1\nLine 2\nLine 3\n")
    assert res_write["ok"] is True
    assert res_write["bytes_written"] > 0

    res_read = agent_tools.file_read(test_file, start_line=1, end_line=2)
    assert res_read["ok"] is True
    assert "Line 1" in res_read["content"]
    assert "Line 2" in res_read["content"]
    assert "Line 3" not in res_read["content"]


def test_file_patch(tmp_path):
    test_file = str(tmp_path / "patch_target.py")
    agent_tools.file_write(test_file, "def old_func(): pass\n")
    
    res_patch = agent_tools.file_patch(test_file, "old_func", "new_func")
    assert res_patch["ok"] is True
    assert res_patch["replaced_count"] == 1

    res_read = agent_tools.file_read(test_file)
    assert "def new_func(): pass" in res_read["content"]


def test_shell_exec():
    res = agent_tools.shell_exec("python --version")
    assert res["ok"] is True
    assert res["returncode"] == 0


def test_execute_tool_dispatcher(tmp_path):
    target_file = str(tmp_path / "dispatch.txt")
    res = agent_tools.execute_tool("file_write", {"path": target_file, "content": "hello dispatch"})
    assert res["ok"] is True
    assert os.path.exists(target_file)


def test_make_project_ready(tmp_path):
    proj_dir = str(tmp_path / "mock_project")
    os.makedirs(proj_dir, exist_ok=True)
    res = agent_tools.make_project_ready(proj_dir)
    assert res["ok"] is True
    assert res["is_ready"] is True
    assert os.path.exists(os.path.join(proj_dir, ".env"))
