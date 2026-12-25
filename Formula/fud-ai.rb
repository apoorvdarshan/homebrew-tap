class FudAi < Formula
  desc "Connect AI apps to the Fud AI calorie tracker on your phone"
  homepage "https://www.fud-ai.app/guides/connect-computer"
  url "https://registry.npmjs.org/fud-ai/-/fud-ai-1.3.1.tgz"
  sha256 "907486ebfc934aaacc40cc7f5bd989a62979de6f509b6fdf00af0389221bde18"
  license "MIT"

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      You need Fud AI 9.3.0 or newer on your iPhone or Android phone. In the app,
      turn on Settings > Connect to Computer and keep that page open, then run:
        fud-ai connect

      Add `fud-ai` to your AI app as a local (stdio) MCP server. In Claude Code:
        claude mcp add --scope user fud-ai -- fud-ai
    EOS
  end

  test do
    requests = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    replies = pipe_output(bin/"fud-ai", requests, 0).lines.map { |line| JSON.parse(line).fetch("result") }

    assert_equal version.to_s, replies.first.dig("serverInfo", "version")
    tools = replies.last.fetch("tools").map { |tool| tool["name"] }
    assert_includes tools, "connect_phone"
    assert_includes tools, "log_meal"
  end
end
