"""Configuration and hygiene validation suite for BankSOC Lab."""

from pathlib import Path
import os
import re
import xml.etree.ElementTree as ET
import yaml

ROOT = Path(__file__).resolve().parent.parent


def _parse_wazuh_xml(path: Path) -> ET.Element:
    """Wrap multi-root Wazuh XML files in a synthetic <root> element for parsing."""
    raw = path.read_text(encoding="utf-8")
    return ET.fromstring(f"<root>\n{raw}\n</root>")


def test_compose_networks_and_services():
    compose_path = ROOT / "infra" / "compose.yaml"
    assert compose_path.is_file(), "infra/compose.yaml is missing"
    data = yaml.safe_load(compose_path.read_text(encoding="utf-8"))

    expected_subnets = {
        "wan_sim": "10.0.0.0/24",
        "dmz": "10.10.10.0/24",
        "corp": "10.20.10.0/24",
        "soc_mgmt": "10.30.10.0/24",
    }
    networks = data.get("networks", {})
    for net_name, subnet in expected_subnets.items():
        assert net_name in networks, f"Missing network {net_name}"
        assert networks[net_name].get("internal") is True, f"{net_name} must be internal: true"
        configs = networks[net_name].get("ipam", {}).get("config", [])
        assert any(c.get("subnet") == subnet for c in configs), f"{net_name} missing subnet {subnet}"

    services = data.get("services", {})
    for svc in ("firewall", "dmz-web", "corp-linux", "attacker", "sensor", "wazuh"):
        assert svc in services, f"Missing required service: {svc}"


def test_nftables_default_deny_and_logging():
    nft_path = ROOT / "infra" / "firewall" / "nftables.conf"
    assert nft_path.is_file()
    content = nft_path.read_text(encoding="utf-8")
    assert "policy drop;" in content
    assert 'log prefix "BANKSOC-DROP:' in content
    assert "wan-to-internal" in content


def test_wazuh_decoders_and_rules_xml():
    decoders_path = ROOT / "detections" / "wazuh-decoders" / "local_decoder.xml"
    rules_path = ROOT / "detections" / "wazuh-rules" / "local_rules.xml"
    assert decoders_path.is_file()
    assert rules_path.is_file()

    dec_root = _parse_wazuh_xml(decoders_path)
    decoders = dec_root.findall("decoder")
    assert len(decoders) >= 1, "Expected at least one custom decoder"

    rule_root = _parse_wazuh_xml(rules_path)
    rules = rule_root.findall(".//rule")
    assert len(rules) >= 6, "Expected custom Wazuh rules for firewall, LAB-01..04, Suricata, Zeek"

    mitre_ids = [m.text for m in rule_root.findall(".//mitre/id") if m.text]
    assert len(mitre_ids) >= 4, "Expected MITRE ATT&CK <mitre><id> mappings"

    for rule in rules:
        rid = int(rule.attrib["id"])
        assert rid >= 100000, f"Custom rule ID {rid} must be >= 100000"


def test_suricata_rules_syntax():
    rules_path = ROOT / "detections" / "suricata-rules" / "local.rules"
    assert rules_path.is_file()
    lines = [
        ln.strip()
        for ln in rules_path.read_text(encoding="utf-8").splitlines()
        if ln.strip() and not ln.strip().startswith("#")
    ]
    assert len(lines) >= 5
    for ln in lines:
        assert ln.startswith("alert "), f"Unexpected rule action: {ln}"
        assert re.search(r"\bmsg:\"[^\"]+\";", ln), f"Missing msg: in {ln}"
        assert re.search(r"\bsid:\d+;", ln), f"Missing sid: in {ln}"
        assert re.search(r"\brev:\d+;", ln), f"Missing rev: in {ln}"


def test_zeek_json_logging():
    zeek_path = ROOT / "infra" / "zeek" / "local.zeek"
    assert zeek_path.is_file()
    content = zeek_path.read_text(encoding="utf-8")
    assert "LogAscii::use_json = T" in content
    for mod in ("conn", "dns", "http", "ssh", "notice"):
        assert mod in content, f"Zeek local.zeek missing {mod}"


def test_scenarios_complete_and_valid_yaml():
    scenarios = [
        "LAB-01-port-scan",
        "LAB-02-ssh-failures",
        "LAB-03-internal-connections",
        "LAB-04-linux-fim-audit",
    ]
    required_inc_keys = {
        "incident_id",
        "status",
        "severity",
        "first_seen_utc",
        "last_seen_utc",
        "summary",
        "entities",
        "evidence",
        "analysis",
        "response_actions",
        "lessons_learned",
    }
    for sc in scenarios:
        sc_dir = ROOT / "scenarios" / sc
        assert sc_dir.is_dir(), f"Missing scenario dir {sc}"
        for fname in ("hypothesis.md", "run.sh", "expected_telemetry.md", "incident_record.yaml", "tests.yaml"):
            assert (sc_dir / fname).is_file(), f"Missing {fname} in {sc}"
        assert os.access(sc_dir / "run.sh", os.X_OK), f"{sc}/run.sh must be executable"

        inc = yaml.safe_load((sc_dir / "incident_record.yaml").read_text(encoding="utf-8"))
        assert required_inc_keys.issubset(inc.keys()), f"{sc}/incident_record.yaml missing required keys"

        tests_data = yaml.safe_load((sc_dir / "tests.yaml").read_text(encoding="utf-8"))
        assert tests_data.get("positive_tests"), f"{sc}/tests.yaml missing positive_tests"
        assert tests_data.get("negative_tests"), f"{sc}/tests.yaml missing negative_tests"


def test_scripts_and_docs_exist():
    for script in ("up.sh", "down.sh", "verify-policy.sh", "capture-pcap.sh", "export-evidence.sh"):
        p = ROOT / "scripts" / script
        assert p.is_file(), f"Missing scripts/{script}"
        assert os.access(p, os.X_OK), f"scripts/{script} must be executable"

    for doc in ("architecture.md", "network-plan.md", "detection-matrix.md", "incident-response.md", "limitations.md"):
        assert (ROOT / "docs" / doc).is_file(), f"Missing docs/{doc}"


def test_no_real_secrets_or_private_keys():
    secret_patterns = [
        re.compile(r"-----BEGIN (RSA|EC|OPENSSH|PGP) PRIVATE KEY-----"),
        re.compile(r"AKIA[0-9A-Z]{16}"),
    ]
    for path in ROOT.rglob("*"):
        if path.is_file() and ".pytest_cache" not in path.parts and "__pycache__" not in path.parts:
            if path.suffix in {".pcap", ".pcapng", ".gz"}:
                continue
            text = path.read_text(encoding="utf-8", errors="ignore")
            for pat in secret_patterns:
                assert not pat.search(text), f"Potential secret pattern found in {path}"
