#!/usr/bin/env bash
# 从 Gitee 最新 Release 下载 ai-island 的 .dmg（扫描每个版本的 assets 与 attach_files）。
# 环境变量：GITEE_OWNER、GITEE_REPO（默认 duyanqi / aI-island）；私有库可设 GITEE_ACCESS_TOKEN。
set -euo pipefail

OWNER="${GITEE_OWNER:-duyanqi}"
REPO="${GITEE_REPO:-aI-island}"
TOKEN="${GITEE_ACCESS_TOKEN:-}"
DOWNLOAD_DIR="${AI_ISLAND_DOWNLOAD_DIR:-$HOME/Downloads}"

API_ROOT="https://gitee.com/api/v5/repos/${OWNER}/${REPO}"

main() {
  mkdir -p "$DOWNLOAD_DIR"

  local q=""
  if [[ -n "$TOKEN" ]]; then
    q="access_token=${TOKEN}&"
  fi

  local releases_json
  if ! releases_json="$(curl -fsSL "${API_ROOT}/releases?${q}per_page=50&direction=desc")"; then
    echo "无法请求 Gitee API：${API_ROOT}/releases" >&2
    exit 1
  fi

  export OWNER REPO TOKEN API_ROOT RELEASES_JSON="$releases_json"

  local out
  if ! out="$(python3 <<'PY'
import json, os, sys, urllib.error, urllib.request

owner = os.environ["OWNER"]
repo = os.environ["REPO"]
token = os.environ.get("TOKEN", "")
api_root = os.environ["API_ROOT"]
releases = json.loads(os.environ["RELEASES_JSON"])


def get(url: str):
    req = urllib.request.Request(url, headers={"User-Agent": "ai-island-install-script"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.load(r)


def attach_files(release_id: int):
    if token:
        url = f"{api_root}/releases/{release_id}/attach_files?access_token={token}"
    else:
        url = f"{api_root}/releases/{release_id}/attach_files"
    try:
        return get(url)
    except urllib.error.HTTPError:
        return []
    except urllib.error.URLError:
        return []


def pick_from_assets(assets):
    if not assets:
        return None
    for a in assets:
        name = a.get("name") or ""
        if name.lower().endswith(".dmg"):
            u = a.get("browser_download_url") or a.get("download_url")
            if u:
                return u, name
    return None


def pick_from_attach(files):
    if not files:
        return None
    for a in files:
        name = a.get("name") or ""
        if not name.lower().endswith(".dmg"):
            continue
        u = a.get("browser_download_url") or a.get("download_url")
        if u:
            return u, name
    return None


if not releases:
    sys.exit(1)

for rel in releases:
    hit = pick_from_assets(rel.get("assets") or [])
    if hit:
        print(hit[0])
        print(hit[1])
        print(rel.get("tag_name") or "unknown")
        sys.exit(0)
    rid = rel.get("id")
    if rid is not None:
        hit = pick_from_attach(attach_files(int(rid)))
        if hit:
            print(hit[0])
            print(hit[1])
            print(rel.get("tag_name") or "unknown")
            sys.exit(0)

sys.exit(1)
PY
)"; then
    echo "未找到带 .dmg 的 Release。请在 Gitee 创建发行版并上传 ai-island.dmg（或任意 .dmg 附件）。" >&2
    echo "页面：https://gitee.com/${OWNER}/${REPO}/releases" >&2
    exit 1
  fi

  local url filename tag_name path_safe out_path
  url="$(echo "$out" | sed -n '1p')"
  filename="$(echo "$out" | sed -n '2p')"
  tag_name="$(echo "$out" | sed -n '3p')"
  path_safe="${filename//[^A-Za-z0-9._-]/_}"
  out_path="${DOWNLOAD_DIR}/ai-island-${tag_name}-${path_safe}"

  echo "下载：${url}" >&2
  echo "保存：${out_path}" >&2
  curl -fL --progress-bar -o "$out_path" "$url"
  echo "完成。正在打开磁盘映像…" >&2
  open "$out_path"
}

main "$@"
