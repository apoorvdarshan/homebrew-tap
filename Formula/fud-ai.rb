class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app"
  version "2.2.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.1/fud-ai-macos-arm64.tar.gz"
      sha256 "3a9849802f61de98a00a2573e68ade71e92488caff1306b390bf135e6936b6a1"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.1/fud-ai-macos-x64.tar.gz"
      sha256 "b1ceff9049f9aeb7b759457502812dc055b44f549fcf23ae233c2f917f052503"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.1/fud-ai-linux-arm64.tar.gz"
      sha256 "35aa94de1df2bca607d9d459a0ae00d396481016eebb5d41c9980674da1b855f"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.1/fud-ai-linux-x64.tar.gz"
      sha256 "0241f164ac63930f58962c28853cbd4742f0683703d61ca51cbaa588bbf1b0e2"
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
