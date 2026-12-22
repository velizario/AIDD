#!/usr/bin/env python3
"""Checks this repository: files parse, versions agree, permissions are safe, docs match, and the preset loads.

Needs PyYAML, and `claude` and `openspec` on the PATH. Usage: python scripts/check.py
"""
import json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path
import yaml

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "plugin/skills"
TEMPLATES = SKILLS / "setup/templates"
errors = []

def fail(msg): errors.append(msg); print("  FAIL", msg)
def text(path): return path.read_text(encoding="utf-8")
def rel(path): return path.relative_to(ROOT).as_posix()
def files(*suffixes):
    return [p for p in ROOT.rglob("*") if p.is_file() and ".git" not in p.relative_to(ROOT).parts and p.suffix in suffixes]
def run(args, cwd=ROOT):
    exe = shutil.which(args[0])
    if not exe: return 127, f"{args[0]} not found"
    r = subprocess.run([exe, *args[1:]], cwd=cwd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    return r.returncode, r.stdout + r.stderr

print("Files parse")
for p in files(".json"):
    try: json.loads(text(p))
    except ValueError as e: fail(f"{rel(p)}: {e}")
for p in files(".yaml", ".yml"):
    try: yaml.safe_load(text(p))
    except yaml.YAMLError as e: fail(f"{rel(p)}: {e}")

print("Preset rules are text")
def check_rules(path, data):
    groups = {f"rules.{k}": v for k, v in (data.get("rules") or {}).items()}
    groups.update({f"operations.{k}.guidance": v.get("guidance", []) for k, v in (data.get("operations") or {}).items()})
    for name, items in groups.items():
        for i, item in enumerate(items):
            if not isinstance(item, str): fail(f"{rel(path)}: {name}[{i}] is not text (a ': ' inside a rule?)")
for p in [ROOT / "presets/aidd.yaml", *TEMPLATES.glob("profiles/*/openspec-config.yaml")]:
    check_rules(p, yaml.safe_load(text(p)))

print("Versions agree")
versions = json.loads(text(ROOT / "plugin/versions.json"))
plugin = json.loads(text(ROOT / "plugin/.claude-plugin/plugin.json"))["version"]
market = {p["name"]: p for p in json.loads(text(ROOT / ".claude-plugin/marketplace.json"))["plugins"]}
if market["superpowers"]["source"]["ref"] != "v" + versions["superpowers"]: fail("marketplace.json: Superpowers ref differs from versions.json")
if not re.fullmatch(r"[0-9a-f]{40}", market["superpowers"]["source"]["sha"]): fail("marketplace.json: Superpowers sha is not a full commit")
for p in files(".md", ".yml", ".yaml", ".sh", ".ps1"):
    if p.name == "CHANGELOG.md": continue
    for v in re.findall(r"@fission-ai/openspec@(\d[\d.]*\d)", text(p)):
        if v != versions["openspec"]: fail(f"{rel(p)}: OpenSpec {v}, expected {versions['openspec']}")
for name, key in (("install.sh", r'{}_VERSION="([^"]+)"'), ("install.ps1", r"\$(?i:{})Version = '([^']+)'")):
    for tool in ("openspec", "superpowers"):
        m = re.search(key.format(tool.upper() if name.endswith("sh") else tool), text(ROOT / name))
        if not m or m.group(1) != versions[tool]: fail(f"{name}: {tool} version differs from versions.json")
for name in ("README.md", "INSTALL.md"):
    tags = set(re.findall(r"aidd--v([\d.]+\d)", text(ROOT / name)))
    if tags != {plugin}: fail(f"{name}: install command uses {tags or 'no tag'}, plugin is {plugin}")
if f"## {plugin} " not in text(ROOT / "CHANGELOG.md"): fail(f"CHANGELOG.md has no entry for {plugin}")

print("Skills")
names = {p.parent.name for p in SKILLS.glob("*/SKILL.md")}
for name in sorted(names):
    front = yaml.safe_load(text(SKILLS / name / "SKILL.md").split("---")[1])
    if front.get("name") != name: fail(f"skill {name}: front matter name is {front.get('name')}")
    if not front.get("description"): fail(f"skill {name}: no description")
    if f"/aidd:{name}" not in text(ROOT / "plugin/README.md"): fail(f"plugin/README.md does not list /aidd:{name}")
for p in files(".md", ".yaml", ".yml", ".sh", ".ps1"):
    for used in set(re.findall(r"(?<![\w-])/?aidd:([a-z][a-z-]*[a-z])", text(p))):
        if used not in names: fail(f"{rel(p)}: refers to missing skill aidd:{used}")

print("Permissions")
for p in TEMPLATES.glob("profiles/*/settings.json"):
    perm = json.loads(text(p))["permissions"]
    for rule in perm["allow"]:
        if rule in ("Bash", "Bash(*)") or re.match(r"Bash\((npm run|npx|npm|git|git push|mvn|curl|docker|aws)[ :]?\*\)", rule) or "push" in rule or "deploy" in rule:
            fail(f"{rel(p)}: allow rule is too broad: {rule}")
    for needed in ("Bash(git push --force *)", "Bash(git push origin main *)", "Read(.env)"):
        if needed not in perm["deny"]: fail(f"{rel(p)}: missing deny rule {needed}")
    if "Bash(git push *)" not in perm["ask"]: fail(f"{rel(p)}: git push must ask")

print("Profiles are complete and documented")
for d in sorted((TEMPLATES / "profiles").iterdir()):
    for f in ("AGENTS.md", "settings.json", "CODEOWNERS", "github-checks.yml", "bitbucket-pipelines.yml", "openspec-config.yaml"):
        if not (d / f).exists(): fail(f"profile {d.name}: {f} is missing")
    for doc in (ROOT / "INSTALL.md", TEMPLATES / "README.md", SKILLS / "setup/SKILL.md"):
        if d.name not in text(doc): fail(f"{rel(doc)} does not mention profile {d.name}")

print("Links between documents")
for p in files(".md"):
    for target in re.findall(r"\]\((?!https?:|#)([^)#]+)", text(p)):
        if not (p.parent / target).exists(): fail(f"{rel(p)}: broken link {target}")

print("Claude Code accepts the plugin and marketplace")
for target in (".", "./plugin"):
    code, out = run(["claude", "plugin", "validate", target])
    if code: fail(f"claude plugin validate {target}: {out.strip()[-300:]}")

print("OpenSpec loads the preset with every profile")
code, out = run(["openspec", "--version"])
if versions["openspec"] not in out: fail(f"openspec is {out.strip()}, expected {versions['openspec']}")
else:
    tmp = Path(tempfile.mkdtemp())
    run(["git", "init", "-q"], tmp)
    for args in (["openspec", "init", "--tools", "claude", "--scope", "project", "--profile", "core", "--no-animation"],
                 ["openspec", "preset", "add", "aidd", str(ROOT)]):
        code, out = run(args, tmp)
        if code: fail(f"{' '.join(args[:3])}: {out.strip()[-300:]}")
    config = tmp / "openspec/config.yaml"
    base = text(config) if config.exists() else ""
    for d in sorted((TEMPLATES / "profiles").iterdir()):
        config.write_text(base + "\n" + text(d / "openspec-config.yaml"), encoding="utf-8")
        change = "check-" + d.name
        code, out = run(["openspec", "new", "change", change], tmp)
        if code: fail(f"profile {d.name}: {out.strip()[-300:]}"); continue
        code, out = run(["openspec", "instructions", "proposal", "--change", change], tmp)
        if code or "Ticket" not in out: fail(f"profile {d.name}: preset rules don't reach the proposal instructions")
        shutil.rmtree(tmp / "openspec/changes" / change, ignore_errors=True)
    shutil.rmtree(tmp, ignore_errors=True)

print(f"\n{len(errors)} problem(s)" if errors else "\nAll checks passed")
sys.exit(1 if errors else 0)
