from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
lua = (ROOT / "A_COPIER_SUR_PS4" / "SENTINEL.lua").read_text(encoding="utf-8")
template = (ROOT / "ADAPTERS" / "adapter_template.lua").read_text(encoding="utf-8")

def test_network_disabled_by_default():
    assert 'runtime = { allowNetwork = false }' in lua

def test_host_contract_present():
    for token in ('SENTINEL_HOST', 'networkSessions', 'function N.hostInfo()'):
        assert token in lua

def test_template_is_explicitly_unimplemented():
    assert 'REPLACE_WITH_RUNTIME_ID' in template
    assert 'return nil' in template
