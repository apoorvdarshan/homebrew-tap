class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app"
  version "2.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.0/fud-ai-macos-arm64.tar.gz"
      sha256 "ad4a2531587c5f44bbbf21852829268c8a9f8639f326e001e9c7b28175b1f4a5"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.0/fud-ai-macos-x64.tar.gz"
      sha256 "bb31517e2049b6e41dafa85f605d5815414674cbe3fb3e964c6379b3b7624857"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.0/fud-ai-linux-arm64.tar.gz"
      sha256 "f8f53055b3147c93cd566905c26ae5b529ea46e454f6a9063994891d54172bc3"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.0/fud-ai-linux-x64.tar.gz"
      sha256 "542ac56dd9e134aa3d016d21b879155a46f4e4818e5cced3bfcf73df1cd6f3b1"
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
