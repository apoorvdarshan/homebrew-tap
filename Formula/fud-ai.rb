class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app"
  version "2.0.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.0.0/fud-ai-macos-arm64.tar.gz"
      sha256 "59bb8031a04bc2ad3c3632cd29ebdd8291c38b9a9d8117754af35970949fc94a"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.0.0/fud-ai-macos-x64.tar.gz"
      sha256 "9985c5de0de790bfbb0c1c27edc587642e29518df87529162c13562d995abb1f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.0.0/fud-ai-linux-arm64.tar.gz"
      sha256 "088d75b46b7f2e6502577212d16f2ae4d1c4d9d4334c12d13c6506e247d7bb4b"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.0.0/fud-ai-linux-x64.tar.gz"
      sha256 "ea190e5ae08004517eb759021271b4c3d6310021d4d2f0058632d02fa34fedb5"
    end
  end

  deny_network_access!

  def install
    bin.install "fud-ai"
    generate_completions_from_executable(bin/"fud-ai", "completions")
  end

  def caveats
    <<~EOS
      Open Fud AI with:
        fud-ai web    in your browser
        fud-ai tui    in this terminal

      To use the diary on your phone, open Settings > Connect to Computer in the
      app, turn it on and run:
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
    replies = pipe_output(bin/"fud-ai", requests, 0).lines.map { |line| JSON.parse(line) }
    replies.sort_by! { |reply| reply["id"] }

    assert_equal version.to_s, replies.first.dig("result", "serverInfo", "version")
    tools = replies.last.dig("result", "tools").map { |tool| tool["name"] }
    assert_includes tools, "connect_phone"
    assert_includes tools, "log_meal"
  end
end
