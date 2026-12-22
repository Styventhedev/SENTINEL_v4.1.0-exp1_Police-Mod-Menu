from pathlib import Path
import shutil
import subprocess
import pytest

ROOT = Path(__file__).resolve().parents[1]


def test_native_core_compiles_and_runs():
    if shutil.which("cc") is None:
        pytest.skip("C compiler not available on this host")

    exe = ROOT / "tests" / "native_core_test.exe"
    command = [
        "cc",
        "-std=c11",
        "-Wall",
        "-Wextra",
        "-I",
        str(ROOT / "native" / "include"),
        str(ROOT / "tests" / "test_native_core.c"),
        str(ROOT / "native" / "src" / "core.c"),
        str(ROOT / "native" / "src" / "modules.c"),
        "-o",
        str(exe),
    ]
    subprocess.run(command, check=True)
    subprocess.run([str(exe)], check=True)
    exe.unlink(missing_ok=True)
