# Homebrew Cask：从本仓库 Gitee Release 安装 ai-island。
# 发版步骤：在 Gitee 创建标签（建议 v{version}，与下方 version 一致）并上传附件 ai-island.dmg。
# 校验和：本地执行 shasum -a 256 ai-island.dmg，将结果写入 sha256（推荐）；开发期可暂用 sha256 :no_check。
cask "ai-island" do
  version "1.0.17"
  sha256 :no_check

  url "https://gitee.com/duyanqi/aI-island/releases/download/v#{version}/ai-island.dmg",
      verified: "gitee.com/duyanqi/aI-island/"

  name "AI灵动岛"
  desc "Mac menu bar / notch panel for AI coding agent status (Claude, Cursor, Copilot, …)"
  homepage "https://gitee.com/duyanqi/aI-island"

  app "ai-island.app"

  caveats <<~EOS
    若提示校验失败或 404，请确认 Gitee 已发布 v#{version} 且附件名为 ai-island.dmg；
    也可使用仓库内 scripts/install-latest-dmg-from-gitee.sh 下载最新 Release。
  EOS
end
