class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app"
  version "2.3.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.3.0/fud-ai-macos-arm64.tar.gz"
      sha256 "039f34fd1fdd02b607185dfdd41daf51ff0064893302fcd16e3fe936a2d31694"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.3.0/fud-ai-macos-x64.tar.gz"
      sha256 "7c29bcfec0c54c835675d453ce26676f7f7efc15678539174bec774124498f6a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.3.0/fud-ai-linux-arm64.tar.gz"
      sha256 "0074371712f89c63c16ef76d1b7b433c985f844a64d02683b0722b954a314eda"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.3.0/fud-ai-linux-x64.tar.gz"
      sha256 "fac15e640dbe814439a8fba6dc084a45564c9a082e9d3fa8a03dd45ea6512e1b"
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
